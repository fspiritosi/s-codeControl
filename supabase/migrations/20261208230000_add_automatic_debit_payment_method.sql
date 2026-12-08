-- Agrega Débito automático como método de pago de la Orden de Pago.
-- Se asocia a la cuenta bancaria de la que se debita; al confirmar la OP genera
-- un bank_movement tipo DEBIT que resta del saldo de la cuenta.

ALTER TYPE "payment_method" ADD VALUE IF NOT EXISTS 'AUTOMATIC_DEBIT';
