/**
 * Conteo físico — la prueba de salida de la etapa 1 (Q7, 2026-12-04):
 * el stock de la app coincide con el estante dentro de ±2% POR PAPEL.
 *
 * Un conteo es por lote (el ajuste sale de un lote), pero la prueba se mide
 * por papel: se suman los lotes contados de cada ítem. Por papel y no en
 * total, porque 500 pliegos de menos en un papel y 500 de más en otro se
 * anulan en el total y la prueba pasaría con los dos mal.
 */

export const COUNT_TOLERANCE = 0.02;

export interface CountRow {
  item_id: string;
  lot_id: string;
  counted_quantity: number;
  system_quantity: number;
}

export interface ItemCountSummary {
  item_id: string;
  lots: number;
  system: number;
  counted: number;
  difference: number;
  /** Diferencia sobre el saldo de la app; null si la app decía 0. */
  pct: number | null;
  withinTolerance: boolean;
}

/**
 * Pasa si |contado - app| ≤ 2% del saldo de la app. Con saldo 0, sólo pasa si
 * tampoco se contó nada: cualquier papel encontrado donde la app no tenía es
 * una diferencia real, no ruido de conteo.
 */
export function withinTolerance(system: number, counted: number, tolerance = COUNT_TOLERANCE): boolean {
  if (system === 0) return counted === 0;
  return Math.abs(counted - system) <= Math.abs(system) * tolerance + 1e-9;
}

/** Un conteo por lote: si el mismo lote aparece dos veces, vale el último de la lista. */
export function summarizeCountsByItem(rows: CountRow[], tolerance = COUNT_TOLERANCE): ItemCountSummary[] {
  const byLot = new Map<string, CountRow>();
  for (const r of rows) byLot.set(r.lot_id, r);

  const byItem = new Map<string, { lots: number; system: number; counted: number }>();
  for (const r of byLot.values()) {
    const acc = byItem.get(r.item_id) ?? { lots: 0, system: 0, counted: 0 };
    acc.lots += 1;
    acc.system += Number(r.system_quantity);
    acc.counted += Number(r.counted_quantity);
    byItem.set(r.item_id, acc);
  }

  return [...byItem.entries()].map(([item_id, a]) => {
    const difference = round3(a.counted - a.system);
    return {
      item_id,
      lots: a.lots,
      system: round3(a.system),
      counted: round3(a.counted),
      difference,
      pct: a.system === 0 ? null : difference / a.system,
      withinTolerance: withinTolerance(a.system, a.counted, tolerance),
    };
  });
}

function round3(n: number): number {
  return Math.round(n * 1000) / 1000;
}
