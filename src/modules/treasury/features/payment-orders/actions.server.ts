'use server';

import { prisma } from '@/shared/lib/prisma';
import { getActionContext } from '@/shared/lib/server-action-context';
import { fetchCurrentUser } from '@/shared/actions/auth';
import { requirePermission } from '@/shared/lib/permissions';
import { createNotification } from '@/shared/services/notifications';
import { nextCertificateNumber } from './shared/retention-certificate/sequence';
import type { DataTableSearchParams } from '@/shared/components/data-table/types';
import {
  parseSearchParams,
  stateToPrismaParams,
  buildFiltersWhere,
  buildTextFiltersWhere,
  buildDateRangeFiltersWhere,
} from '@/shared/components/data-table/helpers';
import { revalidatePath } from 'next/cache';
import {
  paymentOrderSchema,
  type PaymentOrderFormData,
} from '../../shared/payment-order-validators';
import { CHECK_STATUS_LABELS } from '../../shared/validators';
import { sendPaymentOrderPaidEmail } from './shared/email/sendPaymentOrderPaidEmail';
import {
  getCreditNoteAmountsByInvoice,
  recalcPurchaseInvoiceStatusMany,
} from '@/shared/lib/purchase-invoice-status';
import { CREDIT_NOTE_VOUCHER_TYPES } from '@/shared/lib/purchase-invoice-balance';
import {
  getCreditNoteAvailability,
  getSupplierCreditNotesWithAvailability,
} from '@/shared/lib/credit-notes';
import { convertAmount, effectiveRate } from '@/shared/lib/currency-conversion';
import { confirmDraftPurchaseInvoices } from '@/shared/lib/purchase-invoice-confirm';
import { recalcInvoicingStatusMany } from '@/shared/lib/recalc-invoicing-status';
import { discountAmountsByLine } from '../../shared/payment-order-discount';

const columnMap: Record<string, string> = { status: 'status' };

/** Facturas imputadas en los ítems de una OP (sin repetir). */
function orderInvoiceIds(items: { invoice_id?: string | null }[]): string[] {
  return Array.from(new Set(items.map((i) => i.invoice_id).filter((v): v is string => !!v)));
}

/**
 * Importe que el descuento condona en cada ítem, en la moneda del comprobante
 * (TKT-905). `creditsTotal` va en la moneda de la orden, como en el formulario.
 */
function itemDiscountAmounts(
  items: {
    amount: number;
    converted: number;
    discount_pct?: number | null;
    base_amount?: number | null;
    is_on_account?: boolean | null;
  }[],
  creditsTotal: number
): number[] {
  return discountAmountsByLine(
    items.map((i) => ({
      amount: i.amount,
      base: i.base_amount ?? null,
      discountPct: i.discount_pct ?? 0,
      toOrderRate: i.amount > 0 && i.converted > 0 ? i.converted / i.amount : 1,
      isOnAccount: i.is_on_account ?? false,
    })),
    creditsTotal
  );
}
const textFilterColumns = ['full_number'];
const dateRangeColumns = ['date', 'scheduled_payment_date'];

const sortMap: Record<string, Record<string, unknown>> = {
  supplier: { supplier: { business_name: 'placeholder' } },
};

function buildPaymentOrderSortOrderBy(
  orderBy: Record<string, 'asc' | 'desc'> | undefined
): Record<string, unknown> | undefined {
  if (!orderBy) return undefined;
  const [col, dir] = Object.entries(orderBy)[0];
  const mapped = sortMap[col];
  if (!mapped) return orderBy;
  const replace = (obj: Record<string, unknown>): Record<string, unknown> => {
    const result: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(obj)) {
      result[k] = v === 'placeholder' ? dir : replace(v as Record<string, unknown>);
    }
    return result;
  };
  return replace(mapped);
}

function buildPaymentOrderWhere(
  state: ReturnType<typeof parseSearchParams>,
  companyId: string
) {
  const where: Record<string, unknown> = { company_id: companyId };

  if (state.search) {
    where.OR = [
      { full_number: { contains: state.search, mode: 'insensitive' } },
      { notes: { contains: state.search, mode: 'insensitive' } },
      { supplier: { business_name: { contains: state.search, mode: 'insensitive' } } },
    ];
  }

  Object.assign(where, buildFiltersWhere(state.filters, columnMap, { exclude: textFilterColumns }));
  Object.assign(where, buildTextFiltersWhere(state.filters, textFilterColumns));
  Object.assign(where, buildDateRangeFiltersWhere(state.filters, dateRangeColumns));

  // Filtro de proveedor por texto (busca en business_name)
  const supplierText = state.filters.supplier;
  if (supplierText?.length && supplierText[0]) {
    where.supplier = { business_name: { contains: supplierText[0], mode: 'insensitive' } };
  }

  return where;
}

export async function getPaymentOrdersPaginated(searchParams: DataTableSearchParams) {
  const { companyId } = await getActionContext();
  if (!companyId) return { data: [], total: 0 };

  try {
    const state = parseSearchParams(searchParams);
    const { skip, take, orderBy } = stateToPrismaParams(state);
    const where = buildPaymentOrderWhere(state, companyId);

    const [data, total] = await Promise.all([
      prisma.payment_orders.findMany({
        where: where as any,
        include: { supplier: { select: { business_name: true, tax_id: true } } },
        skip,
        take,
        orderBy: buildPaymentOrderSortOrderBy(orderBy) ?? { created_at: 'desc' },
      }),
      prisma.payment_orders.count({ where: where as any }),
    ]);

    const formatted = data.map((po) => ({
      ...po,
      total_amount: Number(po.total_amount),
      retentions_total: Number(po.retentions_total),
      net_to_pay: po.net_to_pay !== null ? Number(po.net_to_pay) : null,
    }));
    return { data: formatted, total };
  } catch (error) {
    console.error('Error fetching payment orders:', error);
    return { data: [], total: 0 };
  }
}

/**
 * Suma de órdenes de pago agrupada por estado, respetando los filtros activos
 * (mismos searchParams que la tabla). El cálculo es server-side con groupBy +
 * aggregate, por lo que el total es exacto sobre TODAS las OPs filtradas, no
 * solo la página visible. Devuelve también el total general.
 */
export async function getPaymentOrderTotalsByStatus(searchParams: DataTableSearchParams) {
  const { companyId } = await getActionContext();
  if (!companyId) return { byStatus: [], grandTotal: 0, grandCount: 0 };

  try {
    const state = parseSearchParams(searchParams);
    const where = buildPaymentOrderWhere(state, companyId);

    const groups = await prisma.payment_orders.groupBy({
      by: ['status'],
      where: where as any,
      _sum: { total_amount: true },
      _count: true,
    });

    const byStatus = groups.map((g) => ({
      status: g.status,
      total: Number(g._sum.total_amount ?? 0),
      count: g._count,
    }));

    const grandTotal = byStatus.reduce((acc, g) => acc + g.total, 0);
    const grandCount = byStatus.reduce((acc, g) => acc + g.count, 0);

    return { byStatus, grandTotal, grandCount };
  } catch (error) {
    console.error('Error fetching payment order totals:', error);
    return { byStatus: [], grandTotal: 0, grandCount: 0 };
  }
}

export async function getPaymentOrderFacets() {
  const { companyId } = await getActionContext();
  if (!companyId) return {};

  try {
    const groups = await prisma.payment_orders.groupBy({
      by: ['status'],
      where: { company_id: companyId },
      _count: true,
    });
    return { status: groups.map((g) => ({ value: g.status, count: g._count })) };
  } catch (error) {
    console.error('Error fetching payment order facets:', error);
    return {};
  }
}

export async function getAllPaymentOrdersForExport() {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  const data = await prisma.payment_orders.findMany({
    where: { company_id: companyId },
    include: { supplier: { select: { business_name: true, tax_id: true } } },
    orderBy: { created_at: 'desc' },
  });

  return data.map((po) => ({
    ...po,
    total_amount: Number(po.total_amount),
    retentions_total: Number(po.retentions_total),
    net_to_pay: po.net_to_pay !== null ? Number(po.net_to_pay) : null,
    supplier_name: po.supplier?.business_name ?? '',
  }));
}

export async function getPaymentOrderById(id: string) {
  const { companyId } = await getActionContext();
  if (!companyId) return null;

  const order = await prisma.payment_orders.findFirst({
    where: { id, company_id: companyId },
    include: {
      supplier: { select: { id: true, business_name: true, tax_id: true } },
      items: {
        include: {
          invoice: { select: { id: true, full_number: true, issue_date: true, total: true } },
          expense: { select: { id: true, full_number: true, date: true, amount: true } },
        },
      },
      payments: {
        include: {
          cash_register: { select: { code: true, name: true } },
          bank_account: { select: { bank_name: true, account_number: true } },
          supplier_payment_method: {
            select: {
              id: true,
              type: true,
              bank_name: true,
              account_holder: true,
              account_type: true,
              cbu: true,
              alias: true,
              currency: true,
              is_default: true,
            },
          },
          selected_check: { select: { id: true, type: true, check_number: true } },
        },
      },
      retentions: {
        include: {
          tax_type: {
            select: { id: true, code: true, name: true, jurisdiction: true, calculation_base: true },
          },
        },
        orderBy: { created_at: 'asc' },
      },
      // Créditos de NC aplicados en la orden (TKT-586). Los revertidos quedan
      // fuera: la orden ya no los está usando.
      credit_applications: {
        where: { reversed_at: null },
        include: {
          credit_note: {
            select: {
              id: true,
              full_number: true,
              issue_date: true,
              total: true,
              currency: true,
              exchange_rate: true,
            },
          },
        },
        orderBy: { created_at: 'asc' },
      },
    },
  });

  if (!order) return null;
  return {
    ...order,
    // Decimal -> number para poder pasarlo a componentes cliente.
    exchange_rate: Number(order.exchange_rate),
    total_amount: Number(order.total_amount),
    retentions_total: Number(order.retentions_total),
    credits_total: Number(order.credits_total),
    net_to_pay: order.net_to_pay !== null ? Number(order.net_to_pay) : null,
    items: order.items.map((i) => ({
      ...i,
      amount: Number(i.amount),
      exchange_rate: Number(i.exchange_rate),
      amount_in_order_currency: Number(i.amount_in_order_currency),
      discount_pct: Number(i.discount_pct),
      discount_amount: Number(i.discount_amount),
      invoice: i.invoice ? { ...i.invoice, total: Number(i.invoice.total) } : null,
      expense: i.expense ? { ...i.expense, amount: Number(i.expense.amount) } : null,
    })),
    payments: order.payments.map((p) => ({ ...p, amount: Number(p.amount) })),
    retentions: order.retentions.map((r) => ({
      ...r,
      base_amount: Number(r.base_amount),
      rate: Number(r.rate),
      amount: Number(r.amount),
    })),
    credit_applications: order.credit_applications.map((c) => ({
      ...c,
      amount: Number(c.amount),
      credit_note: c.credit_note
        ? {
            ...c.credit_note,
            total: Number(c.credit_note.total),
            exchange_rate: Number(c.credit_note.exchange_rate),
          }
        : null,
    })),
  };
}

export async function getSuppliersForOrder() {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  return prisma.suppliers.findMany({
    where: { company_id: companyId, status: 'ACTIVE' },
    select: { id: true, code: true, business_name: true, tax_id: true },
    orderBy: { business_name: 'asc' },
  });
}

export async function getSupplierPaymentMethodsForPaymentOrder(supplierId: string) {
  const { companyId } = await getActionContext();
  if (!companyId || !supplierId) return [];

  const methods = await prisma.supplier_payment_methods.findMany({
    where: { company_id: companyId, supplier_id: supplierId, status: 'ACTIVE' },
    select: {
      id: true,
      type: true,
      bank_name: true,
      account_holder: true,
      account_type: true,
      cbu: true,
      alias: true,
      currency: true,
      is_default: true,
      check_bank_name: true,
      check_type: true,
      check_max_days: true,
      check_payee: true,
      check_notes: true,
    },
    orderBy: [{ is_default: 'desc' }, { created_at: 'asc' }],
  });

  return methods;
}

/**
 * Cheques disponibles para asignar a una Orden de Pago, por tipo (propio/tercero).
 * Solo los que están EN CARTERA (PORTFOLIO) y no están usados por otra OP no
 * anulada. `currentOrderId` excluye los vínculos de la propia OP en edición,
 * para que el cheque ya elegido siga apareciendo como disponible.
 */
export async function getAvailableChecksForPaymentOrder(
  kind: 'OWN' | 'THIRD_PARTY',
  currentOrderId?: string
) {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  const checks = await prisma.checks.findMany({
    where: {
      company_id: companyId,
      type: kind,
      status: 'PORTFOLIO',
      selected_in_payments: {
        none: {
          payment_order: {
            status: { not: 'CANCELLED' },
            ...(currentOrderId ? { id: { not: currentOrderId } } : {}),
          },
        },
      },
    },
    orderBy: [{ due_date: 'asc' }],
    select: {
      id: true,
      check_number: true,
      bank_name: true,
      amount: true,
      issue_date: true,
      due_date: true,
      drawer_name: true,
    },
  });

  return checks.map((c) => ({ ...c, amount: Number(c.amount) }));
}

export async function getPendingPurchaseInvoices(supplierId: string) {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  // Las notas de crédito no se imputan a una OP: se excluyen y descuentan el
  // saldo de su factura original.
  const invoices = await prisma.purchase_invoices.findMany({
    where: {
      company_id: companyId,
      supplier_id: supplierId,
      status: { notIn: ['CANCELLED'] },
      voucher_type: { notIn: CREDIT_NOTE_VOUCHER_TYPES as any },
    },
    select: {
      id: true,
      point_of_sale: true,
      full_number: true,
      issue_date: true,
      due_date: true,
      subtotal: true,
      vat_amount: true,
      total: true,
      // La OP se arma por defecto en ARS aunque la factura esté en dólares: el
      // formulario necesita la moneda y el tipo de cambio del comprobante para
      // convertir (tsk-576).
      currency: true,
      exchange_rate: true,
      // Solo cuentan las imputaciones de OPs no anuladas: al anular una OP sus
      // items se conservan (audit), pero no deben descontar del saldo pendiente.
      payment_order_items: {
        where: { payment_order: { status: { not: 'CANCELLED' } } },
        select: { amount: true, discount_amount: true },
      },
    },
    orderBy: { issue_date: 'asc' },
  });

  // Crédito de notas de crédito (confirmadas) por factura original.
  const creditByInvoice = await getCreditNoteAmountsByInvoice(invoices.map((i) => i.id));

  return invoices
    .map((inv) => {
      // Lo que un descuento condonó ya no se debe: cuenta como cancelado (TKT-905).
      const alreadyPaid = inv.payment_order_items.reduce(
        (acc, item) => acc + Number(item.amount) + Number(item.discount_amount),
        0
      );
      const total = Number(inv.total);
      const credit = creditByInvoice.get(inv.id) ?? 0;
      const remaining = Math.round((total - alreadyPaid - credit) * 100) / 100;
      return {
        id: inv.id,
        point_of_sale: inv.point_of_sale,
        full_number: inv.full_number,
        issue_date: inv.issue_date,
        due_date: inv.due_date,
        subtotal: Number(inv.subtotal),
        vat_amount: Number(inv.vat_amount),
        total,
        already_paid: Math.round(alreadyPaid * 100) / 100,
        remaining,
        // total, already_paid y remaining están en esta moneda, no en la de la OP.
        currency: inv.currency ?? 'ARS',
        exchange_rate: Number(inv.exchange_rate ?? 1),
      };
    })
    .filter((inv) => inv.remaining > 0);
}

/**
 * Notas de crédito del proveedor con crédito disponible para aplicar en una OP
 * (TKT-586).
 *
 * `currentOrderId` libera lo que la propia orden en edición ya tenía tomado,
 * igual que con los cheques: si no, editar una OP mostraría su propio crédito
 * como agotado.
 */
export async function getAvailableCreditNotesForPaymentOrder(
  supplierId: string,
  currentOrderId?: string
) {
  const { companyId } = await getActionContext();
  if (!companyId || !supplierId) return [];

  return getSupplierCreditNotesWithAvailability({
    companyId,
    supplierId,
    excludePaymentOrderId: currentOrderId,
    onlyWithCredit: true,
  });
}

export async function getPendingExpenses(supplierId?: string) {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  const where: Record<string, unknown> = {
    company_id: companyId,
    status: { in: ['CONFIRMED', 'PARTIAL_PAID'] },
  };
  if (supplierId) {
    where.supplier_id = supplierId;
  }

  const expenses = await prisma.expenses.findMany({
    where: where as any,
    select: {
      id: true,
      full_number: true,
      description: true,
      date: true,
      due_date: true,
      amount: true,
      category: { select: { id: true, name: true } },
      supplier: { select: { id: true, business_name: true } },
      // Igual que en facturas: ignorar imputaciones de OPs anuladas.
      payment_order_items: {
        where: { payment_order: { status: { not: 'CANCELLED' } } },
        select: { amount: true, discount_amount: true },
      },
    },
    orderBy: { date: 'asc' },
  });

  return expenses
    .map((exp) => {
      const alreadyPaid = exp.payment_order_items.reduce(
        (acc, item) => acc + Number(item.amount) + Number(item.discount_amount),
        0
      );
      const total = Number(exp.amount);
      const remaining = Math.round((total - alreadyPaid) * 100) / 100;
      return {
        id: exp.id,
        full_number: exp.full_number,
        description: exp.description,
        date: exp.date,
        due_date: exp.due_date,
        total,
        already_paid: Math.round(alreadyPaid * 100) / 100,
        remaining,
        category_id: exp.category?.id ?? '',
        category_name: exp.category?.name ?? '',
        supplier_id: exp.supplier?.id ?? null,
        supplier_name: exp.supplier?.business_name ?? '',
      };
    })
    .filter((exp) => exp.remaining > 0);
}

export async function getExpenseCategoriesForOrder() {
  const { companyId } = await getActionContext();
  if (!companyId) return [];

  return prisma.expense_categories.findMany({
    where: { company_id: companyId, is_active: true },
    select: { id: true, name: true },
    orderBy: { name: 'asc' },
  });
}

/**
 * Convierte los créditos de NC a la moneda de la orden (TKT-586).
 *
 * Mismo tratamiento que los ítems: el importe se guarda en la moneda de la NC
 * —así el crédito consumido cierra contra el total de la propia nota— y aparte
 * se calcula cuánto vale en la moneda de la orden, que es lo que baja el neto.
 */
function convertCredits(
  credits: PaymentOrderFormData['credits'],
  orderRef: { currency: string; exchange_rate: number }
) {
  return (credits ?? []).map((c) => {
    const amount = parseFloat(c.amount);
    const creditCurrency = c.currency ?? 'ARS';
    const rate = effectiveRate(
      { currency: creditCurrency, exchange_rate: c.exchange_rate ?? 1 },
      orderRef
    );
    return {
      credit_note_id: c.credit_note_id,
      amount,
      currency: creditCurrency,
      rate,
      converted: convertAmount({
        amount,
        from: creditCurrency,
        to: orderRef.currency,
        rate,
      }),
    };
  });
}

/**
 * Valida y persiste los créditos de NC de una orden.
 *
 * La disponibilidad se relee DENTRO de la transacción: dos órdenes en borrador
 * no pueden tomar el mismo crédito. `excludeOrderId` deja fuera lo que la propia
 * orden tenía reservado, para que editarla no la haga chocar consigo misma.
 */
async function persistOrderCredits(
  tx: any,
  params: {
    orderId: string;
    companyId: string;
    supplierId: string | null;
    userId: string;
    credits: ReturnType<typeof convertCredits>;
    excludeOrderId?: string;
  }
) {
  for (const credit of params.credits) {
    const availability = await getCreditNoteAvailability({
      creditNoteId: credit.credit_note_id,
      companyId: params.companyId,
      supplierId: params.supplierId ?? undefined,
      excludePaymentOrderId: params.excludeOrderId,
      client: tx,
    });
    if (!availability) {
      throw new Error('Una nota de crédito no existe, no está confirmada o es de otro proveedor');
    }
    if (credit.amount > availability.available + 0.001) {
      throw new Error(
        `El crédito disponible de la nota es de $${availability.available.toLocaleString('es-AR', { minimumFractionDigits: 2 })}`
      );
    }

    await tx.credit_note_applications.create({
      data: {
        company_id: params.companyId,
        supplier_id: availability.supplierId,
        credit_note_id: credit.credit_note_id,
        payment_order_id: params.orderId,
        amount: credit.amount,
        applied_by: params.userId,
      },
    });
  }
}

export async function createPaymentOrder(data: PaymentOrderFormData) {
  const { companyId } = await getActionContext();
  if (!companyId) return { data: null, error: 'No company selected' };

  const user = await fetchCurrentUser();
  if (!user?.id) return { data: null, error: 'No autenticado' };

  const parsed = paymentOrderSchema.safeParse(data);
  if (!parsed.success) {
    const firstIssue = parsed.error.issues[0];
    return { data: null, error: firstIssue?.message ?? 'Datos inválidos' };
  }

  try {
    await requirePermission('tesoreria.create');
    // El total se suma en la moneda de la orden: sumar los `amount` crudos
    // mezclaría dólares con pesos (tsk-576).
    const orderCurrency = parsed.data.currency ?? 'ARS';
    const orderRef = { currency: orderCurrency, exchange_rate: parsed.data.exchange_rate ?? 1 };
    const itemsWithConversion = parsed.data.items.map((i) => {
      const amount = parseFloat(i.amount);
      const itemCurrency = i.currency ?? 'ARS';
      const rate = effectiveRate(
        { currency: itemCurrency, exchange_rate: i.exchange_rate ?? 1, rate_override: i.rate_override ?? null },
        orderRef
      );
      return {
        ...i,
        amount,
        itemCurrency,
        rate,
        converted: convertAmount({ amount, from: itemCurrency, to: orderCurrency, rate }),
      };
    });
    const totalAmount = itemsWithConversion.reduce((acc, i) => acc + i.converted, 0);
    const retentions = (parsed.data.retentions ?? []).map((r) => ({
      tax_type_id: r.tax_type_id,
      base_amount: Math.round(Number(r.base_amount) * 100) / 100,
      rate: Number(r.rate),
      amount: Math.round(Number(r.amount) * 100) / 100,
      notes: r.notes?.trim() || null,
    }));
    const retentionsTotal = retentions.reduce((s, r) => s + r.amount, 0);
    // Los créditos de NC bajan lo que hay que transferir, no lo facturado: por
    // eso restan del neto y no de total_amount (TKT-586).
    const credits = convertCredits(parsed.data.credits, orderRef);
    const creditsTotal = Math.round(credits.reduce((acc, c) => acc + c.converted, 0) * 100) / 100;
    const netToPay = Math.round((totalAmount - retentionsTotal - creditsTotal) * 100) / 100;
    const discountAmounts = itemDiscountAmounts(itemsWithConversion, creditsTotal);

    if (retentions.length > 0) {
      const taxIds = Array.from(new Set(retentions.map((r) => r.tax_type_id)));
      const valid = await prisma.tax_types.findMany({
        where: { id: { in: taxIds }, company_id: companyId, kind: 'RETENTION' },
        select: { id: true },
      });
      if (valid.length !== taxIds.length) {
        return { data: null, error: 'Alguna retención tiene un tipo inválido' };
      }
    }

    // Validar que cada supplier_payment_method_id pertenezca al supplier de la OP
    const supplierMethodIds = parsed.data.payments
      .map((p) => p.supplier_payment_method_id)
      .filter((v): v is string => !!v);
    if (supplierMethodIds.length > 0) {
      if (!parsed.data.supplier_id) {
        return {
          data: null,
          error: 'No se puede asignar destino del proveedor sin proveedor',
        };
      }
      const found = await prisma.supplier_payment_methods.findMany({
        where: {
          id: { in: supplierMethodIds },
          company_id: companyId,
          supplier_id: parsed.data.supplier_id,
        },
        select: { id: true },
      });
      if (found.length !== new Set(supplierMethodIds).size) {
        return {
          data: null,
          error: 'Un destino del proveedor no pertenece al proveedor seleccionado',
        };
      }
    }

    const last = await prisma.payment_orders.findFirst({
      where: { company_id: companyId },
      orderBy: { number: 'desc' },
      select: { number: true },
    });
    const nextNumber = (last?.number ?? 0) + 1;
    const fullNumber = `OP-${String(nextNumber).padStart(5, '0')}`;

    const { order, affectedOrderIds } = await prisma.$transaction(async (tx) => {
      const created = await tx.payment_orders.create({
      data: {
        company_id: companyId,
        supplier_id: parsed.data.supplier_id || null,
        number: nextNumber,
        full_number: fullNumber,
        date: new Date(parsed.data.date),
        scheduled_payment_date: parsed.data.scheduled_payment_date
          ? new Date(parsed.data.scheduled_payment_date)
          : null,
        currency: orderCurrency,
        exchange_rate: parsed.data.exchange_rate ?? 1,
        total_amount: Math.round(totalAmount * 100) / 100,
        retentions_total: retentionsTotal,
        credits_total: creditsTotal,
        net_to_pay: netToPay,
        notes: parsed.data.notes || null,
        status: 'DRAFT',
        created_by: user.id,
        items: {
          create: itemsWithConversion.map((i, idx) => ({
            invoice_id: i.invoice_id || null,
            expense_id: i.expense_id || null,
            is_on_account: i.is_on_account ?? false,
            // amount queda en la moneda del comprobante para que el saldo de la
            // factura cierre contra su propio total.
            amount: i.amount,
            currency: i.itemCurrency,
            exchange_rate: i.rate,
            amount_in_order_currency: i.converted,
            discount_pct: Math.round((i.discount_pct ?? 0) * 100) / 100,
            discount_amount: discountAmounts[idx],
          })),
        },
        payments: {
          create: parsed.data.payments.map((p) => ({
            payment_method: p.payment_method,
            amount: parseFloat(p.amount),
            cash_register_id: p.cash_register_id || null,
            bank_account_id: p.bank_account_id || null,
            supplier_payment_method_id: p.supplier_payment_method_id || null,
            check_number: p.check_number || null,
            check_id: p.check_id || null,
            card_last4: p.card_last4 || null,
            reference: p.reference || null,
          })),
        },
        ...(retentions.length > 0 ? { retentions: { create: retentions } } : {}),
      },
      });

      await persistOrderCredits(tx, {
        orderId: created.id,
        companyId,
        supplierId: parsed.data.supplier_id || null,
        userId: user.id!,
        credits,
      });

      // Una factura en borrador imputada a la OP pasa a Confirmada (TKT-905).
      const { affectedOrderIds } = await confirmDraftPurchaseInvoices(
        orderInvoiceIds(parsed.data.items),
        tx
      );

      return { order: created, affectedOrderIds };
    });

    await recalcInvoicingStatusMany(affectedOrderIds);
    revalidatePath('/dashboard/treasury');
    revalidatePath('/dashboard/purchasing');

    // Notificar a usuarios con tesoreria.confirm (excepto al creador).
    await createNotification({
      typeCode: 'payment_orders.pending_confirmation',
      companyId,
      metadata: {
        number: fullNumber,
        paymentOrderId: order.id,
      },
      excludeProfileIds: [user.id],
    });

    return { data: order, error: null };
  } catch (error) {
    console.error('Error creating payment order:', error);
    return { data: null, error: error instanceof Error ? error.message : String(error) };
  }
}

export async function updatePaymentOrder(id: string, data: PaymentOrderFormData) {
  const { companyId } = await getActionContext();
  if (!companyId) return { data: null, error: 'No company selected' };

  const user = await fetchCurrentUser();
  if (!user?.id) return { data: null, error: 'No autenticado' };

  const existing = await prisma.payment_orders.findFirst({
    where: { id, company_id: companyId },
    select: { id: true, status: true },
  });
  if (!existing) return { data: null, error: 'Orden no encontrada' };
  if (existing.status !== 'DRAFT') {
    return { data: null, error: 'Solo se pueden editar OPs en borrador' };
  }

  const parsed = paymentOrderSchema.safeParse(data);
  if (!parsed.success) {
    const firstIssue = parsed.error.issues[0];
    return { data: null, error: firstIssue?.message ?? 'Datos inválidos' };
  }

  try {
    await requirePermission('tesoreria.update');
    // Igual que en createPaymentOrder: el total se suma en la moneda de la orden
    // para no mezclar dólares con pesos (tsk-576).
    const orderCurrency = parsed.data.currency ?? 'ARS';
    const orderRef = { currency: orderCurrency, exchange_rate: parsed.data.exchange_rate ?? 1 };
    const itemsWithConversion = parsed.data.items.map((i) => {
      const amount = parseFloat(i.amount);
      const itemCurrency = i.currency ?? 'ARS';
      const rate = effectiveRate(
        { currency: itemCurrency, exchange_rate: i.exchange_rate ?? 1, rate_override: i.rate_override ?? null },
        orderRef
      );
      return {
        ...i,
        amount,
        itemCurrency,
        rate,
        converted: convertAmount({ amount, from: itemCurrency, to: orderCurrency, rate }),
      };
    });
    const totalAmount = itemsWithConversion.reduce((acc, i) => acc + i.converted, 0);
    const retentions = (parsed.data.retentions ?? []).map((r) => ({
      tax_type_id: r.tax_type_id,
      base_amount: Math.round(Number(r.base_amount) * 100) / 100,
      rate: Number(r.rate),
      amount: Math.round(Number(r.amount) * 100) / 100,
      notes: r.notes?.trim() || null,
    }));
    const retentionsTotal = retentions.reduce((s, r) => s + r.amount, 0);
    const credits = convertCredits(parsed.data.credits, orderRef);
    const creditsTotal = Math.round(credits.reduce((acc, c) => acc + c.converted, 0) * 100) / 100;
    const netToPay = Math.round((totalAmount - retentionsTotal - creditsTotal) * 100) / 100;
    const discountAmounts = itemDiscountAmounts(itemsWithConversion, creditsTotal);

    if (retentions.length > 0) {
      const taxIds = Array.from(new Set(retentions.map((r) => r.tax_type_id)));
      const valid = await prisma.tax_types.findMany({
        where: { id: { in: taxIds }, company_id: companyId, kind: 'RETENTION' },
        select: { id: true },
      });
      if (valid.length !== taxIds.length) {
        return { data: null, error: 'Alguna retención tiene un tipo inválido' };
      }
    }

    const supplierMethodIds = parsed.data.payments
      .map((p) => p.supplier_payment_method_id)
      .filter((v): v is string => !!v);
    if (supplierMethodIds.length > 0) {
      if (!parsed.data.supplier_id) {
        return {
          data: null,
          error: 'No se puede asignar destino del proveedor sin proveedor',
        };
      }
      const found = await prisma.supplier_payment_methods.findMany({
        where: {
          id: { in: supplierMethodIds },
          company_id: companyId,
          supplier_id: parsed.data.supplier_id,
        },
        select: { id: true },
      });
      if (found.length !== new Set(supplierMethodIds).size) {
        return {
          data: null,
          error: 'Un destino del proveedor no pertenece al proveedor seleccionado',
        };
      }
    }

    const confirmed = await prisma.$transaction(async (tx) => {
      await tx.payment_order_items.deleteMany({ where: { payment_order_id: id } });
      await tx.payment_order_payments.deleteMany({ where: { payment_order_id: id } });
      await tx.payment_order_retentions.deleteMany({ where: { payment_order_id: id } });
      // La orden está en borrador: sus imputaciones de NC se rehacen enteras,
      // no se revierten (nunca llegaron a afectar el saldo de una factura).
      await tx.credit_note_applications.deleteMany({ where: { payment_order_id: id } });

      await tx.payment_orders.update({
        where: { id },
        data: {
          supplier_id: parsed.data.supplier_id || null,
          date: new Date(parsed.data.date),
          scheduled_payment_date: parsed.data.scheduled_payment_date
            ? new Date(parsed.data.scheduled_payment_date)
            : null,
          currency: orderCurrency,
          exchange_rate: parsed.data.exchange_rate ?? 1,
          total_amount: Math.round(totalAmount * 100) / 100,
          retentions_total: retentionsTotal,
          credits_total: creditsTotal,
          net_to_pay: netToPay,
          notes: parsed.data.notes || null,
          items: {
            create: itemsWithConversion.map((i, idx) => ({
              invoice_id: i.invoice_id || null,
              expense_id: i.expense_id || null,
              is_on_account: i.is_on_account ?? false,
              amount: i.amount,
              currency: i.itemCurrency,
              exchange_rate: i.rate,
              amount_in_order_currency: i.converted,
              // Antes no se guardaba: editar un borrador perdía el % de descuento.
              discount_pct: Math.round((i.discount_pct ?? 0) * 100) / 100,
              discount_amount: discountAmounts[idx],
            })),
          },
          payments: {
            create: parsed.data.payments.map((p) => ({
              payment_method: p.payment_method,
              amount: parseFloat(p.amount),
              cash_register_id: p.cash_register_id || null,
              bank_account_id: p.bank_account_id || null,
              supplier_payment_method_id: p.supplier_payment_method_id || null,
              check_number: p.check_number || null,
              check_id: p.check_id || null,
              card_last4: p.card_last4 || null,
              reference: p.reference || null,
            })),
          },
          ...(retentions.length > 0 ? { retentions: { create: retentions } } : {}),
        },
      });

      await persistOrderCredits(tx, {
        orderId: id,
        companyId,
        supplierId: parsed.data.supplier_id || null,
        userId: user.id!,
        credits,
        excludeOrderId: id,
      });

      // Igual que al crear: las facturas en borrador imputadas se confirman (TKT-905).
      return confirmDraftPurchaseInvoices(orderInvoiceIds(parsed.data.items), tx);
    });

    await recalcInvoicingStatusMany(confirmed.affectedOrderIds);
    revalidatePath('/dashboard/purchasing');
    revalidatePath('/dashboard/treasury');
    revalidatePath(`/dashboard/treasury/payment-orders/${id}`);
    return { data: { id }, error: null };
  } catch (error) {
    console.error('Error updating payment order:', error);
    return { data: null, error: error instanceof Error ? error.message : String(error) };
  }
}

/**
 * Confirma una orden de pago. Por cada payment genera:
 *   - CASH → cash_movement tipo EXPENSE en la caja (requiere sesión abierta)
 *   - TRANSFER / DEBIN_CREDIN → bank_movement tipo TRANSFER_OUT + actualiza balance
 *   - DEBIT_CARD / CREDIT_CARD / AUTOMATIC_DEBIT → bank_movement tipo DEBIT + actualiza balance
 *   - CHECK → solo queda registrado en payment_order_payments.check_number
 *     (el cheque propio se carga aparte desde el módulo de cheques)
 *   - ACCOUNT → no impacta tesorería (cuenta corriente con proveedor)
 * Todo en una transacción: si cualquier paso falla, aborta la confirmación.
 */
export async function confirmPaymentOrder(id: string) {
  const { companyId } = await getActionContext();
  if (!companyId) return { error: 'No company selected' };

  const user = await fetchCurrentUser();
  if (!user?.id) return { error: 'No autenticado' };

  try {
    await requirePermission('tesoreria.confirm');
    const order = await prisma.payment_orders.findFirst({
      where: { id, company_id: companyId },
      include: {
        payments: true,
        retentions: true,
        supplier: { select: { id: true, business_name: true, tax_id: true } },
      },
    });
    if (!order) return { error: 'Orden no encontrada' };
    if (order.status !== 'DRAFT') return { error: 'Solo se pueden confirmar órdenes en borrador' };

    // Validaciones previas (fallan fuera de transacción para mensajes claros)
    for (const p of order.payments) {
      if (p.payment_method === 'CASH') {
        if (!p.cash_register_id) {
          return { error: 'Hay un pago en efectivo sin caja asignada' };
        }
        const openSession = await prisma.cash_register_sessions.findFirst({
          where: {
            cash_register_id: p.cash_register_id,
            company_id: companyId,
            status: 'OPEN',
          },
          select: { id: true },
        });
        if (!openSession) {
          const register = await prisma.cash_registers.findUnique({
            where: { id: p.cash_register_id },
            select: { code: true, company_id: true },
          });
          // Diagnóstico: si la caja existe pero pertenece a otra empresa, el
          // cash_register_id que llegó del payment es inconsistente con la
          // sesión activa. Tirar mensaje específico.
          if (register && register.company_id !== companyId) {
            return {
              error: `La caja ${register.code} pertenece a otra empresa. Recargá la página y volvé a seleccionar la caja.`,
            };
          }
          return {
            error: `La caja ${register?.code ?? ''} no tiene sesión abierta. Abrila antes de confirmar.`,
          };
        }
      }
      if (
        (p.payment_method === 'TRANSFER' ||
          p.payment_method === 'DEBIT_CARD' ||
          p.payment_method === 'CREDIT_CARD' ||
          p.payment_method === 'DEBIN_CREDIN' ||
          p.payment_method === 'AUTOMATIC_DEBIT') &&
        !p.bank_account_id
      ) {
        return {
          error:
            'Hay un pago con tarjeta/transferencia/DEBIN/CREDIN/débito automático sin cuenta bancaria asignada',
        };
      }
      if (p.bank_account_id) {
        const account = await prisma.bank_accounts.findUnique({
          where: { id: p.bank_account_id },
          select: { status: true },
        });
        if (account?.status === 'CLOSED') {
          return { error: 'Una de las cuentas bancarias del pago está cerrada' };
        }
      }
      if (p.payment_method === 'CHECK') {
        if (!p.check_id) {
          return { error: 'Hay un pago con cheque sin cheque asignado' };
        }
        const chk = await prisma.checks.findFirst({
          where: { id: p.check_id, company_id: companyId },
          select: { id: true, type: true, status: true, check_number: true },
        });
        if (!chk) return { error: 'Un cheque asignado a un pago no existe' };
        if (chk.status !== 'PORTFOLIO') {
          return {
            error: `El cheque ${chk.check_number} ya no está en cartera (${CHECK_STATUS_LABELS[chk.status] ?? chk.status})`,
          };
        }
        const usedElsewhere = await prisma.payment_order_payments.findFirst({
          where: {
            check_id: p.check_id,
            payment_order_id: { not: order.id },
            payment_order: { status: { not: 'CANCELLED' } },
          },
          select: { id: true },
        });
        if (usedElsewhere) {
          return { error: `El cheque ${chk.check_number} ya está asignado a otra orden de pago` };
        }
      }
    }

    // Ejecutar en transacción: confirmar + generar movimientos.
    // Una orden cubierta enteramente por créditos de NC no tiene pagos, así que
    // este recorrido queda vacío y no se toca caja ni banco: no hay plata que
    // mover (TKT-586).
    await prisma.$transaction(async (tx) => {
      for (const p of order.payments) {
        const amount = Number(p.amount);

        if (p.payment_method === 'CASH' && p.cash_register_id) {
          const session = await tx.cash_register_sessions.findFirst({
            where: { cash_register_id: p.cash_register_id, status: 'OPEN' },
            select: { id: true },
          });
          if (!session) throw new Error('Sesión de caja cerrada durante la confirmación');

          await tx.cash_movements.create({
            data: {
              session_id: session.id,
              cash_register_id: p.cash_register_id,
              company_id: companyId,
              type: 'EXPENSE',
              amount,
              description: `Orden de pago ${order.full_number}`,
              reference: p.reference || order.full_number,
              payment_order_id: order.id,
              created_by: user.id!,
            },
          });
        }

        if (
          (p.payment_method === 'TRANSFER' ||
            p.payment_method === 'DEBIT_CARD' ||
            p.payment_method === 'CREDIT_CARD' ||
            p.payment_method === 'DEBIN_CREDIN' ||
            p.payment_method === 'AUTOMATIC_DEBIT') &&
          p.bank_account_id
        ) {
          // DEBIN/CREDIN y TRANSFER son transferencias electrónicas (TRANSFER_OUT);
          // las tarjetas y el débito automático se registran como DEBIT. Todas
          // restan del saldo de la cuenta.
          const movementType =
            p.payment_method === 'DEBIT_CARD' ||
            p.payment_method === 'CREDIT_CARD' ||
            p.payment_method === 'AUTOMATIC_DEBIT'
              ? 'DEBIT'
              : 'TRANSFER_OUT';

          const account = await tx.bank_accounts.findUnique({
            where: { id: p.bank_account_id },
            select: { balance: true },
          });
          if (!account) throw new Error('Cuenta bancaria no encontrada');

          await tx.bank_movements.create({
            data: {
              bank_account_id: p.bank_account_id,
              company_id: companyId,
              type: movementType,
              amount,
              date: new Date(),
              description: `Orden de pago ${order.full_number}`,
              reference: p.reference || order.full_number,
              payment_order_id: order.id,
              created_by: user.id!,
            },
          });

          await tx.bank_accounts.update({
            where: { id: p.bank_account_id },
            data: { balance: Number(account.balance) - amount },
          });
        }

        // CHECK: cambia el estado del cheque vinculado y lo ata a la OP.
        //  - Tercero  → ENDOSADO (endosado al proveedor de la OP)
        //  - Propio   → ENTREGADO (al proveedor)
        // No genera bank_movement automático: el cheque propio impacta el banco
        // cuando se debita (status CASHED), gestionado desde el módulo de cheques.
        if (p.payment_method === 'CHECK' && p.check_id) {
          const chk = await tx.checks.findUnique({
            where: { id: p.check_id },
            select: { type: true, status: true, notes: true },
          });
          if (!chk) throw new Error('El cheque del pago no existe');
          if (chk.status !== 'PORTFOLIO') {
            throw new Error('El cheque ya no está en cartera al confirmar');
          }
          const supplierName = order.supplier?.business_name ?? null;
          const supplierTaxId = order.supplier?.tax_id ?? null;
          const opRef = `OP ${order.full_number}`;
          const notes = chk.notes ? `${chk.notes} · ${opRef}` : opRef;

          if (chk.type === 'THIRD_PARTY') {
            await tx.checks.update({
              where: { id: p.check_id },
              data: {
                status: 'ENDORSED',
                endorsed_at: new Date(),
                endorsed_to_name: supplierName,
                endorsed_to_tax_id: supplierTaxId,
                supplier_id: order.supplier_id,
                payment_order_payment_id: p.id,
                notes,
              },
            });
          } else {
            await tx.checks.update({
              where: { id: p.check_id },
              data: {
                status: 'DELIVERED',
                payee_name: supplierName,
                supplier_id: order.supplier_id,
                payment_order_payment_id: p.id,
                notes,
              },
            });
          }
        }
        // ACCOUNT: no impacta tesorería.
      }

      // Asignar certificate_number a las retenciones que aún no lo tengan.
      // Numeración secuencial por (company, tax_type) atómica vía upsert.
      for (const r of order.retentions) {
        if (r.certificate_number) continue;
        const number = await nextCertificateNumber(tx, companyId, r.tax_type_id);
        await tx.payment_order_retentions.update({
          where: { id: r.id },
          data: { certificate_number: number },
        });
      }

      await tx.payment_orders.update({
        where: { id },
        data: { status: 'CONFIRMED', confirmed_at: new Date(), confirmed_by: user.id! },
      });
    });

    revalidatePath('/dashboard/treasury');
    revalidatePath(`/dashboard/treasury/payment-orders/${id}`);
    return { error: null };
  } catch (error) {
    console.error('Error confirming payment order:', error);
    return { error: String(error) };
  }
}

/**
 * Marca una OP en estado CONFIRMED como PAID, recalcula el estado de las
 * facturas asociadas y dispara el mail al proveedor con el PDF adjunto.
 * - Estado terminal: no se puede revertir.
 * - Si el mail falla, NO se revierte la transición.
 */
export async function markPaymentOrderAsPaid(id: string): Promise<{
  ok: boolean;
  error?: string;
  emailStatus?: 'SENT' | 'NO_EMAIL' | 'FAILED';
  errorMessage?: string;
}> {
  const { companyId } = await getActionContext();
  if (!companyId) return { ok: false, error: 'No company selected' };

  const user = await fetchCurrentUser();
  if (!user?.id) return { ok: false, error: 'No autenticado' };

  try {
    await requirePermission('tesoreria.pay');
    const order = await prisma.payment_orders.findFirst({
      where: { id, company_id: companyId },
      select: { id: true, status: true, items: { select: { invoice_id: true, expense_id: true } } },
    });
    if (!order) return { ok: false, error: 'Orden no encontrada' };
    if (order.status !== 'CONFIRMED') {
      return {
        ok: false,
        error: 'Solo se pueden marcar como pagadas las órdenes confirmadas',
      };
    }

    const invoiceIds = Array.from(
      new Set(order.items.map((i) => i.invoice_id).filter((v): v is string => !!v))
    );
    const expenseIds = Array.from(
      new Set(order.items.map((i) => i.expense_id).filter((v): v is string => !!v))
    );

    const { affectedOrderIds } = await prisma.$transaction(async (tx) => {
      await tx.payment_orders.update({
        where: { id },
        data: {
          status: 'PAID',
          paid_at: new Date(),
          paid_by: user.id!,
        },
      });

      // Una factura que siga en borrador (OP creada antes de que se confirmaran
      // solas) se confirma acá: el recálculo de pago ignora los borradores y la
      // factura nunca llegaba a "Pagada" (TKT-905).
      const confirmedDrafts = await confirmDraftPurchaseInvoices(invoiceIds, tx);

      // El estado de cada factura se deriva con el criterio unificado:
      // cobertura = pagos imputados (+ lo condonado por descuento) + NC aplicadas.
      await recalcPurchaseInvoiceStatusMany(invoiceIds, tx);

      // Actualizar status de gastos vinculados. En lote por el mismo motivo que
      // las facturas: un gasto por iteración costaba findUnique + aggregate +
      // update y hacía crecer la transacción de forma lineal.
      if (expenseIds.length > 0) {
        const [expenses, paidGroups] = await Promise.all([
          tx.expenses.findMany({
            where: { id: { in: expenseIds } },
            select: { id: true, amount: true, status: true },
          }),
          tx.payment_order_items.groupBy({
            by: ['expense_id'],
            where: { expense_id: { in: expenseIds }, payment_order: { status: 'PAID' } },
            _sum: { amount: true, discount_amount: true },
          }),
        ]);

        // Lo condonado por descuento cancela el gasto igual que lo pagado.
        const paidByExpense = new Map<string, number>();
        for (const g of paidGroups) {
          if (g.expense_id) {
            paidByExpense.set(
              g.expense_id,
              Number(g._sum.amount ?? 0) + Number(g._sum.discount_amount ?? 0)
            );
          }
        }

        const idsByNextStatus = new Map<'PAID' | 'PARTIAL_PAID', string[]>();
        for (const expense of expenses) {
          if (expense.status === 'CANCELLED') continue;

          const paidSum = paidByExpense.get(expense.id) ?? 0;
          const total = Number(expense.amount);

          let nextStatus: 'PAID' | 'PARTIAL_PAID' | null = null;
          if (paidSum >= total - 0.005) nextStatus = 'PAID';
          else if (paidSum > 0) nextStatus = 'PARTIAL_PAID';

          if (!nextStatus || expense.status === nextStatus) continue;
          const pending = idsByNextStatus.get(nextStatus);
          if (pending) pending.push(expense.id);
          else idsByNextStatus.set(nextStatus, [expense.id]);
        }

        for (const [status, ids] of idsByNextStatus) {
          await tx.expenses.updateMany({ where: { id: { in: ids } }, data: { status } });
        }
      }

      return confirmedDrafts;
    },
    // El cuerpo ya no crece con la cantidad de ítems, pero el default de Prisma
    // (5 s) deja poco margen ante una OP muy grande o una base con latencia alta.
    { timeout: 30_000, maxWait: 10_000 });

    // La OP ya quedó pagada: si falla el recálculo de las OCs no se informa como
    // error (se corrige al próximo recálculo de esa OC).
    try {
      await recalcInvoicingStatusMany(affectedOrderIds);
    } catch (err) {
      console.error('Error recalculando facturación de OCs tras pagar la OP:', err);
    }

    // Mail al proveedor (fuera de la transacción)
    let emailStatus: 'SENT' | 'NO_EMAIL' | 'FAILED' = 'FAILED';
    let errorMessage: string | undefined;
    try {
      const result = await sendPaymentOrderPaidEmail(id, companyId);
      emailStatus = result.status;
      errorMessage = result.errorMessage;
    } catch (err) {
      console.error('Error enviando mail de OP pagada:', err);
      errorMessage = err instanceof Error ? err.message : 'Error inesperado';
    }

    revalidatePath('/dashboard/treasury');
    revalidatePath(`/dashboard/treasury/payment-orders/${id}`);
    for (const invId of invoiceIds) {
      revalidatePath(`/dashboard/purchasing/invoices/${invId}`);
    }
    for (const expId of expenseIds) {
      revalidatePath(`/dashboard/purchasing/expenses/${expId}`);
    }

    return { ok: true, emailStatus, errorMessage };
  } catch (error) {
    console.error('Error marcando OP como pagada:', error);
    return { ok: false, error: String(error) };
  }
}

/**
 * Anula una OP. Si estaba en CONFIRMED, genera asientos de reverso (no borra
 * los originales) para preservar audit trail:
 *  - bank_movements: TRANSFER_OUT → TRANSFER_IN, DEBIT → DEPOSIT, repone balance.
 *  - cash_movements: EXPENSE → INCOME en la sesión OPEN actual de la caja
 *    (si no hay sesión abierta, falla con mensaje claro).
 * Las OP en estado PAID son terminales y no se pueden anular.
 */
export async function cancelPaymentOrder(id: string) {
  const { companyId } = await getActionContext();
  if (!companyId) return { error: 'No company selected' };

  const user = await fetchCurrentUser();
  if (!user?.id) return { error: 'No autenticado' };

  try {
    await requirePermission('tesoreria.update');
    const order = await prisma.payment_orders.findFirst({
      where: { id, company_id: companyId },
      select: { id: true, status: true, full_number: true },
    });
    if (!order) return { error: 'Orden no encontrada' };
    if (order.status === 'CANCELLED') return { error: 'Ya está anulada' };
    // Esto también cubre los pagos a cuenta: el saldo a favor solo nace de OPs
    // pagadas, así que una OP cuyo crédito ya se imputó nunca llega hasta acá.
    if (order.status === 'PAID') return { error: 'No se puede anular una OP pagada' };

    const wasConfirmed = order.status === 'CONFIRMED';

    await prisma.$transaction(async (tx) => {
      if (wasConfirmed) {
        // Reverso de bank_movements asociados a la OP
        const bankMovements = await tx.bank_movements.findMany({
          where: { payment_order_id: order.id },
        });
        for (const bm of bankMovements) {
          const reverseType: 'TRANSFER_IN' | 'DEPOSIT' =
            bm.type === 'TRANSFER_OUT' ? 'TRANSFER_IN' : 'DEPOSIT';

          await tx.bank_movements.create({
            data: {
              bank_account_id: bm.bank_account_id,
              company_id: companyId,
              type: reverseType,
              amount: bm.amount,
              date: new Date(),
              description: `Anulación OP ${order.full_number}`,
              reference: `REV-${bm.reference || order.full_number}`,
              payment_order_id: order.id,
              created_by: user.id!,
            },
          });

          const account = await tx.bank_accounts.findUnique({
            where: { id: bm.bank_account_id },
            select: { balance: true },
          });
          if (account) {
            await tx.bank_accounts.update({
              where: { id: bm.bank_account_id },
              data: { balance: Number(account.balance) + Number(bm.amount) },
            });
          }
        }

        // Reverso de cash_movements asociados a la OP
        const cashMovements = await tx.cash_movements.findMany({
          where: { payment_order_id: order.id, type: 'EXPENSE' },
        });
        for (const cm of cashMovements) {
          const openSession = await tx.cash_register_sessions.findFirst({
            where: { cash_register_id: cm.cash_register_id, status: 'OPEN' },
            select: { id: true },
          });
          if (!openSession) {
            const register = await tx.cash_registers.findUnique({
              where: { id: cm.cash_register_id },
              select: { code: true },
            });
            throw new Error(
              `No hay sesión de caja abierta${register?.code ? ` en ${register.code}` : ''} para revertir el movimiento de efectivo. Abrí la caja antes de anular esta OP.`
            );
          }
          await tx.cash_movements.create({
            data: {
              session_id: openSession.id,
              cash_register_id: cm.cash_register_id,
              company_id: companyId,
              type: 'INCOME',
              amount: cm.amount,
              description: `Anulación OP ${order.full_number}`,
              reference: `REV-${cm.reference || order.full_number}`,
              payment_order_id: order.id,
              created_by: user.id!,
            },
          });
        }

        // Reverso de cheques: los endosados/entregados por esta OP vuelven a
        // cartera (PORTFOLIO) y se limpia el endoso/entrega y el vínculo.
        const checkPayments = await tx.payment_order_payments.findMany({
          where: { payment_order_id: order.id, check_id: { not: null } },
          select: { check_id: true },
        });
        for (const cp of checkPayments) {
          if (!cp.check_id) continue;
          const chk = await tx.checks.findUnique({
            where: { id: cp.check_id },
            select: { status: true },
          });
          if (!chk || (chk.status !== 'ENDORSED' && chk.status !== 'DELIVERED')) continue;
          await tx.checks.update({
            where: { id: cp.check_id },
            data: {
              status: 'PORTFOLIO',
              endorsed_at: null,
              endorsed_to_name: null,
              endorsed_to_tax_id: null,
              payee_name: null,
              payment_order_payment_id: null,
            },
          });
        }
      }

      // Los créditos de NC que tomó la orden vuelven a estar disponibles. Se
      // marcan revertidos en vez de borrarse: la imputación existió y queda
      // como rastro, igual que los asientos de reverso de tesorería.
      await tx.credit_note_applications.updateMany({
        where: { payment_order_id: order.id, reversed_at: null },
        data: { reversed_at: new Date(), reversed_by: user.id! },
      });

      await tx.payment_orders.update({
        where: { id },
        data: { status: 'CANCELLED' },
      });
    });

    revalidatePath('/dashboard/treasury');
    revalidatePath(`/dashboard/treasury/payment-orders/${id}`);
    revalidatePath('/dashboard/treasury/pending-balances');
    return { error: null };
  } catch (error) {
    console.error('Error cancelling payment order:', error);
    return { error: error instanceof Error ? error.message : String(error) };
  }
}
