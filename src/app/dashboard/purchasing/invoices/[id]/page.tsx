import { prisma } from '@/shared/lib/prisma';
import Link from 'next/link';
import { notFound } from 'next/navigation';
import { Badge } from '@/shared/components/ui/badge';
import { Button } from '@/shared/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/shared/components/ui/card';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/shared/components/ui/table';
import { Separator } from '@/shared/components/ui/separator';
import { INVOICE_STATUS_LABELS, VOUCHER_TYPE_LABELS } from '@/modules/purchasing/shared/types';
import { PAYMENT_ORDER_STATUS_LABELS } from '@/modules/treasury/shared/validators';
import BackButton from '@/shared/components/common/BackButton';
import InvoiceAttachmentSection from '@/modules/purchasing/features/invoices/list/components/InvoiceAttachmentSection';
import { PriceReviewButton } from '@/modules/purchasing/shared/price-review/components/PriceReviewButton';
import { isActiveUserOwner } from '@/shared/lib/permissions';
import { ExternalLink, Pencil } from 'lucide-react';
import { formatDateUTC } from '@/shared/lib/utils/formatters';

export default async function InvoiceDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;

  const invoice = await prisma.purchase_invoices.findUnique({
    where: { id },
    include: {
      supplier: { select: { business_name: true, tax_id: true } },
      lines: {
        include: {
          product: { select: { code: true, name: true } },
          purchase_order_line: { select: { order: { select: { id: true, full_number: true } } } },
        },
      },
      purchase_order: { select: { id: true, full_number: true } },
      payment_order_items: {
        include: {
          payment_order: {
            select: { id: true, full_number: true, date: true, status: true },
          },
        },
      },
      perceptions: {
        include: {
          tax_type: { select: { code: true, name: true, jurisdiction: true } },
        },
        orderBy: { created_at: 'asc' },
      },
      other_charges_items: {
        orderBy: { created_at: 'asc' },
      },
      // Notas de crédito imputadas a esta factura (TKT-586). Antes la relación
      // era implícita por `original_invoice_id` y no se veía por ningún lado.
      credit_note_applications_received: {
        where: { reversed_at: null },
        include: {
          credit_note: { select: { id: true, full_number: true, issue_date: true, total: true } },
        },
        orderBy: { applied_at: 'asc' },
      },
    },
  });

  if (!invoice) return notFound();

  // DRAFT editable por cualquiera con acceso; CONFIRMED solo por el owner de la empresa.
  const isOwner = await isActiveUserOwner();
  const canEdit = invoice.status === 'DRAFT' || (invoice.status === 'CONFIRMED' && isOwner);

  const statusVariant = invoice.status === 'CONFIRMED' ? 'default' : invoice.status === 'PAID' ? 'success' : invoice.status === 'CANCELLED' ? 'destructive' : 'secondary';

  // Derivar OCs asociadas: FK legacy + derivadas por líneas (multi-OC)
  const linkedOrdersMap = new Map<string, string>();
  if (invoice.purchase_order) {
    linkedOrdersMap.set(invoice.purchase_order.id, invoice.purchase_order.full_number);
  }
  for (const l of invoice.lines) {
    const o = l.purchase_order_line?.order;
    if (o) linkedOrdersMap.set(o.id, o.full_number);
  }
  const linkedOrders = Array.from(linkedOrdersMap.entries()).map(([id, full_number]) => ({ id, full_number }));

  // Órdenes de pago vinculadas (vía payment_order_items)
  const linkedPaymentOrders = invoice.payment_order_items
    .filter((it) => it.payment_order)
    .map((it) => ({
      id: it.payment_order!.id,
      fullNumber: it.payment_order!.full_number,
      date: it.payment_order!.date,
      status: it.payment_order!.status as keyof typeof PAYMENT_ORDER_STATUS_LABELS,
      appliedAmount: Number(it.amount),
      discountAmount: Number(it.discount_amount),
    }))
    .sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime());

  const appliedCreditNotes = invoice.credit_note_applications_received.map((app) => ({
    id: app.id,
    creditNoteId: app.credit_note_id,
    fullNumber: app.credit_note?.full_number ?? '',
    issueDate: app.credit_note?.issue_date ?? null,
    total: Number(app.credit_note?.total ?? 0),
    appliedAmount: Number(app.amount),
  }));

  return (
    <div className="space-y-6">
      <div className="flex items-start justify-between">
        <div>
          <h1 className="text-2xl font-bold">{invoice.full_number}</h1>
          <p className="text-muted-foreground">{invoice.supplier?.business_name} — {invoice.supplier?.tax_id}</p>
          <div className="flex flex-wrap gap-2 mt-2">
            <Badge variant="outline">{VOUCHER_TYPE_LABELS[invoice.voucher_type] || invoice.voucher_type}</Badge>
            <Badge variant={statusVariant as any}>{INVOICE_STATUS_LABELS[invoice.status] || invoice.status}</Badge>
            {linkedOrders.map((o) => (
              <Badge key={o.id} variant="outline">OC: {o.full_number}</Badge>
            ))}
          </div>
        </div>
        <div className="flex gap-2">
          {canEdit && (
            <Button asChild variant="outline">
              <Link href={`/dashboard/purchasing/invoices/${invoice.id}/edit`}>
                <Pencil className="size-4 mr-2" /> Editar
              </Link>
            </Button>
          )}
          {invoice.status === 'DRAFT' && <PriceReviewButton documentId={invoice.id} type="invoice" />}
          <BackButton />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <Card>
          <CardHeader className="pb-2">
            <CardDescription>Fecha emisión</CardDescription>
            <CardTitle className="text-lg">{formatDateUTC(invoice.issue_date)}</CardTitle>
          </CardHeader>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardDescription>Vencimiento</CardDescription>
            <CardTitle className="text-lg">{formatDateUTC(invoice.due_date)}</CardTitle>
          </CardHeader>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardDescription>CAE</CardDescription>
            <CardTitle className="text-lg font-mono">{invoice.cae || '-'}</CardTitle>
          </CardHeader>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardDescription>
              Total{invoice.currency !== 'ARS' ? ` (${invoice.currency} @ ${Number(invoice.exchange_rate).toFixed(2)})` : ''}
            </CardDescription>
            <CardTitle className="text-lg">
              {invoice.currency === 'USD' ? 'US$' : '$'} {Number(invoice.total).toFixed(2)}
            </CardTitle>
            {invoice.currency !== 'ARS' && (
              <CardDescription className="mt-1">
                = ${(Number(invoice.total) * Number(invoice.exchange_rate)).toFixed(2)} ARS
              </CardDescription>
            )}
            {invoice.currency === 'ARS' && invoice.order_exchange_rate != null && (
              <CardDescription className="mt-1">
                OC en USD convertida a TC {Number(invoice.order_exchange_rate).toFixed(2)} = US${' '}
                {(Number(invoice.total) / Number(invoice.order_exchange_rate)).toFixed(2)}
              </CardDescription>
            )}
          </CardHeader>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Líneas</CardTitle>
          <CardDescription>{invoice.lines.length} items</CardDescription>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Producto</TableHead>
                <TableHead>Descripción</TableHead>
                {linkedOrders.length > 1 && <TableHead>OC</TableHead>}
                <TableHead className="text-right">Cantidad</TableHead>
                <TableHead className="text-right">Costo unit.</TableHead>
                <TableHead className="text-right">Descuento</TableHead>
                <TableHead className="text-right">IVA</TableHead>
                <TableHead className="text-right">Neto</TableHead>
                <TableHead className="text-right">Total</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {invoice.lines.map((line) => (
                <TableRow key={line.id}>
                  <TableCell className="font-mono text-xs">{line.product?.code || '-'}</TableCell>
                  <TableCell>{line.description}</TableCell>
                  {linkedOrders.length > 1 && (
                    <TableCell>
                      {line.purchase_order_line?.order ? (
                        <Badge variant="outline">{line.purchase_order_line.order.full_number}</Badge>
                      ) : (
                        <span className="text-muted-foreground text-xs">-</span>
                      )}
                    </TableCell>
                  )}
                  <TableCell className="text-right">{Number(line.quantity)}</TableCell>
                  <TableCell className="text-right">${Number(line.unit_cost).toFixed(2)}</TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {Number(line.discount_amount) > 0
                      ? (line.discount_type === 'PERCENTAGE'
                        ? `${Number(line.discount_value)}%`
                        : `-$${Number(line.discount_amount).toFixed(2)}`)
                      : '-'}
                  </TableCell>
                  <TableCell className="text-right">{Number(line.vat_rate)}%</TableCell>
                  <TableCell className="text-right">${Number(line.subtotal).toFixed(2)}</TableCell>
                  <TableCell className="text-right">${Number(line.total).toFixed(2)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
          <Separator className="my-4" />
          <div className="flex flex-col items-end gap-1 text-sm">
            {Number(invoice.discount_amount) > 0 && (
              <>
                <div>Subtotal bruto: <span className="font-mono font-medium">${(Number(invoice.subtotal) + Number(invoice.discount_amount)).toFixed(2)}</span></div>
                <div className="text-destructive">Descuentos: <span className="font-mono font-medium">-${Number(invoice.discount_amount).toFixed(2)}</span>
                  {invoice.global_discount_type && (
                    <span className="text-xs text-muted-foreground ml-1">
                      (global: {invoice.global_discount_type === 'PERCENTAGE' ? `${Number(invoice.global_discount_value)}%` : `$${Number(invoice.global_discount_value).toFixed(2)}`})
                    </span>
                  )}
                </div>
              </>
            )}
            <div>Subtotal neto: <span className="font-mono font-medium">${Number(invoice.subtotal).toFixed(2)}</span></div>
            <div>IVA: <span className="font-mono font-medium">${Number(invoice.vat_amount).toFixed(2)}</span></div>
            {Number(invoice.other_taxes) > 0 && (
              <div>Percepciones: <span className="font-mono font-medium">${Number(invoice.other_taxes).toFixed(2)}</span></div>
            )}
            {Number(invoice.other_charges) > 0 && (
              <div>Otros gastos: <span className="font-mono font-medium">${Number(invoice.other_charges).toFixed(2)}</span></div>
            )}
            <div className="text-lg font-bold">Total: <span className="font-mono">{invoice.currency === 'USD' ? 'US$' : '$'}{Number(invoice.total).toFixed(2)}</span></div>
            {invoice.currency !== 'ARS' && (
              <div className="text-sm text-muted-foreground">
                Tipo de cambio: {Number(invoice.exchange_rate).toFixed(2)} · Total en ARS:{' '}
                <span className="font-mono font-medium">${(Number(invoice.total) * Number(invoice.exchange_rate)).toFixed(2)}</span>
              </div>
            )}
          </div>
        </CardContent>
      </Card>

      {invoice.perceptions.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle>Percepciones</CardTitle>
            <CardDescription>
              Cargos adicionales informados por el proveedor (suman al total).
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Concepto</TableHead>
                  <TableHead className="text-right">Base</TableHead>
                  <TableHead className="text-right">Alícuota</TableHead>
                  <TableHead className="text-right">Monto</TableHead>
                  <TableHead>Notas</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {invoice.perceptions.map((p) => (
                  <TableRow key={p.id}>
                    <TableCell>
                      <div className="font-medium">{p.tax_type.name}</div>
                      {p.tax_type.jurisdiction && (
                        <div className="text-xs text-muted-foreground">{p.tax_type.jurisdiction}</div>
                      )}
                    </TableCell>
                    <TableCell className="text-right font-mono">${Number(p.base_amount).toFixed(2)}</TableCell>
                    <TableCell className="text-right font-mono">{Number(p.rate)}%</TableCell>
                    <TableCell className="text-right font-mono font-medium">${Number(p.amount).toFixed(2)}</TableCell>
                    <TableCell className="text-xs text-muted-foreground">{p.notes ?? '—'}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </CardContent>
        </Card>
      )}

      {invoice.other_charges_items.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle>Otros gastos</CardTitle>
            <CardDescription>
              Gastos adicionales que no afectan IVA (flete, seguro, etc.).
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Descripción</TableHead>
                  <TableHead className="text-right">Monto</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {invoice.other_charges_items.map((oc) => (
                  <TableRow key={oc.id}>
                    <TableCell>{oc.description}</TableCell>
                    <TableCell className="text-right font-mono font-medium">${Number(oc.amount).toFixed(2)}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </CardContent>
        </Card>
      )}

      {appliedCreditNotes.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle>Notas de crédito imputadas</CardTitle>
            <CardDescription>
              Crédito aplicado al saldo de esta factura. Una misma nota puede repartirse entre
              varias facturas.
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>N°</TableHead>
                  <TableHead>Fecha</TableHead>
                  <TableHead className="text-right">Total de la nota</TableHead>
                  <TableHead className="text-right">Imputado</TableHead>
                  <TableHead className="text-right">Acciones</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {appliedCreditNotes.map((nc) => (
                  <TableRow key={nc.id}>
                    <TableCell className="font-mono">{nc.fullNumber}</TableCell>
                    <TableCell>{nc.issueDate ? formatDateUTC(nc.issueDate) : '-'}</TableCell>
                    <TableCell className="text-right font-mono">${nc.total.toFixed(2)}</TableCell>
                    <TableCell className="text-right font-mono text-emerald-600">
                      −${nc.appliedAmount.toFixed(2)}
                    </TableCell>
                    <TableCell className="text-right">
                      <Button variant="ghost" size="sm" asChild>
                        <Link href={`/dashboard/purchasing/invoices/${nc.creditNoteId}`}>
                          Ver <ExternalLink className="size-3 ml-1" />
                        </Link>
                      </Button>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </CardContent>
        </Card>
      )}

      {linkedPaymentOrders.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle>Órdenes de Pago</CardTitle>
            <CardDescription>
              {linkedPaymentOrders.length} OP{linkedPaymentOrders.length === 1 ? '' : 's'} aplicada
              {linkedPaymentOrders.length === 1 ? '' : 's'} a esta factura
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>N°</TableHead>
                  <TableHead>Fecha</TableHead>
                  <TableHead>Estado</TableHead>
                  <TableHead className="text-right">Importe aplicado</TableHead>
                  <TableHead className="text-right">Acciones</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {linkedPaymentOrders.map((po) => {
                  const variant =
                    po.status === 'PAID'
                      ? 'success'
                      : po.status === 'CONFIRMED'
                        ? 'default'
                        : po.status === 'CANCELLED'
                          ? 'destructive'
                          : 'outline';
                  return (
                    <TableRow key={po.id}>
                      <TableCell className="font-mono">{po.fullNumber}</TableCell>
                      <TableCell>{formatDateUTC(po.date)}</TableCell>
                      <TableCell>
                        <Badge variant={variant as any}>
                          {PAYMENT_ORDER_STATUS_LABELS[po.status]}
                        </Badge>
                      </TableCell>
                      <TableCell className="text-right font-mono">
                        ${po.appliedAmount.toFixed(2)}
                        {po.discountAmount > 0 && (
                          <div className="text-xs text-muted-foreground">
                            + ${po.discountAmount.toFixed(2)} de descuento
                          </div>
                        )}
                      </TableCell>
                      <TableCell className="text-right">
                        <Button variant="ghost" size="sm" asChild>
                          <Link href={`/dashboard/treasury/payment-orders/${po.id}`}>
                            Ver <ExternalLink className="size-3 ml-1" />
                          </Link>
                        </Button>
                      </TableCell>
                    </TableRow>
                  );
                })}
              </TableBody>
            </Table>
          </CardContent>
        </Card>
      )}

      <InvoiceAttachmentSection invoiceId={invoice.id} documentKey={invoice.document_key} />
    </div>
  );
}
