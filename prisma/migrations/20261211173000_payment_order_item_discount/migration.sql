-- Fix TKT-905: la factura pasa a Pagada al pagar la OP con descuento.
-- La columna discount_amount existía en schema.prisma (rama de migración) pero
-- nunca se aplicó en la base de Supabase, así que el clon del cutover tampoco
-- la tenía: el alta de órdenes de pago fallaba con P2022 al listar documentos.
-- Se agrega acá con IF NOT EXISTS para que sea idempotente en bases donde ya
-- se haya aplicado a mano (producción, 2026-12-11).

ALTER TABLE "payment_order_items" ADD COLUMN IF NOT EXISTS "discount_amount" DECIMAL(15,2) NOT NULL DEFAULT 0;
