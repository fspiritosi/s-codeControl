/**
 * Reglas fiscales de los comprobantes de compra según la condición del proveedor.
 *
 *   - Monotributista      → solo comprobantes C (Factura, NC y ND).
 *   - Cualquier otra      → solo comprobantes A y B.
 *   - Recibo              → no lleva letra, se admite siempre.
 *   - Comprobantes C      → nunca discriminan IVA: las líneas van al 0 %.
 *
 * Vive en `shared` porque lo usan proveedores y compras, y los módulos no
 * pueden importarse entre sí. Es puro (sin Prisma): corre en cliente y servidor.
 */

export type VoucherLetter = 'A' | 'B' | 'C';

const VOUCHER_LETTER_SUFFIX = /_([ABC])$/;

/** Letra del comprobante (`FACTURA_C` → `C`). `RECIBO` no tiene letra. */
export function getVoucherLetter(voucherType: string): VoucherLetter | null {
  const match = VOUCHER_LETTER_SUFFIX.exec(voucherType);
  return match ? (match[1] as VoucherLetter) : null;
}

/** Los comprobantes C no discriminan IVA. */
export function isVatFreeVoucherType(voucherType: string): boolean {
  return getVoucherLetter(voucherType) === 'C';
}

const MONOTRIBUTISTA = 'MONOTRIBUTISTA';

/**
 * Letras que puede emitir un proveedor. Sin condición conocida (proveedor
 * todavía no elegido) devuelve `null`: no hay restricción que aplicar.
 */
export function getAllowedVoucherLetters(
  taxCondition: string | null | undefined
): readonly VoucherLetter[] | null {
  if (!taxCondition) return null;
  return taxCondition === MONOTRIBUTISTA ? ['C'] : ['A', 'B'];
}

export function isVoucherTypeAllowedForSupplier(
  voucherType: string,
  taxCondition: string | null | undefined
): boolean {
  const letter = getVoucherLetter(voucherType);
  if (!letter) return true;
  const allowed = getAllowedVoucherLetters(taxCondition);
  return !allowed || allowed.includes(letter);
}

/** Mensaje de error si el tipo no corresponde al proveedor; `null` si es válido. */
export function getVoucherTypeSupplierError(
  voucherType: string,
  taxCondition: string | null | undefined
): string | null {
  if (isVoucherTypeAllowedForSupplier(voucherType, taxCondition)) return null;
  return taxCondition === MONOTRIBUTISTA
    ? 'El proveedor es Monotributista: solo puede emitir comprobantes C'
    : 'El proveedor no es Monotributista: no puede emitir comprobantes C, solo A o B';
}

/**
 * Mismo comprobante (Factura / NC / ND) con una letra válida para el proveedor.
 * Si el tipo ya es válido lo devuelve tal cual.
 */
export function coerceVoucherTypeForSupplier(
  voucherType: string,
  taxCondition: string | null | undefined
): string {
  if (isVoucherTypeAllowedForSupplier(voucherType, taxCondition)) return voucherType;
  const allowed = getAllowedVoucherLetters(taxCondition);
  if (!allowed) return voucherType;
  return voucherType.replace(VOUCHER_LETTER_SUFFIX, `_${allowed[0]}`);
}

/**
 * Condiciones fiscales que se pueden asignar a un proveedor. Exento y
 * Consumidor Final son condiciones de clientes: siguen en el enum de la base
 * por los proveedores ya cargados, pero no se ofrecen al crear o editar.
 */
export const SELECTABLE_SUPPLIER_TAX_CONDITIONS = [
  'RESPONSABLE_INSCRIPTO',
  'MONOTRIBUTISTA',
  'NO_RESPONSABLE',
] as const;
