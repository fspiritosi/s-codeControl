import { describe, expect, it } from 'vitest';
import {
  coerceVoucherTypeForSupplier,
  getAllowedVoucherLetters,
  getVoucherLetter,
  getVoucherTypeSupplierError,
  isVatFreeVoucherType,
  isVoucherTypeAllowedForSupplier,
} from './purchase-voucher-rules';

describe('getVoucherLetter', () => {
  it('devuelve la letra del comprobante', () => {
    expect(getVoucherLetter('FACTURA_A')).toBe('A');
    expect(getVoucherLetter('NOTA_CREDITO_B')).toBe('B');
    expect(getVoucherLetter('NOTA_DEBITO_C')).toBe('C');
  });

  it('el recibo no tiene letra', () => {
    expect(getVoucherLetter('RECIBO')).toBeNull();
  });
});

describe('isVatFreeVoucherType', () => {
  it('los comprobantes C no llevan IVA', () => {
    expect(isVatFreeVoucherType('FACTURA_C')).toBe(true);
    expect(isVatFreeVoucherType('NOTA_CREDITO_C')).toBe(true);
    expect(isVatFreeVoucherType('NOTA_DEBITO_C')).toBe(true);
  });

  it('A, B y recibo sí pueden llevar IVA', () => {
    expect(isVatFreeVoucherType('FACTURA_A')).toBe(false);
    expect(isVatFreeVoucherType('FACTURA_B')).toBe(false);
    expect(isVatFreeVoucherType('RECIBO')).toBe(false);
  });
});

describe('isVoucherTypeAllowedForSupplier', () => {
  it('el monotributista solo emite C', () => {
    expect(isVoucherTypeAllowedForSupplier('FACTURA_C', 'MONOTRIBUTISTA')).toBe(true);
    expect(isVoucherTypeAllowedForSupplier('NOTA_CREDITO_C', 'MONOTRIBUTISTA')).toBe(true);
    expect(isVoucherTypeAllowedForSupplier('FACTURA_A', 'MONOTRIBUTISTA')).toBe(false);
    expect(isVoucherTypeAllowedForSupplier('FACTURA_B', 'MONOTRIBUTISTA')).toBe(false);
  });

  it('quien no es monotributista solo emite A y B', () => {
    for (const condition of ['RESPONSABLE_INSCRIPTO', 'NO_RESPONSABLE', 'EXENTO', 'CONSUMIDOR_FINAL']) {
      expect(isVoucherTypeAllowedForSupplier('FACTURA_A', condition)).toBe(true);
      expect(isVoucherTypeAllowedForSupplier('NOTA_DEBITO_B', condition)).toBe(true);
      expect(isVoucherTypeAllowedForSupplier('FACTURA_C', condition)).toBe(false);
      expect(isVoucherTypeAllowedForSupplier('NOTA_CREDITO_C', condition)).toBe(false);
    }
  });

  it('el recibo se admite siempre', () => {
    expect(isVoucherTypeAllowedForSupplier('RECIBO', 'MONOTRIBUTISTA')).toBe(true);
    expect(isVoucherTypeAllowedForSupplier('RECIBO', 'RESPONSABLE_INSCRIPTO')).toBe(true);
  });

  it('sin proveedor elegido no hay restricción', () => {
    expect(getAllowedVoucherLetters(null)).toBeNull();
    expect(isVoucherTypeAllowedForSupplier('FACTURA_C', null)).toBe(true);
    expect(isVoucherTypeAllowedForSupplier('FACTURA_A', undefined)).toBe(true);
  });
});

describe('getVoucherTypeSupplierError', () => {
  it('no hay error cuando el tipo corresponde', () => {
    expect(getVoucherTypeSupplierError('FACTURA_C', 'MONOTRIBUTISTA')).toBeNull();
    expect(getVoucherTypeSupplierError('FACTURA_A', 'RESPONSABLE_INSCRIPTO')).toBeNull();
  });

  it('explica el motivo según la condición', () => {
    expect(getVoucherTypeSupplierError('FACTURA_A', 'MONOTRIBUTISTA')).toMatch(/solo puede emitir comprobantes C/);
    expect(getVoucherTypeSupplierError('FACTURA_C', 'RESPONSABLE_INSCRIPTO')).toMatch(/solo A o B/);
  });
});

describe('coerceVoucherTypeForSupplier', () => {
  it('conserva el comprobante y cambia la letra', () => {
    expect(coerceVoucherTypeForSupplier('FACTURA_A', 'MONOTRIBUTISTA')).toBe('FACTURA_C');
    expect(coerceVoucherTypeForSupplier('NOTA_CREDITO_B', 'MONOTRIBUTISTA')).toBe('NOTA_CREDITO_C');
    expect(coerceVoucherTypeForSupplier('FACTURA_C', 'RESPONSABLE_INSCRIPTO')).toBe('FACTURA_A');
    expect(coerceVoucherTypeForSupplier('NOTA_DEBITO_C', 'RESPONSABLE_INSCRIPTO')).toBe('NOTA_DEBITO_A');
  });

  it('no toca un tipo ya válido ni el recibo', () => {
    expect(coerceVoucherTypeForSupplier('FACTURA_B', 'RESPONSABLE_INSCRIPTO')).toBe('FACTURA_B');
    expect(coerceVoucherTypeForSupplier('RECIBO', 'MONOTRIBUTISTA')).toBe('RECIBO');
    expect(coerceVoucherTypeForSupplier('FACTURA_C', null)).toBe('FACTURA_C');
  });
});
