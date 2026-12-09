import { prisma } from '@/shared/lib/prisma';

/**
 * Confirmación de facturas de compra en borrador (DRAFT → CONFIRMED).
 *
 * Vive en `shared` porque la usan compras (botón "Confirmar" de la factura) y
 * tesorería: una factura en borrador imputada a una Orden de Pago se confirma
 * sola, y si no se confirmara el recálculo de pago la ignoraría y nunca
 * llegaría a "Pagada" (TKT-905).
 *
 * Solo escribe el estado y el contador `invoiced_qty` de las líneas de OC. El
 * recálculo del estado de facturación de esas OCs (`recalcInvoicingStatusMany`)
 * lo hace quien llama, FUERA de la transacción: esa función usa el cliente
 * global y no ve lo que la transacción todavía no confirmó.
 */

/** Cliente Prisma o el `tx` de una transacción. */
type PrismaClientLike = typeof prisma | any;

export interface ConfirmedPurchaseInvoice {
  id: string;
  voucher_type: string;
  original_invoice_id: string | null;
}

export interface ConfirmDraftPurchaseInvoicesResult {
  /** Facturas que pasaron de DRAFT a CONFIRMED en esta llamada. */
  confirmed: ConfirmedPurchaseInvoice[];
  /** OCs vinculadas (por cabecera o por línea) cuyo estado de facturación hay que recalcular. */
  affectedOrderIds: Set<string>;
}

export async function confirmDraftPurchaseInvoices(
  invoiceIds: Iterable<string>,
  client: PrismaClientLike = prisma
): Promise<ConfirmDraftPurchaseInvoicesResult> {
  const result: ConfirmDraftPurchaseInvoicesResult = { confirmed: [], affectedOrderIds: new Set() };
  const unique = Array.from(new Set(invoiceIds));
  if (unique.length === 0) return result;

  const invoices = await client.purchase_invoices.findMany({
    where: { id: { in: unique }, status: 'DRAFT' },
    select: {
      id: true,
      voucher_type: true,
      original_invoice_id: true,
      purchase_order_id: true,
      lines: {
        select: {
          quantity: true,
          purchase_order_line: {
            select: { id: true, order_id: true, quantity: true, invoiced_qty: true },
          },
        },
      },
    },
  });

  // Lo ya sumado en esta llamada por línea de OC: dos facturas pueden apuntar a
  // la misma línea y el `invoiced_qty` leído al principio no lo refleja.
  const incrementedByLine = new Map<string, number>();

  for (const invoice of invoices) {
    // `where` con status DRAFT: si otra request la confirmó entremedio, falla
    // en vez de sumar dos veces las cantidades.
    await client.purchase_invoices.update({
      where: { id: invoice.id, status: 'DRAFT' },
      data: { status: 'CONFIRMED' },
    });

    if (invoice.purchase_order_id) result.affectedOrderIds.add(invoice.purchase_order_id);

    for (const invLine of invoice.lines) {
      const pol = invLine.purchase_order_line;
      if (!pol) continue;
      result.affectedOrderIds.add(pol.order_id);

      // Clamp defensivo: nunca facturar más de lo pedido en la línea.
      const ordered = Number(pol.quantity);
      const alreadyInvoiced = Number(pol.invoiced_qty) + (incrementedByLine.get(pol.id) ?? 0);
      const pending = Math.max(0, ordered - alreadyInvoiced);
      const wanted = Number(invLine.quantity);
      const increment = Math.max(0, Math.min(wanted, pending));

      if (increment < wanted) {
        console.warn(
          `[confirmDraftPurchaseInvoices] Clamp applied on PO line ${pol.id}: wanted=${wanted}, pending=${pending}, increment=${increment}`
        );
      }
      if (increment > 0) {
        incrementedByLine.set(pol.id, (incrementedByLine.get(pol.id) ?? 0) + increment);
        await client.purchase_order_lines.update({
          where: { id: pol.id },
          data: { invoiced_qty: { increment } },
        });
      }
    }

    result.confirmed.push({
      id: invoice.id,
      voucher_type: invoice.voucher_type,
      original_invoice_id: invoice.original_invoice_id,
    });
  }

  return result;
}
