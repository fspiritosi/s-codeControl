'use client';

import { useForm, useFieldArray, useWatch } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import {
  purchaseInvoiceSchema,
  PURCHASE_INVOICE_ATTACHMENT_ALLOWED_MIME,
  PURCHASE_INVOICE_ATTACHMENT_MAX_BYTES,
} from '@/modules/purchasing/shared/validators';
import { VOUCHER_TYPE_LABELS } from '@/modules/purchasing/shared/types';
import {
  coerceVoucherTypeForSupplier,
  getVoucherTypeSupplierError,
  isVatFreeVoucherType,
  isVoucherTypeAllowedForSupplier,
} from '@/shared/lib/purchase-voucher-rules';
import {
  createPurchaseInvoice,
  updatePurchaseInvoice,
  preparePurchaseInvoiceAttachmentUpload,
  confirmPurchaseInvoiceAttachmentUpload,
  getInvoicesForCreditNote,
} from '@/modules/purchasing/features/invoices/list/actions.server';
import { storage } from '@/shared/lib/storage';
import {
  getOrdersForInvoicing,
  getPurchaseOrderLinesForInvoicingBulk,
} from '@/modules/purchasing/features/purchase-orders/list/actions.server';
import { Alert, AlertDescription, AlertTitle } from '@/shared/components/ui/alert';
import { Badge } from '@/shared/components/ui/badge';
import { Button } from '@/shared/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/shared/components/ui/card';
import { Form, FormControl, FormField, FormItem, FormLabel, FormMessage } from '@/shared/components/ui/form';
import { Input } from '@/shared/components/ui/input';
import { MultiSelectCombobox } from '@/shared/components/ui/multi-select-combobox';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/shared/components/ui/select';
import { SearchableSelect } from '@/shared/components/ui/searchable-select';
import { SupplierCuitHint } from '@/shared/components/common/SupplierCuitHint';
import { formatCuit, supplierOption } from '@/shared/lib/cuit';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/shared/components/ui/table';
import { toast } from 'sonner';
import { formatCurrencyIn } from '@/shared/lib/utils/formatters';
import { getLatestExchangeRate } from '@/shared/actions/exchange-rates';
import { useRouter } from 'next/navigation';
import { Plus, Trash2, LinkIcon, Paperclip, X, PackagePlus, AlertTriangle, CheckCircle2 } from 'lucide-react';
import { useMemo, useState, useEffect, useRef } from 'react';
import QuickCreateProductModal from './_QuickCreateProductModal';
import InvoiceAIUpload, { type InvoiceExtractionResult } from './InvoiceAIUpload';
import QuickCreateSupplierModal, { type QuickCreatedSupplier } from './_QuickCreateSupplierModal';

type FormValues = z.infer<typeof purchaseInvoiceSchema>;

/** Badge de estado de extracción AI para un campo. */
function FieldStatusBadge({ status }: { status: 'extracted' | 'review' | null }) {
  if (status === 'extracted') {
    return (
      <Badge variant="success" className="ml-2 gap-1 px-1.5 py-0 text-[10px]">
        <CheckCircle2 className="size-3" /> Extraído
      </Badge>
    );
  }
  if (status === 'review') {
    return (
      <Badge variant="yellow" className="ml-2 gap-1 px-1.5 py-0 text-[10px]">
        <AlertTriangle className="size-3" /> Revisar
      </Badge>
    );
  }
  return null;
}

type LineField = {
  product_id?: string;
  description: string;
  quantity: number;
  unit_cost: number;
  vat_rate: number;
  discount_type?: 'PERCENTAGE' | 'FIXED' | null;
  discount_value?: number | null;
  purchase_order_line_id?: string;
  order_id?: string;
  order_full_number?: string;
};

interface PerceptionTypeOpt {
  id: string;
  code: string;
  name: string;
  default_rate: number;
  calculation_base: 'NET' | 'TOTAL' | 'VAT';
}

export type InvoiceInitialData = {
  id: string;
  supplier_id: string;
  voucher_type: string;
  point_of_sale: string;
  number: string;
  issue_date: string;
  due_date: string;
  cae: string;
  currency: string;
  exchange_rate: number;
  order_exchange_rate: number | null;
  notes: string;
  original_invoice_id: string | null;
  purchase_order_ids: string[];
  global_discount_type: 'PERCENTAGE' | 'FIXED' | null;
  global_discount_value: number | null;
  lines: LineField[];
  perceptions: { tax_type_id: string; base_amount: number; rate: number; amount: number; notes: string }[];
  other_charges: { description: string; amount: number }[];
};

interface Props {
  suppliers: { id: string; code: string; business_name: string; tax_id?: string | null; tax_condition?: string | null }[];
  products: { id: string; code: string; name: string; cost_price: number; vat_rate: number }[];
  perceptionTypes: PerceptionTypeOpt[];
  initialData?: InvoiceInitialData;
}

export default function PurchaseInvoiceForm({ suppliers: initialSuppliers, products: initialProducts, perceptionTypes, initialData }: Props) {
  const router = useRouter();
  const isEditMode = !!initialData;
  const [availableOrders, setAvailableOrders] = useState<any[]>([]);
  const [attachment, setAttachment] = useState<File | null>(null);
  const [attachmentError, setAttachmentError] = useState<string | null>(null);
  const [localProducts, setLocalProducts] = useState(initialProducts);
  const [quickProductOpen, setQuickProductOpen] = useState(false);

  // Proveedores en estado local: la extracción AI puede dar de alta uno nuevo
  // y necesitamos que aparezca en el dropdown sin recargar.
  const [suppliers, setSuppliers] = useState(initialSuppliers);

  // --- Extracción AI: estado para badges y mini-modal de proveedor ----------
  const [extractedFields, setExtractedFields] = useState<Set<string>>(new Set());
  const [lowConfidenceFields, setLowConfidenceFields] = useState<Set<string>>(new Set());
  const [quickSupplierOpen, setQuickSupplierOpen] = useState(false);
  const [pendingSupplierData, setPendingSupplierData] = useState<{
    razonSocial: string | null;
    cuit: string | null;
  }>({ razonSocial: null, cuit: null });
  // El usuario eligió "Elegir manualmente": ocultar el aviso de crear proveedor.
  const [supplierAlertDismissed, setSupplierAlertDismissed] = useState(false);

  const form = useForm<FormValues>({
    resolver: zodResolver(purchaseInvoiceSchema),
    defaultValues: initialData
      ? {
          supplier_id: initialData.supplier_id,
          voucher_type: initialData.voucher_type as any,
          point_of_sale: initialData.point_of_sale,
          number: initialData.number,
          issue_date: initialData.issue_date,
          due_date: initialData.due_date,
          cae: initialData.cae,
          currency: (initialData.currency as 'ARS' | 'USD') ?? 'ARS',
          exchange_rate: initialData.exchange_rate ?? 1,
          order_exchange_rate: initialData.order_exchange_rate ?? null,
          notes: initialData.notes,
          original_invoice_id: initialData.original_invoice_id ?? null,
          purchase_order_id: '',
          purchase_order_ids: initialData.purchase_order_ids,
          global_discount_type: initialData.global_discount_type,
          global_discount_value: initialData.global_discount_value,
          lines: initialData.lines.length > 0 ? initialData.lines : [{ product_id: '', description: '', quantity: 1, unit_cost: 0, vat_rate: 21, discount_type: null, discount_value: null }],
          perceptions: initialData.perceptions,
          other_charges: initialData.other_charges || [],
        }
      : {
          supplier_id: '', voucher_type: 'FACTURA_A', point_of_sale: '00001', number: '',
          issue_date: new Date().toISOString().split('T')[0], due_date: '', cae: '',
          currency: 'ARS', exchange_rate: 1, order_exchange_rate: null, notes: '',
          original_invoice_id: null,
          purchase_order_id: '',
          purchase_order_ids: [],
          global_discount_type: null,
          global_discount_value: null,
          lines: [{ product_id: '', description: '', quantity: 1, unit_cost: 0, vat_rate: 21, discount_type: null, discount_value: null }],
          perceptions: [],
          other_charges: [],
        },
  });

  const { fields, append, remove, replace } = useFieldArray({ control: form.control, name: 'lines' });
  const supplierOptions = useMemo(() => suppliers.map((s) => supplierOption(s)), [suppliers]);
  const {
    fields: perceptionFields,
    append: appendPerception,
    remove: removePerception,
  } = useFieldArray({ control: form.control, name: 'perceptions' });
  const {
    fields: otherChargeFields,
    append: appendOtherCharge,
    remove: removeOtherCharge,
  } = useFieldArray({ control: form.control, name: 'other_charges' });
  const watchedLines = useWatch({ control: form.control, name: 'lines' });
  const watchedPerceptions = useWatch({ control: form.control, name: 'perceptions' });
  const watchedSupplier = useWatch({ control: form.control, name: 'supplier_id' });
  const watchedOrderIds = (useWatch({ control: form.control, name: 'purchase_order_ids' }) as string[]) || [];
  const globalDiscountType = useWatch({ control: form.control, name: 'global_discount_type' });
  const globalDiscountValue = useWatch({ control: form.control, name: 'global_discount_value' });
  const watchedOtherCharges = useWatch({ control: form.control, name: 'other_charges' });
  const watchedVoucherType = useWatch({ control: form.control, name: 'voucher_type' });
  const isCreditNote = ['NOTA_CREDITO_A', 'NOTA_CREDITO_B', 'NOTA_CREDITO_C'].includes(
    watchedVoucherType as string
  );
  // --- TKT-887: letra del comprobante según la condición fiscal del proveedor ---
  const supplierTaxCondition = suppliers.find((s) => s.id === watchedSupplier)?.tax_condition ?? null;
  // En edición, el tipo con el que ya estaba guardada la factura sigue siendo
  // válido aunque sea anterior a la regla.
  const isLegacyVoucherType = isEditMode && watchedVoucherType === initialData?.voucher_type;
  const voucherTypeError = isLegacyVoucherType
    ? null
    : getVoucherTypeSupplierError(watchedVoucherType as string, supplierTaxCondition);
  const voucherTypeOptions = useMemo(
    () =>
      Object.entries(VOUCHER_TYPE_LABELS).filter(
        ([type]) =>
          isVoucherTypeAllowedForSupplier(type, supplierTaxCondition) ||
          // El valor actual siempre se lista para que el select no quede vacío.
          type === watchedVoucherType
      ),
    [supplierTaxCondition, watchedVoucherType]
  );

  // Al elegir proveedor se acomoda la letra, salvo que el tipo ya venga cargado
  // a mano o por la lectura AI: ahí se avisa en vez de cambiarlo en silencio.
  const voucherTypeTouchedRef = useRef(false);
  useEffect(() => {
    if (isEditMode || !supplierTaxCondition) return;
    if (voucherTypeTouchedRef.current) return;
    const current = form.getValues('voucher_type') as string;
    const next = coerceVoucherTypeForSupplier(current, supplierTaxCondition);
    if (next !== current) form.setValue('voucher_type', next as FormValues['voucher_type']);
  }, [supplierTaxCondition]);

  // Los comprobantes C no discriminan IVA: las líneas quedan en 0 %.
  const isVatFree = isVatFreeVoucherType(watchedVoucherType as string);
  const wasVatFreeRef = useRef(isVatFree);
  useEffect(() => {
    const lines = (form.getValues('lines') as LineField[]) || [];
    if (isVatFree) {
      lines.forEach((l, index) => {
        if (Number(l.vat_rate) !== 0) form.setValue(`lines.${index}.vat_rate`, 0, { shouldDirty: true });
      });
    } else if (wasVatFreeRef.current) {
      // Al salir de un comprobante C se repone la alícuota del producto (o 21 %).
      lines.forEach((l, index) => {
        const product = localProducts.find((p) => p.id === l.product_id);
        form.setValue(`lines.${index}.vat_rate`, product?.vat_rate ?? 21, { shouldDirty: true });
      });
    }
    wasVatFreeRef.current = isVatFree;
    // `watchedLines` cubre las líneas que se agregan después (manuales, de OC o AI).
  }, [isVatFree, watchedLines]);

  const [creditNoteInvoices, setCreditNoteInvoices] = useState<
    { id: string; full_number: string; voucher_type: string; total: number }[]
  >([]);

  // Cargar facturas que una NC puede corregir (del proveedor elegido).
  useEffect(() => {
    if (isCreditNote && watchedSupplier) {
      getInvoicesForCreditNote(watchedSupplier)
        .then((invs) => setCreditNoteInvoices(invs as any))
        .catch(() => setCreditNoteInvoices([]));
    } else {
      setCreditNoteInvoices([]);
    }
  }, [isCreditNote, watchedSupplier]);

  // Índice line_id → order_id para poder filtrar al deseleccionar OCs
  const poLineToOrderRef = useRef<Map<string, string>>(new Map());
  // Costo de cada línea traída de una OC, en la moneda de la OC. Es la base para
  // reconvertir el precio cuando cambian la moneda o el TC de la factura.
  const poLineCostRef = useRef<Map<string, { cost: number; currency: string }>>(new Map());

  const watchedCurrency = useWatch({ control: form.control, name: 'currency' });
  const watchedRate = useWatch({ control: form.control, name: 'exchange_rate' });
  const watchedOrderRate = useWatch({ control: form.control, name: 'order_exchange_rate' });
  const linkedOrderCurrency: string | null = useMemo(() => {
    const linked = availableOrders.find((o) => watchedOrderIds.includes(o.id));
    if (linked) return linked.currency ?? 'ARS';
    // En edición la OC puede ya no figurar entre las facturables.
    return initialData?.order_exchange_rate ? 'USD' : null;
  }, [availableOrders, watchedOrderIds, initialData?.order_exchange_rate]);
  // Caso típico: OC en dólares, el proveedor factura en pesos al TC de la fecha
  // de la factura. Ese TC convierte las líneas y descuenta el saldo de la OC.
  const needsOrderRate = watchedCurrency === 'ARS' && !!linkedOrderCurrency && linkedOrderCurrency !== 'ARS';

  /** Costo de una línea de OC expresado en la moneda de la factura. */
  const toInvoiceCost = (cost: number, fromCurrency: string): number => {
    const invoiceCurrency = form.getValues('currency');
    if (fromCurrency === invoiceCurrency) return cost;
    const rate =
      invoiceCurrency === 'ARS'
        ? Number(form.getValues('order_exchange_rate'))
        : Number(form.getValues('exchange_rate'));
    if (!(rate > 1)) return cost;
    const converted = invoiceCurrency === 'ARS' ? cost * rate : cost / rate;
    return Math.round(converted * 1000) / 1000;
  };

  // Al cambiar la moneda o el TC se reconvierten los precios de las líneas que
  // vinieron de una OC (las manuales no se tocan).
  useEffect(() => {
    const lines = form.getValues('lines') as LineField[];
    lines.forEach((l, index) => {
      const original = l.purchase_order_line_id ? poLineCostRef.current.get(l.purchase_order_line_id) : undefined;
      if (!original) return;
      const next = toInvoiceCost(original.cost, original.currency);
      if (Math.abs(next - (Number(l.unit_cost) || 0)) > 0.0005) {
        form.setValue(`lines.${index}.unit_cost`, next, { shouldDirty: true });
      }
    });
  }, [watchedCurrency, watchedRate, watchedOrderRate]);
  const initialSupplierRef = useRef(initialData?.supplier_id || '');
  const didMountRef = useRef(false);

  // En modo edición, indexar las líneas iniciales vinculadas a OCs
  useEffect(() => {
    if (initialData) {
      for (const l of initialData.lines) {
        if (l.purchase_order_line_id && l.order_id) {
          poLineToOrderRef.current.set(l.purchase_order_line_id, l.order_id);
        }
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    // En modo edición, no resetear al montar si el supplier es el inicial
    if (isEditMode && !didMountRef.current) {
      didMountRef.current = true;
      if (watchedSupplier) {
        getOrdersForInvoicing(watchedSupplier)
          .then((orders) => setAvailableOrders(orders.map((o: any) => ({ ...o, total: Number(o.total) }))));
      }
      return;
    }
    didMountRef.current = true;

    if (watchedSupplier) {
      getOrdersForInvoicing(watchedSupplier)
        .then((orders) => setAvailableOrders(orders.map((o: any) => ({ ...o, total: Number(o.total) }))));
    } else {
      setAvailableOrders([]);
    }
    // Reset de OCs + remoción de líneas que venían de OC (preservar manuales)
    form.setValue('purchase_order_ids', []);
    poLineToOrderRef.current.clear();
    const currentLines = form.getValues('lines') as LineField[];
    const manualOnly = currentLines.filter((l) => !l.purchase_order_line_id);
    replace(manualOnly.length > 0 ? manualOnly : [
      { product_id: '', description: '', quantity: 1, unit_cost: 0, vat_rate: 21, discount_type: null, discount_value: null },
    ]);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [watchedSupplier]);

  const handleOrdersChange = async (newIds: string[]) => {
    const oldIds = (form.getValues('purchase_order_ids') as string[]) || [];
    const addedIds = newIds.filter((id) => !oldIds.includes(id));
    const removedIds = oldIds.filter((id) => !newIds.includes(id));

    // "Seleccionar todas" puede juntar OCs en pesos y en dólares.
    const currencies = new Set(
      availableOrders.filter((o) => newIds.includes(o.id)).map((o) => o.currency ?? 'ARS')
    );
    if (currencies.size > 1) {
      toast.error('No se pueden facturar juntas OCs en monedas distintas');
      return;
    }

    // 1) Remover líneas de OCs deseleccionadas (preservar manuales y de otras OCs)
    if (removedIds.length > 0) {
      const currentLines = form.getValues('lines') as LineField[];
      const keep = currentLines.filter((l) => {
        if (!l.purchase_order_line_id) return true; // manual
        const ord = l.order_id ?? poLineToOrderRef.current.get(l.purchase_order_line_id);
        return ord ? !removedIds.includes(ord) : true;
      });
      replace(keep.length > 0 ? keep : [
        { product_id: '', description: '', quantity: 1, unit_cost: 0, vat_rate: 21, discount_type: null, discount_value: null },
      ]);
      for (const [lineId, ord] of Array.from(poLineToOrderRef.current.entries())) {
        if (removedIds.includes(ord)) poLineToOrderRef.current.delete(lineId);
      }
    }

    // 2) Agregar líneas de OCs nuevas (append, no replace)
    if (addedIds.length > 0) {
      // La moneda de la factura es la del comprobante del proveedor, no la de la
      // OC. Si la OC está en dólares y la factura en pesos, se precarga el TC de
      // la factura con la última cotización (o el de referencia de la OC).
      const addedOrder = availableOrders.find((o) => o.id === addedIds[0]);
      const orderCurrency = addedOrder?.currency ?? 'ARS';
      if (
        orderCurrency !== 'ARS' &&
        form.getValues('currency') === 'ARS' &&
        !(Number(form.getValues('order_exchange_rate')) > 1)
      ) {
        const latest = await getLatestExchangeRate(orderCurrency);
        const rate = latest && latest.valor > 1 ? latest.valor : Number(addedOrder?.exchange_rate) || null;
        form.setValue('order_exchange_rate', rate, { shouldDirty: true });
        toast.info(`La OC está en ${orderCurrency}: los precios se convierten a pesos. Revisá el tipo de cambio de la factura.`);
      }
      const bulkLines = await getPurchaseOrderLinesForInvoicingBulk(addedIds);
      const currentLines = form.getValues('lines') as LineField[];
      const hasOnlyPlaceholder =
        currentLines.length === 1 &&
        !currentLines[0].purchase_order_line_id &&
        !currentLines[0].product_id &&
        !currentLines[0].description;
      if (hasOnlyPlaceholder) replace([]);

      for (const l of bulkLines) {
        poLineToOrderRef.current.set(l.id, l.order_id);
        poLineCostRef.current.set(l.id, { cost: l.unit_cost, currency: l.order_currency });
        append({
          product_id: l.product?.id || '',
          description: l.description,
          quantity: l.pending_qty,
          unit_cost: toInvoiceCost(l.unit_cost, l.order_currency),
          vat_rate: l.vat_rate,
          discount_type: null,
          discount_value: null,
          purchase_order_line_id: l.id,
          order_id: l.order_id,
          order_full_number: l.order_full_number,
        } as LineField);
      }
    }

    form.setValue('purchase_order_ids', newIds, { shouldDirty: true });
  };

  const totals = useMemo(() => {
    const gType = globalDiscountType;
    const gValue = Number(globalDiscountValue) || 0;

    let subtotalBruto = 0;
    let lineDiscounts = 0;
    let vatAmount = 0;

    for (const l of watchedLines || []) {
      const bruto = (l.quantity || 0) * (l.unit_cost || 0);
      const dType = l.discount_type;
      const dValue = Number(l.discount_value) || 0;
      const disc = dType === 'PERCENTAGE' ? bruto * dValue / 100 : dType === 'FIXED' ? dValue : 0;
      const neto = bruto - disc;
      subtotalBruto += bruto;
      lineDiscounts += disc;
      vatAmount += neto * ((l.vat_rate || 0) / 100);
    }

    const subtotalAfterLines = subtotalBruto - lineDiscounts;
    const globalDiscount = gType === 'PERCENTAGE'
      ? subtotalAfterLines * gValue / 100
      : gType === 'FIXED' ? gValue : 0;

    // Recalcular IVA con prorrateo del descuento global
    if (globalDiscount > 0 && subtotalAfterLines > 0) {
      vatAmount = 0;
      for (const l of watchedLines || []) {
        const bruto = (l.quantity || 0) * (l.unit_cost || 0);
        const dType = l.discount_type;
        const dValue = Number(l.discount_value) || 0;
        const disc = dType === 'PERCENTAGE' ? bruto * dValue / 100 : dType === 'FIXED' ? dValue : 0;
        const neto = bruto - disc;
        const proportion = neto / subtotalAfterLines;
        const netAfterGlobal = neto - globalDiscount * proportion;
        vatAmount += netAfterGlobal * ((l.vat_rate || 0) / 100);
      }
    }

    const subtotal = subtotalAfterLines - globalDiscount;
    const otherTaxes = (watchedPerceptions || []).reduce(
      (acc: number, p: any) => acc + (Number(p?.amount) || 0),
      0
    );

    const otherChargesTotal = (watchedOtherCharges || []).reduce(
      (acc: number, oc: any) => acc + (Number(oc?.amount) || 0),
      0
    );

    return {
      subtotalBruto,
      lineDiscounts,
      globalDiscount,
      subtotal,
      vatAmount,
      otherTaxes,
      otherChargesTotal,
      total: subtotal + vatAmount + otherTaxes + otherChargesTotal,
    };
  }, [watchedLines, watchedPerceptions, watchedOtherCharges, globalDiscountType, globalDiscountValue]);

  const handlePerceptionTypeChange = (index: number, taxTypeId: string) => {
    const t = perceptionTypes.find((p) => p.id === taxTypeId);
    if (!t) return;
    // Sugerir base según calculation_base del tipo y alícuota default.
    const base =
      t.calculation_base === 'NET'
        ? totals.subtotal
        : t.calculation_base === 'VAT'
          ? totals.vatAmount
          : totals.subtotal + totals.vatAmount;
    const amount = Math.round(base * (t.default_rate / 100) * 1000) / 1000;
    form.setValue(`perceptions.${index}.tax_type_id`, taxTypeId);
    form.setValue(`perceptions.${index}.base_amount`, Math.round(base * 1000) / 1000);
    form.setValue(`perceptions.${index}.rate`, t.default_rate);
    form.setValue(`perceptions.${index}.amount`, amount);
  };

  const recalcPerceptionAmount = (index: number) => {
    const p = form.getValues(`perceptions.${index}`);
    const base = Number(p?.base_amount) || 0;
    const rate = Number(p?.rate) || 0;
    const amount = Math.round(base * (rate / 100) * 1000) / 1000;
    form.setValue(`perceptions.${index}.amount`, amount);
  };

  const handleProductSelect = (index: number, productId: string) => {
    const product = localProducts.find((p) => p.id === productId);
    if (product) {
      form.setValue(`lines.${index}.description`, product.name);
      form.setValue(`lines.${index}.unit_cost`, product.cost_price);
      form.setValue(`lines.${index}.vat_rate`, product.vat_rate);
    }
  };

  const handleAttachmentChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setAttachmentError(null);
    const file = e.target.files?.[0] || null;
    if (!file) {
      setAttachment(null);
      return;
    }
    if (!(PURCHASE_INVOICE_ATTACHMENT_ALLOWED_MIME as readonly string[]).includes(file.type)) {
      setAttachmentError('Tipo no permitido. Solo JPG, PNG o PDF.');
      e.target.value = '';
      return;
    }
    if (file.size > PURCHASE_INVOICE_ATTACHMENT_MAX_BYTES) {
      setAttachmentError('El archivo supera los 10 MB.');
      e.target.value = '';
      return;
    }
    setAttachment(file);
  };

  // --- Extracción AI: aplicar lo extraído al formulario --------------------
  const handleExtracted = (result: InvoiceExtractionResult) => {
    const { values, supplierMatch, lowConfidenceFields: lowConf, file } = result;
    const filled = new Set<string>();

    // Pre-llenar cada clave resuelta con confianza.
    (Object.keys(values) as (keyof FormValues)[]).forEach((key) => {
      if (key === 'lines') return; // se trata aparte con replace()
      const value = values[key];
      if (value === undefined) return;
      if (key === 'voucher_type') voucherTypeTouchedRef.current = true;
      form.setValue(key, value as any, { shouldValidate: true, shouldDirty: true });
      filled.add(key as string);
    });

    // Líneas: reemplazar solo si la AI extrajo al menos una.
    if (values.lines && values.lines.length > 0) {
      replace(
        values.lines.map((l) => ({
          product_id: '',
          description: l.description,
          quantity: l.quantity,
          unit_cost: l.unit_cost,
          vat_rate: l.vat_rate,
          discount_type: null,
          discount_value: null,
        }))
      );
      filled.add('lines');
    }

    setExtractedFields(filled);
    setLowConfidenceFields(new Set(lowConf));

    // El archivo leído queda como adjunto (se sube al guardar).
    setAttachment(file);
    setAttachmentError(null);

    // Si no matcheó proveedor, ofrecer crearlo con datos pre-cargados.
    if (!supplierMatch.matched) {
      setPendingSupplierData({
        razonSocial: supplierMatch.razonSocial,
        cuit: supplierMatch.cuit,
      });
      setSupplierAlertDismissed(false);
    } else {
      setPendingSupplierData({ razonSocial: null, cuit: null });
    }

    toast.success('Datos cargados — revisá los campos antes de guardar');

    // Mover el foco al primer campo de baja confianza para que el usuario lo corrija.
    if (lowConf.length > 0) {
      const first = lowConf.find((f) => f !== 'supplier_id' && f !== 'lines');
      if (first) {
        setTimeout(() => {
          try {
            form.setFocus(first as any);
          } catch {
            /* el campo puede no ser focusable (ej. selects custom) */
          }
        }, 50);
      }
    }
  };

  const handleSupplierCreated = (supplier: QuickCreatedSupplier) => {
    setSuppliers((prev) => [
      ...prev,
      {
        id: supplier.id,
        code: supplier.code,
        business_name: supplier.business_name,
        tax_id: supplier.tax_id,
        tax_condition: supplier.tax_condition,
      },
    ]);
    form.setValue('supplier_id', supplier.id, { shouldValidate: true, shouldDirty: true });
    // Ya no es un campo de baja confianza, y quedó "extraído"/resuelto.
    setLowConfidenceFields((prev) => {
      const next = new Set(prev);
      next.delete('supplier_id');
      return next;
    });
    setExtractedFields((prev) => new Set(prev).add('supplier_id'));
    setPendingSupplierData({ razonSocial: null, cuit: null });
  };

  const onSubmit = async (values: FormValues) => {
    if (voucherTypeError) {
      toast.error(voucherTypeError);
      return;
    }
    if (needsOrderRate && !(Number(values.order_exchange_rate) > 1)) {
      toast.error('Ingresá el tipo de cambio de la factura para convertir la OC en dólares');
      return;
    }
    const sanitizedLines = (values.lines as LineField[]).map((l) => ({
      product_id: l.product_id,
      description: l.description,
      quantity: l.quantity,
      unit_cost: l.unit_cost,
      vat_rate: isVatFree ? 0 : l.vat_rate,
      discount_type: l.discount_type || undefined,
      discount_value: l.discount_value != null ? l.discount_value : undefined,
      purchase_order_line_id: l.purchase_order_line_id || undefined,
    }));
    const sanitizedPerceptions = (values.perceptions || []).map((p) => ({
      tax_type_id: p.tax_type_id,
      base_amount: Number(p.base_amount) || 0,
      rate: Number(p.rate) || 0,
      amount: Number(p.amount) || 0,
      notes: p.notes,
    }));
    const sanitizedOtherCharges = (values.other_charges || []).map((oc) => ({
      description: oc.description,
      amount: Number(oc.amount) || 0,
    }));
    const payload = {
      voucher_type: values.voucher_type,
      point_of_sale: values.point_of_sale,
      number: values.number,
      issue_date: values.issue_date,
      due_date: values.due_date,
      cae: values.cae,
      currency: values.currency,
      exchange_rate: values.currency === 'ARS' ? 1 : Number(values.exchange_rate) || 1,
      order_exchange_rate: needsOrderRate ? Number(values.order_exchange_rate) : null,
      notes: values.notes,
      original_invoice_id: isCreditNote ? (values.original_invoice_id || null) : null,
      purchase_order_ids: values.purchase_order_ids || [],
      global_discount_type: values.global_discount_type || undefined,
      global_discount_value: values.global_discount_value != null ? values.global_discount_value : undefined,
      lines: sanitizedLines,
      perceptions: sanitizedPerceptions,
      other_charges: sanitizedOtherCharges,
    };

    toast.promise(async () => {
      if (isEditMode) {
        const result = await updatePurchaseInvoice(initialData!.id, payload as any);
        if (result.error) throw new Error(result.error);
        router.push(`/dashboard/purchasing/invoices/${initialData!.id}`);
        router.refresh();
      } else {
        const result = await createPurchaseInvoice({
          supplier_id: values.supplier_id,
          ...payload,
        } as any);
        if (result.error) throw new Error(result.error);

        if (attachment && result.data?.id) {
          const invoiceId = result.data.id;
          const prep = await preparePurchaseInvoiceAttachmentUpload({
            invoiceId,
            fileName: attachment.name,
            mime: attachment.type,
            size: attachment.size,
          });
          if (prep.ok) {
            try {
              await storage.upload(prep.bucket, prep.path, attachment, {
                cacheControl: '3600',
                upsert: false,
                contentType: attachment.type,
              });
              const conf = await confirmPurchaseInvoiceAttachmentUpload({ invoiceId, path: prep.path });
              if (conf.error) {
                try { await storage.remove(prep.bucket, [prep.path]); } catch {}
                toast.warning('Factura creada, pero falló la carga del adjunto. Reintentá desde el detalle.');
              }
            } catch {
              toast.warning('Factura creada, pero falló la carga del adjunto. Reintentá desde el detalle.');
            }
          } else {
            toast.warning(`Factura creada, pero el adjunto fue rechazado: ${prep.error}`);
          }
        }

        router.push('/dashboard/purchasing?tab=invoices');
        router.refresh();
      }
    }, {
      loading: isEditMode ? 'Guardando cambios...' : 'Creando factura...',
      success: isEditMode ? 'Factura actualizada' : 'Factura creada',
      error: (e) => e?.message || 'Error',
    });
  };

  // Estado de un campo para el badge: revisar > extraído > nada.
  const fieldStatus = (name: string): 'extracted' | 'review' | null => {
    if (lowConfidenceFields.has(name)) return 'review';
    if (extractedFields.has(name)) return 'extracted';
    return null;
  };

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
        {!isEditMode && (
          <InvoiceAIUpload
            suppliers={suppliers.map((s) => ({
              id: s.id,
              business_name: s.business_name,
              tax_id: s.tax_id ?? null,
            }))}
            onExtracted={handleExtracted}
            disabled={form.formState.isSubmitting}
          />
        )}
        <Card>
          <CardHeader><CardTitle>Datos del comprobante</CardTitle></CardHeader>
          <CardContent className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
            <FormField control={form.control} name="supplier_id" render={({ field }) => (
              <FormItem className="lg:col-span-2">
                <FormLabel className="flex items-center">Proveedor *<FieldStatusBadge status={fieldStatus('supplier_id')} /></FormLabel>
                {isEditMode ? (
                  <Input
                    value={suppliers.find((s) => s.id === field.value)?.business_name || ''}
                    disabled
                    className="bg-muted"
                  />
                ) : (
                  <SearchableSelect
                    options={supplierOptions}
                    value={field.value}
                    onValueChange={field.onChange}
                    placeholder="Seleccionar proveedor"
                    searchPlaceholder="Buscar por razón social o CUIT…"
                  />
                )}
                <SupplierCuitHint taxId={suppliers.find((s) => s.id === field.value)?.tax_id} />
                {!isEditMode &&
                  !supplierAlertDismissed &&
                  (pendingSupplierData.cuit || pendingSupplierData.razonSocial) &&
                  !field.value && (
                    <Alert className="mt-2 border-yellow-500/50 text-yellow-700 dark:text-yellow-500 [&>svg]:text-yellow-600">
                      <AlertTriangle className="size-4" />
                      <AlertTitle>Proveedor no encontrado</AlertTitle>
                      <AlertDescription className="text-yellow-700/90 dark:text-yellow-500/90">
                        <p>
                          No encontramos un proveedor con CUIT{' '}
                          <span className="font-mono font-medium">
                            {formatCuit(pendingSupplierData.cuit) || '(sin CUIT)'}
                          </span>
                          .
                        </p>
                        <div className="mt-2 flex flex-wrap gap-2">
                          <Button
                            type="button"
                            size="sm"
                            className="gap-1"
                            onClick={() => setQuickSupplierOpen(true)}
                          >
                            <Plus className="size-4" />
                            Crear proveedor
                            {pendingSupplierData.razonSocial
                              ? ` "${pendingSupplierData.razonSocial}"`
                              : ''}
                          </Button>
                          <Button
                            type="button"
                            size="sm"
                            variant="outline"
                            onClick={() => setSupplierAlertDismissed(true)}
                          >
                            Elegir manualmente
                          </Button>
                        </div>
                      </AlertDescription>
                    </Alert>
                  )}
                <FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="voucher_type" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">Tipo *<FieldStatusBadge status={fieldStatus('voucher_type')} /></FormLabel>
                <Select onValueChange={(v) => { voucherTypeTouchedRef.current = true; field.onChange(v); }} value={field.value}>
                  <FormControl><SelectTrigger><SelectValue /></SelectTrigger></FormControl>
                  <SelectContent>{voucherTypeOptions.map(([v, l]) => <SelectItem key={v} value={v}>{l}</SelectItem>)}</SelectContent>
                </Select>
                {voucherTypeError && <p className="text-xs font-medium text-destructive">{voucherTypeError}</p>}
                <FormMessage /></FormItem>
            )} />
            {isCreditNote && (
              <FormField control={form.control} name="original_invoice_id" render={({ field }) => (
                <FormItem className="md:col-span-2">
                  <FormLabel>Factura que corrige</FormLabel>
                  <Select onValueChange={field.onChange} value={(field.value as string) ?? ''}>
                    <FormControl><SelectTrigger>
                      <SelectValue placeholder={watchedSupplier ? 'Seleccioná la factura' : 'Elegí primero el proveedor'} />
                    </SelectTrigger></FormControl>
                    <SelectContent>
                      {creditNoteInvoices.length === 0 && (
                        <div className="px-2 py-1.5 text-sm text-muted-foreground">No hay facturas del proveedor</div>
                      )}
                      {creditNoteInvoices.map((inv) => (
                        <SelectItem key={inv.id} value={inv.id}>
                          {(VOUCHER_TYPE_LABELS[inv.voucher_type] ?? inv.voucher_type)} {inv.full_number} — ${inv.total.toFixed(2)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                  {!field.value && (
                    <p className="text-xs text-amber-600">
                      Esta nota de crédito no queda asociada a ninguna factura. Su importe
                      queda disponible como crédito para imputar más adelante.
                    </p>
                  )}
                  <FormMessage />
                </FormItem>
              )} />
            )}
            <FormField control={form.control} name="point_of_sale" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">Pto. venta *<FieldStatusBadge status={fieldStatus('point_of_sale')} /></FormLabel><FormControl><Input placeholder="00001" maxLength={5} {...field} onBlur={(e) => { field.onBlur(); field.onChange(e.target.value.padStart(5, '0')); }} /></FormControl><FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="number" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">Número *<FieldStatusBadge status={fieldStatus('number')} /></FormLabel><FormControl><Input placeholder="00000001" {...field} /></FormControl><FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="issue_date" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">Fecha emisión *<FieldStatusBadge status={fieldStatus('issue_date')} /></FormLabel><FormControl><Input type="date" {...field} /></FormControl><FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="due_date" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">Vencimiento<FieldStatusBadge status={fieldStatus('due_date')} /></FormLabel><FormControl><Input type="date" {...field} /></FormControl><FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="cae" render={({ field }) => (
              <FormItem><FormLabel className="flex items-center">CAE<FieldStatusBadge status={fieldStatus('cae')} /></FormLabel><FormControl><Input placeholder="CAE" {...field} /></FormControl><FormMessage /></FormItem>
            )} />
            <FormField control={form.control} name="currency" render={({ field }) => (
              <FormItem>
                <FormLabel>Moneda</FormLabel>
                <Select
                  value={field.value}
                  onValueChange={(v) => {
                    field.onChange(v);
                    if (v === 'ARS') form.setValue('exchange_rate', 1);
                  }}
                >
                  <FormControl>
                    <SelectTrigger><SelectValue /></SelectTrigger>
                  </FormControl>
                  <SelectContent>
                    <SelectItem value="ARS">Peso (ARS)</SelectItem>
                    <SelectItem value="USD">Dólar (USD)</SelectItem>
                  </SelectContent>
                </Select>
                <FormMessage />
              </FormItem>
            )} />
            {form.watch('currency') === 'USD' && (
              <FormField control={form.control} name="exchange_rate" render={({ field }) => (
                <FormItem>
                  <FormLabel>Tipo de cambio (ARS por USD)</FormLabel>
                  <FormControl>
                    <Input
                      type="number"
                      step="0.0001"
                      min="0"
                      placeholder="1200.0000"
                      {...field}
                      value={field.value ?? ''}
                      onChange={(e) => field.onChange(e.target.value)}
                    />
                  </FormControl>
                  <FormMessage />
                </FormItem>
              )} />
            )}
            {needsOrderRate && (
              <FormField control={form.control} name="order_exchange_rate" render={({ field }) => (
                <FormItem>
                  <FormLabel>Tipo de cambio de la factura (1 {linkedOrderCurrency} = ? ARS) *</FormLabel>
                  <FormControl>
                    <Input
                      type="number"
                      step="0.0001"
                      min="0"
                      placeholder="1200.0000"
                      {...field}
                      value={field.value ?? ''}
                      onChange={(e) => field.onChange(e.target.value === '' ? null : e.target.value)}
                    />
                  </FormControl>
                  <p className="text-xs text-muted-foreground">
                    La OC está en {linkedOrderCurrency}: sus precios se pasan a pesos con este tipo de cambio, y la factura descuenta el saldo de la OC al mismo valor.
                  </p>
                  <FormMessage />
                </FormItem>
              )} />
            )}
          </CardContent>
        </Card>

        {availableOrders.length > 0 && (
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <LinkIcon className="size-4" /> Vincular a Órdenes de Compra
              </CardTitle>
            </CardHeader>
            <CardContent>
              <MultiSelectCombobox
                options={availableOrders
                  // Una factura tiene una sola moneda: con una OC elegida solo
                  // se ofrecen las de su misma moneda.
                  .filter((o) => {
                    const first = availableOrders.find((x) => watchedOrderIds.includes(x.id));
                    return !first || watchedOrderIds.includes(o.id) || (o.currency ?? 'ARS') === (first.currency ?? 'ARS');
                  })
                  .map((o) => ({
                    label: `${o.full_number} — ${formatCurrencyIn(o.total, o.currency)}`,
                    value: o.id,
                  }))}
                placeholder="Seleccionar OCs (opcional — carga líneas pendientes de facturar)"
                emptyMessage="No hay OCs facturables para este proveedor"
                selectedValues={watchedOrderIds}
                onChange={handleOrdersChange}
                showSelectAll
              />
              {watchedOrderIds.length > 0 && (
                <p className="text-xs text-muted-foreground mt-2">
                  {watchedOrderIds.length} OC{watchedOrderIds.length > 1 ? 's' : ''} seleccionada
                  {watchedOrderIds.length > 1 ? 's' : ''}. Puede editar cantidades por línea.
                </p>
              )}
            </CardContent>
          </Card>
        )}

        <Card>
          <CardHeader className="flex flex-row items-center justify-between">
            <CardTitle className="flex items-center">Líneas<FieldStatusBadge status={fieldStatus('lines')} /></CardTitle>
            <div className="flex gap-2">
              <Button type="button" variant="outline" size="sm" onClick={() => append({ product_id: '', description: '', quantity: 1, unit_cost: 0, vat_rate: 21, discount_type: null, discount_value: null })}>
                <Plus className="size-4 mr-1" /> Agregar línea
              </Button>
              <Button type="button" variant="outline" size="sm" onClick={() => setQuickProductOpen(true)}>
                <PackagePlus className="size-4 mr-1" /> Nuevo producto
              </Button>
            </div>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader><TableRow>
                <TableHead className="w-[180px]">Producto</TableHead>
                <TableHead className="w-[110px]">OC</TableHead>
                <TableHead>Descripción</TableHead>
                <TableHead className="w-[90px]">Cant.</TableHead><TableHead className="w-[110px]">Costo</TableHead>
                <TableHead className="w-[70px]">IVA%</TableHead>
                <TableHead className="w-[70px]">Dto.</TableHead>
                <TableHead className="w-[90px]">Valor dto.</TableHead>
                <TableHead className="w-[110px] text-right">Neto</TableHead>
                <TableHead className="w-[40px]"></TableHead>
              </TableRow></TableHeader>
              <TableBody>
                {fields.map((field, index) => {
                  const bruto = (watchedLines?.[index]?.quantity || 0) * (watchedLines?.[index]?.unit_cost || 0);
                  const dType = form.watch(`lines.${index}.discount_type`);
                  const dValue = Number(form.watch(`lines.${index}.discount_value`)) || 0;
                  const descuento = dType === 'PERCENTAGE' ? bruto * dValue / 100 : dType === 'FIXED' ? dValue : 0;
                  const lineNeto = bruto - descuento;
                  const orderLabel = (field as unknown as LineField).order_full_number;
                  return (
                    <TableRow key={field.id}>
                      <TableCell>
                        <SearchableSelect
                          options={localProducts.map((p) => ({ value: p.id, label: `${p.name} (${p.code})` }))}
                          value={form.watch(`lines.${index}.product_id`) || ''}
                          onValueChange={(v) => { form.setValue(`lines.${index}.product_id`, v); handleProductSelect(index, v); }}
                          placeholder="Seleccionar"
                          searchPlaceholder="Buscar producto..."
                          className="h-8 text-xs"
                        />
                      </TableCell>
                      <TableCell>
                        {orderLabel ? (
                          <Badge variant="outline" className="font-mono text-xs">{orderLabel}</Badge>
                        ) : (
                          <span className="text-xs text-muted-foreground">-</span>
                        )}
                      </TableCell>
                      <TableCell><Input className="h-8 text-sm" {...form.register(`lines.${index}.description`)} /></TableCell>
                      <TableCell><Input className="h-8 text-sm" type="number" step="0.001" min="0.001" {...form.register(`lines.${index}.quantity`, { valueAsNumber: true })} /></TableCell>
                      <TableCell><Input className="h-8 text-sm" type="number" step="0.001" {...form.register(`lines.${index}.unit_cost`, { valueAsNumber: true })} /></TableCell>
                      <TableCell>
                        {/* readOnly y no disabled: react-hook-form descarta el valor de los inputs deshabilitados */}
                        <Input
                          className={`h-8 text-sm ${isVatFree ? 'bg-muted text-muted-foreground' : ''}`}
                          type="number"
                          step="0.5"
                          readOnly={isVatFree}
                          tabIndex={isVatFree ? -1 : undefined}
                          title={isVatFree ? 'Los comprobantes C no discriminan IVA' : undefined}
                          {...form.register(`lines.${index}.vat_rate`, { valueAsNumber: true })}
                        />
                      </TableCell>
                      <TableCell>
                        <Select
                          value={dType || '_none'}
                          onValueChange={(v) => {
                            const val = v === '_none' ? null : v as 'PERCENTAGE' | 'FIXED';
                            form.setValue(`lines.${index}.discount_type`, val);
                            if (!val) form.setValue(`lines.${index}.discount_value`, null);
                          }}
                        >
                          <SelectTrigger className="h-8 text-xs w-[70px]"><SelectValue /></SelectTrigger>
                          <SelectContent>
                            <SelectItem value="_none">-</SelectItem>
                            <SelectItem value="PERCENTAGE">%</SelectItem>
                            <SelectItem value="FIXED">$</SelectItem>
                          </SelectContent>
                        </Select>
                      </TableCell>
                      <TableCell>
                        <Input
                          className={`h-8 text-sm w-[90px] ${!dType ? 'hidden' : ''}`}
                          type="number"
                          step="0.001"
                          {...form.register(`lines.${index}.discount_value`, { valueAsNumber: true })}
                        />
                      </TableCell>
                      <TableCell className="text-right font-mono text-sm">${lineNeto.toFixed(2)}</TableCell>
                      <TableCell>{fields.length > 1 && <Button type="button" variant="ghost" size="icon" className="size-7" onClick={() => remove(index)}><Trash2 className="size-3.5 text-destructive" /></Button>}</TableCell>
                    </TableRow>
                  );
                })}
              </TableBody>
            </Table>
            <div className="flex items-center gap-3 mt-3">
              <span className="text-sm font-medium">Descuento global</span>
              <Select
                value={globalDiscountType || '_none'}
                onValueChange={(v) => {
                  const val = v === '_none' ? null : v as 'PERCENTAGE' | 'FIXED';
                  form.setValue('global_discount_type', val);
                  if (!val) form.setValue('global_discount_value', null);
                }}
              >
                <SelectTrigger className="h-8 text-xs w-[70px]"><SelectValue /></SelectTrigger>
                <SelectContent>
                  <SelectItem value="_none">-</SelectItem>
                  <SelectItem value="PERCENTAGE">%</SelectItem>
                  <SelectItem value="FIXED">$</SelectItem>
                </SelectContent>
              </Select>
              <Input
                className={`h-8 text-sm w-[120px] ${!globalDiscountType ? 'hidden' : ''}`}
                type="number"
                step="0.01"
                {...form.register('global_discount_value', { valueAsNumber: true })}
              />
              {totals.globalDiscount > 0 && (
                <span className="text-sm font-mono text-destructive">-${totals.globalDiscount.toFixed(2)}</span>
              )}
            </div>

            <div className="flex justify-end mt-4 text-sm"><div className="text-right space-y-1">
              <p>Subtotal bruto: <span className="font-mono font-medium">${totals.subtotalBruto.toFixed(2)}</span></p>
              {(totals.lineDiscounts > 0 || totals.globalDiscount > 0) && (
                <p>Descuentos: <span className="font-mono font-medium text-destructive">-${(totals.lineDiscounts + totals.globalDiscount).toFixed(2)}</span></p>
              )}
              <p>Subtotal neto: <span className="font-mono font-medium">${totals.subtotal.toFixed(2)}</span></p>
              <p>IVA: <span className="font-mono font-medium">${totals.vatAmount.toFixed(2)}</span></p>
              {totals.otherTaxes > 0 && (
                <p>Percepciones: <span className="font-mono font-medium">${totals.otherTaxes.toFixed(2)}</span></p>
              )}
              {totals.otherChargesTotal > 0 && (
                <p>Otros gastos: <span className="font-mono font-medium">${totals.otherChargesTotal.toFixed(2)}</span></p>
              )}
              <p className="text-lg font-bold">Total: <span className="font-mono">${totals.total.toFixed(2)}</span></p>
            </div></div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle>Percepciones</CardTitle>
              <Button
                type="button"
                size="sm"
                variant="outline"
                onClick={() =>
                  appendPerception({ tax_type_id: '', base_amount: 0, rate: 0, amount: 0, notes: '' })
                }
                disabled={perceptionTypes.length === 0}
              >
                <Plus className="size-4 mr-1" /> Agregar percepción
              </Button>
            </div>
          </CardHeader>
          <CardContent>
            {perceptionTypes.length === 0 ? (
              <p className="text-sm text-muted-foreground">
                No hay tipos de percepción configurados. Andá a Configuración → Impuestos
                para crear los que necesites.
              </p>
            ) : perceptionFields.length === 0 ? (
              <p className="text-sm text-muted-foreground">
                Si la factura del proveedor incluye percepciones (ej. IIBB Neuquén),
                agregalas para que el total cuadre.
              </p>
            ) : (
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead className="w-[280px]">Tipo</TableHead>
                    <TableHead className="w-[140px]">Base</TableHead>
                    <TableHead className="w-[100px]">Alícuota %</TableHead>
                    <TableHead className="w-[140px] text-right">Monto</TableHead>
                    <TableHead>Notas</TableHead>
                    <TableHead className="w-[40px]"></TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {perceptionFields.map((field, index) => (
                    <TableRow key={field.id}>
                      <TableCell>
                        <Select
                          value={form.watch(`perceptions.${index}.tax_type_id`) || ''}
                          onValueChange={(v) => handlePerceptionTypeChange(index, v)}
                        >
                          <SelectTrigger className="h-8 text-xs">
                            <SelectValue placeholder="Seleccionar" />
                          </SelectTrigger>
                          <SelectContent>
                            {perceptionTypes.map((t) => (
                              <SelectItem key={t.id} value={t.id}>
                                {t.name}
                              </SelectItem>
                            ))}
                          </SelectContent>
                        </Select>
                      </TableCell>
                      <TableCell>
                        <Input
                          className="h-8 text-sm"
                          type="number"
                          step="0.001"
                          {...form.register(`perceptions.${index}.base_amount`, { valueAsNumber: true })}
                          onBlur={() => recalcPerceptionAmount(index)}
                        />
                      </TableCell>
                      <TableCell>
                        <Input
                          className="h-8 text-sm"
                          type="number"
                          step="0.0001"
                          {...form.register(`perceptions.${index}.rate`, { valueAsNumber: true })}
                          onBlur={() => recalcPerceptionAmount(index)}
                        />
                      </TableCell>
                      <TableCell>
                        <Input
                          className="h-8 text-sm text-right font-mono"
                          type="number"
                          step="0.001"
                          {...form.register(`perceptions.${index}.amount`, { valueAsNumber: true })}
                        />
                      </TableCell>
                      <TableCell>
                        <Input
                          className="h-8 text-sm"
                          {...form.register(`perceptions.${index}.notes`)}
                        />
                      </TableCell>
                      <TableCell>
                        <Button
                          type="button"
                          variant="ghost"
                          size="icon"
                          className="size-7"
                          onClick={() => removePerception(index)}
                        >
                          <Trash2 className="size-3.5 text-destructive" />
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle>Otros gastos</CardTitle>
              <Button
                type="button"
                size="sm"
                variant="outline"
                onClick={() => appendOtherCharge({ description: '', amount: 0 })}
              >
                <Plus className="size-4 mr-1" /> Agregar otro gasto
              </Button>
            </div>
          </CardHeader>
          <CardContent>
            {otherChargeFields.length === 0 ? (
              <p className="text-sm text-muted-foreground">
                Si la factura incluye gastos adicionales (flete, seguro, etc.) que no forman parte del subtotal ni afectan IVA, agregalos acá.
              </p>
            ) : (
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Descripción</TableHead>
                    <TableHead className="w-[160px] text-right">Monto</TableHead>
                    <TableHead className="w-[40px]"></TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {otherChargeFields.map((field, index) => (
                    <TableRow key={field.id}>
                      <TableCell>
                        <Input
                          className="h-8 text-sm"
                          placeholder="Ej: Flete, Seguro..."
                          {...form.register(`other_charges.${index}.description`)}
                        />
                      </TableCell>
                      <TableCell>
                        <Input
                          className="h-8 text-sm text-right font-mono"
                          type="number"
                          step="0.001"
                          {...form.register(`other_charges.${index}.amount`, { valueAsNumber: true })}
                        />
                      </TableCell>
                      <TableCell>
                        <Button
                          type="button"
                          variant="ghost"
                          size="icon"
                          className="size-7"
                          onClick={() => removeOtherCharge(index)}
                        >
                          <Trash2 className="size-3.5 text-destructive" />
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>

        {!isEditMode && (
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Paperclip className="size-4" /> Adjunto (opcional)
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-3">
              <p className="text-xs text-muted-foreground">
                Formatos permitidos: JPG, PNG, PDF. Tamaño máximo: 10 MB.
              </p>
              <Input
                type="file"
                accept={PURCHASE_INVOICE_ATTACHMENT_ALLOWED_MIME.join(',')}
                onChange={handleAttachmentChange}
              />
              {attachment && (
                <div className="flex items-center justify-between text-sm bg-muted px-3 py-2 rounded-md">
                  <span className="truncate">
                    {attachment.name} ({(attachment.size / 1024).toFixed(0)} KB)
                  </span>
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon"
                    className="size-7"
                    onClick={() => setAttachment(null)}
                  >
                    <X className="size-3.5" />
                  </Button>
                </div>
              )}
              {attachmentError && (
                <p className="text-xs text-destructive">{attachmentError}</p>
              )}
            </CardContent>
          </Card>
        )}

        <div className="flex justify-end gap-4">
          <Button type="button" variant="outline" onClick={() => router.back()}>Cancelar</Button>
          <Button type="submit" disabled={form.formState.isSubmitting}>
            {form.formState.isSubmitting
              ? (isEditMode ? 'Guardando...' : 'Creando...')
              : (isEditMode ? 'Guardar cambios' : 'Crear factura')}
          </Button>
        </div>
      </form>

      <QuickCreateSupplierModal
        open={quickSupplierOpen}
        onOpenChange={setQuickSupplierOpen}
        initialBusinessName={pendingSupplierData.razonSocial}
        initialCuit={pendingSupplierData.cuit}
        onSupplierCreated={handleSupplierCreated}
      />

      <QuickCreateProductModal
        open={quickProductOpen}
        onOpenChange={setQuickProductOpen}
        onProductCreated={(product) => {
          setLocalProducts((prev) => [...prev, product]);
          // Buscar última línea vacía (sin producto) para asignar el nuevo producto
          const lines = form.getValues('lines');
          const emptyIdx = lines.findLastIndex((l) => !l.product_id);
          if (emptyIdx >= 0) {
            form.setValue(`lines.${emptyIdx}.product_id`, product.id);
            form.setValue(`lines.${emptyIdx}.description`, product.name);
            form.setValue(`lines.${emptyIdx}.unit_cost`, product.cost_price);
            form.setValue(`lines.${emptyIdx}.vat_rate`, product.vat_rate);
          } else {
            append({
              product_id: product.id,
              description: product.name,
              quantity: 1,
              unit_cost: product.cost_price,
              vat_rate: product.vat_rate,
              discount_type: null,
              discount_value: null,
            } as any);
          }
        }}
      />
    </Form>
  );
}
