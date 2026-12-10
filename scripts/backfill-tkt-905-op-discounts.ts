/**
 * Backfill TKT-905: facturas que una OP pagada no llevó a "Pagada".
 *
 * Dos causas, que este script corrige sobre los datos existentes:
 *
 *  1. Descuentos de OP. Hasta ahora solo se guardaba el % y lo pagado, así que
 *     una factura pagada con descuento quedaba en "Pago parcial" con el
 *     descuento como saldo. Se completa `payment_order_items.discount_amount`
 *     reconstruyendo la base de cada línea igual que el formulario al editar un
 *     borrador (`discountAmountsByLine`).
 *  2. Facturas en borrador imputadas a una OP. El recálculo de pago ignora los
 *     borradores, así que nunca pasaban a "Pagada". Se confirman (como el botón
 *     "Confirmar" de la factura) las que estén en una OP no anulada.
 *
 * Después recalcula el estado de pago de toda factura con ítems en OPs pagadas
 * y el estado de facturación de las OCs de las facturas confirmadas.
 *
 * Uso (toma DATABASE_URL de .env, o de la variable de entorno si se pasa):
 *   npx tsx scripts/backfill-tkt-905-op-discounts.ts           # simulación
 *   npx tsx scripts/backfill-tkt-905-op-discounts.ts --apply   # escribe
 *
 * Requiere la migración 20261209190000_payment_order_items_discount_amount.
 * La simulación corre todo dentro de una transacción que se deshace al final.
 * Es idempotente: una segunda corrida no encuentra nada que cambiar.
 */
import 'dotenv/config';
import { prisma } from '@/shared/lib/prisma';
import { discountAmountsByLine } from '@/modules/treasury/shared/payment-order-discount';
import { confirmDraftPurchaseInvoices } from '@/shared/lib/purchase-invoice-confirm';
import { recalcPurchaseInvoiceStatusMany } from '@/shared/lib/purchase-invoice-status';
import { recalcInvoicingStatusMany } from '@/shared/lib/recalc-invoicing-status';
import { CREDIT_NOTE_VOUCHER_TYPES } from '@/shared/lib/purchase-invoice-balance';

class DryRun extends Error {}

async function main() {
  const apply = process.argv.includes('--apply');
  let affectedOrderIds = new Set<string>();

  try {
    await prisma.$transaction(
      async (tx) => {
        // ── 1. discount_amount de los ítems con descuento ──────────────────
        const orders = await tx.payment_orders.findMany({
          where: { items: { some: { discount_pct: { gt: 0 } } } },
          select: {
            id: true,
            full_number: true,
            credits_total: true,
            items: {
              select: {
                id: true,
                amount: true,
                amount_in_order_currency: true,
                discount_pct: true,
                discount_amount: true,
                is_on_account: true,
              },
              orderBy: { id: 'asc' },
            },
          },
        });

        let discountChanges = 0;
        for (const order of orders) {
          const discounts = discountAmountsByLine(
            order.items.map((i) => {
              const amount = Number(i.amount);
              const converted = Number(i.amount_in_order_currency);
              return {
                amount,
                discountPct: Number(i.discount_pct),
                toOrderRate: amount > 0 && converted > 0 ? converted / amount : 1,
                isOnAccount: i.is_on_account,
              };
            }),
            Number(order.credits_total)
          );
          for (const [idx, item] of order.items.entries()) {
            if (Math.abs(Number(item.discount_amount) - discounts[idx]) < 0.005) continue;
            console.log(
              `  ${order.full_number}: ítem ${item.id} pagado ${Number(item.amount)} ` +
                `al ${Number(item.discount_pct)}% → condonado ${discounts[idx]}`
            );
            await tx.payment_order_items.update({
              where: { id: item.id },
              data: { discount_amount: discounts[idx] },
            });
            discountChanges++;
          }
        }
        console.log(`Ítems con descuento a completar: ${discountChanges}\n`);

        // ── 2. Facturas en borrador imputadas a OPs no anuladas ────────────
        const drafts = await tx.purchase_invoices.findMany({
          where: {
            status: 'DRAFT',
            voucher_type: { notIn: CREDIT_NOTE_VOUCHER_TYPES as any },
            payment_order_items: { some: { payment_order: { status: { not: 'CANCELLED' } } } },
          },
          select: { id: true, full_number: true, supplier: { select: { business_name: true } } },
        });
        for (const d of drafts) {
          console.log(`  ${d.full_number} (${d.supplier?.business_name ?? '?'}): DRAFT -> CONFIRMED`);
        }
        const confirmed = await confirmDraftPurchaseInvoices(
          drafts.map((d) => d.id),
          tx
        );
        affectedOrderIds = confirmed.affectedOrderIds;
        console.log(`Facturas en borrador a confirmar: ${confirmed.confirmed.length}\n`);

        // ── 3. Estado de pago de las facturas con OPs pagadas ──────────────
        const paidInvoices = await tx.purchase_invoices.findMany({
          where: { payment_order_items: { some: { payment_order: { status: 'PAID' } } } },
          select: { id: true, full_number: true, status: true },
        });
        const before = new Map(paidInvoices.map((i) => [i.id, i.status as string]));
        await recalcPurchaseInvoiceStatusMany(
          paidInvoices.map((i) => i.id),
          tx
        );
        const after = await tx.purchase_invoices.findMany({
          where: { id: { in: paidInvoices.map((i) => i.id) } },
          select: { id: true, full_number: true, status: true },
        });
        let statusChanges = 0;
        for (const inv of after) {
          const prev = before.get(inv.id);
          if (prev === inv.status) continue;
          console.log(`  ${inv.full_number}: ${prev} -> ${inv.status}`);
          statusChanges++;
        }
        console.log(`Facturas con estado de pago corregido: ${statusChanges}`);

        if (!apply) throw new DryRun();
      },
      { timeout: 120_000, maxWait: 10_000 }
    );
  } catch (err) {
    if (err instanceof DryRun) {
      console.log(
        `\nSimulación (no se escribió nada). OCs cuyo estado de facturación se ` +
          `recalcularía: ${affectedOrderIds.size}.\nVolvé a correr con --apply para escribir los cambios.`
      );
      return;
    }
    throw err;
  }

  // Fuera de la transacción: usa el cliente global y tiene que ver lo confirmado.
  await recalcInvoicingStatusMany(affectedOrderIds);
  console.log(`\nListo. OCs con estado de facturación recalculado: ${affectedOrderIds.size}.`);
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
