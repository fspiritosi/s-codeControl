/**
 * Descuento de una Orden de Pago con créditos de notas de crédito.
 *
 * El descuento se aplica sobre lo que se debe después de restar las NC, no
 * sobre el importe de la factura: factura $200 − NC $50 = $150, y sobre esos
 * $150 va el descuento. Con 10%: se pagan $135.
 *
 * Las NC asociadas a la factura ya vienen restadas del saldo (base) de la
 * línea. Las NC cargadas como crédito en la orden son de la orden entera, así
 * que se reparten entre las líneas en proporción a su base y el descuento de
 * cada línea se calcula sobre su base menos su parte de NC:
 *
 *   importe = base − desc% × (base − parte de NC)
 *
 * Con el mismo % en todas las líneas: Σ importes − NC = (Σ bases − NC) × (1 − desc%).
 */

export interface DiscountLine {
  /** Saldo del comprobante, en su moneda, sobre el que se aplica el descuento. */
  base: number;
  /** % de descuento (0-100). */
  discountPct: number;
  /** Factor para pasar un importe de la moneda de la línea a la de la orden. */
  toOrderRate: number;
  /** Los pagos a cuenta no llevan NC: no son deuda. */
  isOnAccount: boolean;
}

const round2 = (n: number) => Math.round(n * 100) / 100;

/**
 * Parte de los créditos de NC (en moneda de la orden) que le toca a cada línea,
 * devuelta en la moneda de la línea. Nunca reparte más que la suma de las bases.
 */
export function creditSharesByLine(lines: DiscountLine[], creditsTotal: number): number[] {
  const weights = lines.map((l) =>
    l.isOnAccount || !(l.base > 0) || !(l.toOrderRate > 0) ? 0 : l.base * l.toOrderRate
  );
  const totalWeight = weights.reduce((acc, w) => acc + w, 0);
  if (!(creditsTotal > 0) || !(totalWeight > 0)) return lines.map(() => 0);
  const applied = Math.min(creditsTotal, totalWeight);
  return lines.map((l, i) =>
    weights[i] > 0 ? (applied * weights[i]) / totalWeight / l.toOrderRate : 0
  );
}

/** Importe neto de cada línea con descuento, en su moneda. null = sin descuento. */
export function discountedAmounts(lines: DiscountLine[], creditsTotal: number): (number | null)[] {
  const shares = creditSharesByLine(lines, creditsTotal);
  return lines.map((l, i) => {
    const disc = l.discountPct / 100;
    if (!(disc > 0) || !(l.base > 0)) return null;
    return round2(l.base - disc * (l.base - shares[i]));
  });
}

/**
 * Inversa de `discountedAmounts`: reconstruye la base de cada línea a partir del
 * importe guardado, el % y los créditos de la orden (al editar un borrador).
 * La parte de NC depende de las bases, así que se resuelve por aproximaciones
 * sucesivas; converge en pocas vueltas porque el descuento es menor al 100%.
 */
export function reconstructBases(
  lines: Array<Omit<DiscountLine, 'base'> & { amount: number }>,
  creditsTotal: number
): number[] {
  const factor = (pct: number) => (pct > 0 && pct < 100 ? 1 - pct / 100 : 1);
  let bases = lines.map((l) => l.amount / factor(l.discountPct));
  for (let iter = 0; iter < 50; iter++) {
    const shares = creditSharesByLine(
      lines.map((l, i) => ({ ...l, base: bases[i] })),
      creditsTotal
    );
    const next = lines.map((l, i) => {
      const disc = l.discountPct > 0 && l.discountPct < 100 ? l.discountPct / 100 : 0;
      return disc ? (l.amount - disc * shares[i]) / (1 - disc) : l.amount;
    });
    const converged = next.every((b, i) => Math.abs(b - bases[i]) < 0.0001);
    bases = next;
    if (converged) break;
  }
  return bases.map(round2);
}

/**
 * Importe que el descuento le condona a cada línea, en su moneda (TKT-905).
 *
 * La factura queda cancelada por lo pagado (`amount`) más esto: sin este
 * término, una factura pagada con 10% de descuento quedaba con ese 10% como
 * saldo pendiente y en "Pago parcial".
 *
 * Toma la base que mandó el formulario si cuadra con el importe (el formulario
 * la conoce exacta); si falta o no cuadra —ítems viejos, o un cliente que manda
 * cualquier cosa— la reconstruye desde el importe y el %, igual que al editar
 * un borrador. Pagos a cuenta y líneas sin descuento: 0.
 */
export function discountAmountsByLine(
  lines: Array<Omit<DiscountLine, 'base'> & { amount: number; base?: number | null }>,
  creditsTotal: number
): number[] {
  const hasDiscount = (l: { discountPct: number; isOnAccount: boolean }) =>
    !l.isOnAccount && l.discountPct > 0 && l.discountPct < 100;
  if (!lines.some(hasDiscount)) return lines.map(() => 0);

  // La base informada solo se acepta si, aplicándole el descuento, da el
  // importe guardado (tolerancia de redondeo). Si no, se reconstruye.
  const informed = lines.map((l) => (l.base != null && l.base > 0 ? l.base : null));
  let bases: number[];
  if (informed.every((b, i) => b !== null || !hasDiscount(lines[i]))) {
    const candidate = lines.map((l, i) => informed[i] ?? l.amount);
    const expected = discountedAmounts(
      lines.map((l, i) => ({ ...l, base: candidate[i] })),
      creditsTotal
    );
    const consistent = lines.every(
      (l, i) => !hasDiscount(l) || Math.abs((expected[i] ?? l.amount) - l.amount) <= 0.011
    );
    bases = consistent ? candidate : reconstructBases(lines, creditsTotal);
  } else {
    bases = reconstructBases(lines, creditsTotal);
  }

  return lines.map((l, i) => (hasDiscount(l) ? Math.max(0, round2(bases[i] - l.amount)) : 0));
}
