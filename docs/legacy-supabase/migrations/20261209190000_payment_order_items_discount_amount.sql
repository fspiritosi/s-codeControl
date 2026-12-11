-- TKT-905: importe condonado por el descuento de la Orden de Pago, por ítem.
--
-- Una factura pagada con descuento queda cancelada por lo pagado MÁS lo que el
-- descuento le condonó. Hasta ahora solo se guardaba el % y el importe neto
-- pagado, así que la factura quedaba en "Pago parcial" con el descuento como
-- saldo pendiente.
--
-- Va en la moneda del comprobante, igual que `amount`. Los ítems existentes
-- quedan en 0: el script scripts/backfill-tkt-905-op-discounts.ts los completa
-- (reconstruye la base de cada línea igual que el formulario) y recalcula el
-- estado de las facturas.

ALTER TABLE "payment_order_items"
  ADD COLUMN IF NOT EXISTS "discount_amount" NUMERIC(15, 2) NOT NULL DEFAULT 0;
