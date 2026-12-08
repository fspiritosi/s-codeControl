'use client';

import { ColumnDef } from '@tanstack/react-table';
import { Badge } from '@/shared/components/ui/badge';
import { formatCuit } from '@/shared/lib/cuit';
import { Button } from '@/shared/components/ui/button';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/shared/components/ui/dropdown-menu';
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '@/shared/components/ui/alert-dialog';
import { INVOICE_STATUS_LABELS, VOUCHER_TYPE_LABELS, INVOICE_RECEIVING_STATUS_LABELS, INVOICE_RECEIVING_STATUS_COLORS } from '@/modules/purchasing/shared/types';
import { confirmPurchaseInvoice, deletePurchaseInvoice } from '../actions.server';
import {
  applyCreditNoteToInvoices,
  getCreditNoteApplicationSuggestion,
} from '@/shared/actions/credit-notes';
import { formatDateUTC } from '@/shared/lib/utils/formatters';
import { MoreHorizontal, Eye, CheckCircle, Pencil, Trash2 } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useState } from 'react';
import { toast } from 'sonner';

function ActionsCell({ row, isOwner }: { row: any; isOwner: boolean }) {
  const router = useRouter();
  const status = row.original.status;
  const id = row.original.id;
  const fullNumber = row.original.full_number;
  const [confirmDeleteOpen, setConfirmDeleteOpen] = useState(false);
  // Ofrecimiento de imputar una NC recién confirmada a la factura que corrige
  // (TKT-586). Es una oferta, no un automatismo: el usuario puede decir que no
  // y hacerlo después desde la cuenta corriente del proveedor.
  const [creditSuggestion, setCreditSuggestion] = useState<{
    creditNoteId: string;
    creditNoteFullNumber: string;
    invoiceId: string;
    invoiceFullNumber: string;
    suggestedAmount: number;
  } | null>(null);
  const [applyingSuggestion, setApplyingSuggestion] = useState(false);

  const fmtAmount = (n: number) =>
    `$${n.toLocaleString('es-AR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

  const applySuggestion = () => {
    if (!creditSuggestion) return;
    setApplyingSuggestion(true);
    toast.promise(
      async () => {
        const res = await applyCreditNoteToInvoices({
          creditNoteId: creditSuggestion.creditNoteId,
          allocations: [
            {
              invoiceId: creditSuggestion.invoiceId,
              amount: creditSuggestion.suggestedAmount,
            },
          ],
        });
        if (!res.ok) throw new Error(res.error ?? 'No se pudo imputar');
        setCreditSuggestion(null);
        setApplyingSuggestion(false);
        router.refresh();
      },
      {
        loading: 'Imputando...',
        success: 'Crédito imputado',
        error: (e) => {
          setApplyingSuggestion(false);
          return e.message;
        },
      }
    );
  };

  // DRAFT: editable por cualquiera con acceso. CONFIRMED: solo el owner de la empresa.
  const canEdit = status === 'DRAFT' || (status === 'CONFIRMED' && isOwner);

  const handleDelete = () => {
    toast.promise(
      async () => {
        const result = await deletePurchaseInvoice(id);
        if (result.error) throw new Error(result.error);
        router.refresh();
      },
      { loading: 'Eliminando...', success: 'Factura eliminada', error: (e) => e.message }
    );
  };

  return (
    <>
      <DropdownMenu>
        <DropdownMenuTrigger asChild>
          <Button variant="ghost" size="icon" className="size-8">
            <MoreHorizontal className="size-4" />
          </Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end">
          <DropdownMenuItem asChild>
            <Link href={`/dashboard/purchasing/invoices/${id}`}>
              <Eye className="size-4 mr-2" /> Ver detalle
            </Link>
          </DropdownMenuItem>
          {canEdit && (
            <>
              <DropdownMenuSeparator />
              <DropdownMenuItem asChild>
                <Link href={`/dashboard/purchasing/invoices/${id}/edit`}>
                  <Pencil className="size-4 mr-2" /> Editar
                </Link>
              </DropdownMenuItem>
            </>
          )}
          {status === 'DRAFT' && (
            <DropdownMenuItem
              onClick={() => {
                toast.promise(
                  async () => {
                    const result = await confirmPurchaseInvoice(id);
                    if (result.error) throw new Error(result.error);
                    router.refresh();
                    // Si es una NC con factura de referencia que todavía debe
                    // algo, se ofrece imputarla ahí mismo.
                    const suggestion = await getCreditNoteApplicationSuggestion(id);
                    if (suggestion) setCreditSuggestion(suggestion);
                  },
                  { loading: 'Confirmando...', success: 'Factura confirmada', error: (e) => e.message }
                );
              }}
            >
              <CheckCircle className="size-4 mr-2" /> Confirmar
            </DropdownMenuItem>
          )}
          {isOwner && (
            <>
              <DropdownMenuSeparator />
              <DropdownMenuItem
                className="text-destructive focus:text-destructive"
                onSelect={(e) => {
                  e.preventDefault();
                  setConfirmDeleteOpen(true);
                }}
              >
                <Trash2 className="size-4 mr-2" /> Eliminar
              </DropdownMenuItem>
            </>
          )}
        </DropdownMenuContent>
      </DropdownMenu>

      <AlertDialog
        open={!!creditSuggestion}
        onOpenChange={(open) => !open && setCreditSuggestion(null)}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              ¿Imputar la nota {creditSuggestion?.creditNoteFullNumber} a{' '}
              {creditSuggestion?.invoiceFullNumber}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              Se imputarían {fmtAmount(creditSuggestion?.suggestedAmount ?? 0)} al saldo de esa
              factura. Si preferís usar el crédito en otra factura o en una orden de pago,
              elegí &quot;Ahora no&quot;: queda disponible en la cuenta corriente del proveedor.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={applyingSuggestion}>Ahora no</AlertDialogCancel>
            <AlertDialogAction
              onClick={(e) => {
                e.preventDefault();
                applySuggestion();
              }}
              disabled={applyingSuggestion}
            >
              Imputar
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog open={confirmDeleteOpen} onOpenChange={setConfirmDeleteOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Eliminar factura {fullNumber}</AlertDialogTitle>
            <AlertDialogDescription>
              Esta acción elimina la factura de forma permanente, incluso si está confirmada. No se
              puede deshacer. Si la factura tiene pagos imputados o movimientos de caja, el sistema
              lo impedirá.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancelar</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
              onClick={handleDelete}
            >
              Eliminar
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}

export function makeInvoiceColumns(isOwner: boolean): ColumnDef<any>[] {
  return [
  {
    accessorKey: 'full_number',
    header: 'Número',
    meta: { title: 'Número' },
    cell: ({ row }) => <span className="font-mono font-medium">{row.original.full_number}</span>,
  },
  {
    accessorKey: 'voucher_type',
    header: 'Tipo',
    meta: { title: 'Tipo' },
    cell: ({ row }) => (
      <Badge variant="outline">{VOUCHER_TYPE_LABELS[row.original.voucher_type] || row.original.voucher_type}</Badge>
    ),
    filterFn: 'equals',
  },
  {
    id: 'supplier',
    header: 'Proveedor',
    meta: { title: 'Proveedor' },
    cell: ({ row }) => (
      <div className="flex flex-col">
        <span className="text-sm">{row.original.supplier?.business_name}</span>
        {row.original.supplier?.tax_id && (
          <span className="text-xs text-muted-foreground font-mono">
            {formatCuit(row.original.supplier.tax_id)}
          </span>
        )}
      </div>
    ),
  },
  {
    accessorKey: 'issue_date',
    header: 'Fecha',
    meta: { title: 'Fecha' },
    cell: ({ row }) => <span className="text-sm">{formatDateUTC(row.original.issue_date)}</span>,
  },
  {
    accessorKey: 'currency',
    header: 'Moneda',
    meta: { title: 'Moneda' },
    cell: ({ row }) => {
      const currency = row.original.currency || 'ARS';
      if (currency === 'ARS') return <span className="text-sm text-muted-foreground">ARS</span>;
      return (
        <div className="text-sm">
          <span className="font-medium">{currency}</span>
          <span className="text-muted-foreground"> @ {Number(row.original.exchange_rate || 1).toFixed(2)}</span>
        </div>
      );
    },
  },
  {
    accessorKey: 'total',
    header: 'Total',
    meta: { title: 'Total' },
    cell: ({ row }) => {
      const currency = row.original.currency || 'ARS';
      const total = Number(row.original.total);
      const rate = Number(row.original.exchange_rate || 1);
      const symbol = currency === 'USD' ? 'US$' : '$';
      return (
        <div className="text-right">
          <div className="font-medium">
            {symbol} {total.toFixed(2)}
          </div>
          {currency !== 'ARS' && (
            <div className="text-xs text-muted-foreground">
              $ {(total * rate).toFixed(2)} ARS
            </div>
          )}
        </div>
      );
    },
  },
  {
    accessorKey: 'status',
    header: 'Estado',
    meta: { title: 'Estado' },
    cell: ({ row }) => {
      const s = row.original.status;
      const variant = s === 'CONFIRMED' ? 'default' : s === 'PAID' ? 'success' : s === 'CANCELLED' ? 'destructive' : 'secondary';
      return <Badge variant={variant as any}>{INVOICE_STATUS_LABELS[s] || s}</Badge>;
    },
    filterFn: 'equals',
  },
  {
    accessorKey: 'receiving_status',
    header: 'Recepción',
    meta: { title: 'Recepción' },
    cell: ({ row }) => {
      const s = row.original.receiving_status;
      if (!s || s === 'NOT_RECEIVED') return <Badge variant="secondary">{INVOICE_RECEIVING_STATUS_LABELS[s] || 'Sin recibir'}</Badge>;
      const variant = INVOICE_RECEIVING_STATUS_COLORS[s] || 'secondary';
      return <Badge variant={variant as any}>{INVOICE_RECEIVING_STATUS_LABELS[s] || s}</Badge>;
    },
    filterFn: 'equals',
  },
    {
      id: 'actions',
      header: '',
      cell: ({ row }) => <ActionsCell row={row} isOwner={isOwner} />,
    },
  ];
}
