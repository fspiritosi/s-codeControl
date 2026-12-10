import { describe, expect, it } from 'vitest';
import {
  creditSharesByLine,
  discountAmountsByLine,
  discountedAmounts,
  reconstructBases,
} from './payment-order-discount';

const line = (base: number, discountPct = 0, toOrderRate = 1, isOnAccount = false) => ({
  base,
  discountPct,
  toOrderRate,
  isOnAccount,
});

describe('discountedAmounts — descuento sobre factura menos NC', () => {
  it('factura $200, NC $50, 10%: se pagan $135', () => {
    const [amount] = discountedAmounts([line(200, 10)], 50);
    // importe imputado 185 − NC 50 = 135 = (200 − 50) × 0,9
    expect(amount).toBe(185);
    expect(amount! - 50).toBe(135);
  });

  it('sin créditos es base × (1 − desc%)', () => {
    expect(discountedAmounts([line(1000, 10)], 0)).toEqual([900]);
  });

  it('sin descuento devuelve null (el importe queda como está)', () => {
    expect(discountedAmounts([line(1000, 0)], 50)).toEqual([null]);
  });

  it('con el mismo % en varias líneas: Σ − NC = (Σ bases − NC) × (1 − desc%)', () => {
    const amounts = discountedAmounts([line(300, 10), line(700, 10)], 200);
    const total = amounts.reduce((acc: number, a) => acc + (a ?? 0), 0);
    expect(Math.round((total - 200) * 100) / 100).toBe(720);
  });

  it('el pago a cuenta no recibe parte de la NC', () => {
    const shares = creditSharesByLine([line(200, 10), line(500, 0, 1, true)], 50);
    expect(shares).toEqual([50, 0]);
  });

  it('la NC se reparte en la moneda de cada línea', () => {
    // Factura USD 100 a TC 1000 (= $100.000) y factura $100.000, NC $50.000.
    const shares = creditSharesByLine([line(100, 10, 1000), line(100000, 10)], 50000);
    expect(shares[0]).toBeCloseTo(25, 6); // USD 25 = $25.000
    expect(shares[1]).toBeCloseTo(25000, 6);
  });

  it('no reparte más NC que la suma de las bases', () => {
    expect(creditSharesByLine([line(100, 10)], 500)).toEqual([100]);
  });
});

describe('reconstructBases — editar un borrador', () => {
  it('recupera la base del caso $200 / NC $50 / 10%', () => {
    const bases = reconstructBases(
      [{ amount: 185, discountPct: 10, toOrderRate: 1, isOnAccount: false }],
      50
    );
    expect(bases).toEqual([200]);
  });

  it('recupera bases de varias líneas con distinto %', () => {
    const original = [line(300, 10), line(700, 5), line(150, 0)];
    const amounts = discountedAmounts(original, 200);
    const bases = reconstructBases(
      original.map((l, i) => ({ ...l, amount: amounts[i] ?? l.base })),
      200
    );
    expect(bases[0]).toBeCloseTo(300, 1);
    expect(bases[1]).toBeCloseTo(700, 1);
    expect(bases[2]).toBe(150);
  });
});

describe('discountAmountsByLine — lo que el descuento condona (TKT-905)', () => {
  const dl = (amount: number, discountPct: number, base?: number | null, isOnAccount = false) => ({
    amount,
    discountPct,
    toOrderRate: 1,
    isOnAccount,
    base,
  });

  it('factura $1000 con 10%: se pagan $900 y se condonan $100', () => {
    expect(discountAmountsByLine([dl(900, 10, 1000)], 0)).toEqual([100]);
  });

  it('sin base informada la reconstruye desde el importe y el %', () => {
    expect(discountAmountsByLine([dl(900, 10)], 0)).toEqual([100]);
  });

  it('con NC en la orden: factura $200, NC $50, 10% → paga $185, condona $15', () => {
    expect(discountAmountsByLine([dl(185, 10, 200)], 50)).toEqual([15]);
    expect(discountAmountsByLine([dl(185, 10)], 50)).toEqual([15]);
  });

  it('toma la base informada cuando cuadra con el importe', () => {
    // 1234,57 al 7% = 1148,15: condona 86,42 sin pasar por la reconstrucción.
    expect(discountAmountsByLine([dl(1148.15, 7, 1234.57)], 0)).toEqual([86.42]);
  });

  it('ignora una base que no cuadra con el importe (no infla lo condonado)', () => {
    // Un cliente que manda base 5000 para un pago de 900 al 10% no logra
    // marcar $4100 como condonados.
    expect(discountAmountsByLine([dl(900, 10, 5000)], 0)).toEqual([100]);
  });

  it('sin descuento o pago a cuenta: 0', () => {
    expect(discountAmountsByLine([dl(900, 0, 900), dl(500, 10, 555.56, true)], 0)).toEqual([0, 0]);
  });
});
