/**
 * Stock por papel, todos los proveedores (etapa 1).
 *
 * Un ítem = un papel (material + gramaje + tamaño); el proveedor va en cada
 * lote, que es una entrega (dueño, 2026-12-21; reemplaza la Q10 del 2026-12-04,
 * que separaba un ítem por proveedor). Esta vista responde cuánto Couché 150 g
 * 72×102 hay en total, y de quién. Sigue juntando ítems con la misma clave: el
 * catálogo de prueba los tiene repetidos y alguien puede crear uno de más.
 *
 * Clave del papel: material (el nombre antes del primer número, sin "Papel " ni
 * tildes) + gramaje + tamaño sin orientación (72×102 = 102×72) + unidad (no se
 * suman pliegos con kilos). Un ítem sin gramaje no se junta con nadie: es su
 * propio grupo, porque adivinar que dos insumos son "el mismo" es peor que no
 * juntarlos.
 */
import { normalizeBaseKey, splitVariant } from '@/lib/item-grouping';

export interface PaperItem {
  id: string;
  name: string;
  unit?: string | null;
  grammage_gsm?: number | null;
  sheet_width_cm?: number | null;
  sheet_height_cm?: number | null;
  min_stock?: number | null;
}

export interface PaperLot {
  item_id: string;
  supplier_name?: string | null;
  quantity_available: number | string;
  unit_cost?: number | string | null;
}

export interface SupplierStock {
  supplier: string;
  quantity: number;
  lots: number;
  /** Costo medio ponderado por el saldo; null si ningún lote trae costo (o el rol no lo ve). */
  avgUnitCost: number | null;
}

export interface PaperStock {
  key: string;
  label: string;
  unit: string;
  itemIds: string[];
  total: number;
  minStock: number;
  belowMin: boolean;
  suppliers: SupplierStock[];
}

const NO_SUPPLIER = 'Sin proveedor';

function sizeKey(w?: number | null, h?: number | null): string | null {
  if (!w || !h) return null;
  const [a, b] = [Number(w), Number(h)].sort((x, y) => x - y);
  return `${fmtNum(a)}×${fmtNum(b)}`;
}

function fmtNum(n: number): string {
  return Number.isInteger(n) ? String(n) : String(Math.round(n * 10) / 10).replace('.', ',');
}

export function paperKey(item: PaperItem): { key: string; label: string } {
  const unit = (item.unit ?? '').trim().toLowerCase();
  if (!item.grammage_gsm) return { key: `item:${item.id}`, label: item.name };
  const { base } = splitVariant(item.name);
  const size = sizeKey(item.sheet_width_cm, item.sheet_height_cm);
  const g = fmtNum(Number(item.grammage_gsm));
  return {
    key: ['paper', normalizeBaseKey(base), g, size ?? '-', unit].join('|'),
    label: [base.replace(/^papel\s+/i, ''), `${g} g`, size].filter(Boolean).join(' '),
  };
}

export function stockByPaper(items: PaperItem[], lots: PaperLot[]): PaperStock[] {
  const itemById = new Map(items.map((i) => [i.id, i]));
  type SupAcc = { q: number; lots: number; costQ: number; cost: number };
  type Group = PaperStock & { _sup: Map<string, SupAcc> };
  const groups = new Map<string, Group>();

  for (const item of items) {
    const { key, label } = paperKey(item);
    const g: Group = groups.get(key) ?? {
      key, label, unit: item.unit ?? '', itemIds: [], total: 0, minStock: 0, belowMin: false, suppliers: [], _sup: new Map<string, SupAcc>(),
    };
    g.itemIds.push(item.id);
    g.minStock += Number(item.min_stock ?? 0);
    groups.set(key, g);
  }

  for (const lot of lots) {
    const item = itemById.get(lot.item_id);
    if (!item) continue;
    const q = Number(lot.quantity_available);
    if (!(q > 0)) continue;
    const g = groups.get(paperKey(item).key)!;
    g.total += q;
    const name = lot.supplier_name?.trim() || NO_SUPPLIER;
    const s = g._sup.get(name) ?? { q: 0, lots: 0, costQ: 0, cost: 0 };
    s.q += q;
    s.lots += 1;
    if (lot.unit_cost !== null && lot.unit_cost !== undefined && lot.unit_cost !== '') {
      s.costQ += q;
      s.cost += q * Number(lot.unit_cost);
    }
    g._sup.set(name, s);
  }

  return [...groups.values()]
    .map(({ _sup, ...g }) => ({
      ...g,
      total: round3(g.total),
      belowMin: g.minStock > 0 && g.total < g.minStock,
      suppliers: [..._sup.entries()]
        .map(([supplier, s]) => ({
          supplier,
          quantity: round3(s.q),
          lots: s.lots,
          avgUnitCost: s.costQ > 0 ? s.cost / s.costQ : null,
        }))
        .sort((a, b) => b.quantity - a.quantity),
    }))
    .sort((a, b) => a.label.localeCompare(b.label, 'es'));
}

function round3(n: number): number {
  return Math.round(n * 1000) / 1000;
}
