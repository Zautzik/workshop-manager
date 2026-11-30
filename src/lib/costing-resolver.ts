/**
 * Resolve the estimate engine's cost keys from the shared DB cost catalog and
 * real purchase-weighted material costs (COST layer 3b).
 *
 * v2 (demo plan §6.3): rates are matched by STABLE catalog_key first — a
 * renamed catalog line no longer silently drops a quote back to the engine's
 * toy defaults (the audit's "3.4× mispricing bomb"). Legacy exact-name
 * matching remains as fallback for rows without a key. Unresolvable keys keep
 * DEFAULT_COSTS, so the engine always prices something.
 *
 * Also maps labor (Operador de Prensa / Terminaciones) and the overhead %
 * line — the engine now quotes them (audit OF-20).
 */
import type { CostCenterItem } from '@/types/work-category';
import type { CostOverrides } from '@/lib/ot-calculations';
import type { MaterialCost } from '@/hooks/use-cost-catalog';
import { chooseMaterialPrice } from '@/lib/material-price-sanity';

export interface CostSpec {
  color_front: string;
  color_back: string;
  substrate_type: string;
  grammage_gsm: number;
}

const COLOR_COUNT: Record<string, number> = {
  cmyk: 4, cmyk_pantone: 5, '3_color': 3, '2_color': 2, '1_color': 1, sin_impresion: 0,
};

/** Stable catalog_key → engine cost key (migration 20260719120000 seeds them). */
const KEY_TO_ENGINE: Record<string, keyof CostOverrides> = {
  corte_guillotina: 'cut_per_hour',
  troquelado: 'troquelado_per_hour',
  doblado: 'plegado_per_hour',
  pegado_automatico: 'pegado_per_hour',
  laminado: 'laminado_per_hour',
  barniz: 'barniz_per_hour',
  relieve: 'relieve_per_hour',
  perforado: 'perforado_per_hour',
  hot_stamping: 'hot_stamping_per_hour',
  uv_localizado: 'uv_localizado_per_hour',
  numeracion: 'numeracion_per_hour',
  plancha_ctp: 'plate_per_unit',
  tinta_cmyk: 'ink_per_kg',
  operador_prensa: 'press_labor_per_hour',
  operador_terminaciones: 'finish_labor_per_hour',
  overhead_general: 'overhead_pct',
  // Nothing mapped the click price until 2026-11-30 (found in D2): digital
  // was always valued at the engine default, whatever the catalog said.
  impresion_digital: 'digital_click',
};

/** Legacy fallback: exact seed names (rows created before catalog_key). */
const NAME_TO_KEY: Record<string, keyof CostOverrides> = {
  'Corte Final (Guillotina)': 'cut_per_hour',
  'Corte Resma (Guillotina)': 'cut_per_hour',
  'Troquelado': 'troquelado_per_hour',
  'Doblado': 'plegado_per_hour',
  'Pegado Automático': 'pegado_per_hour',
  'Laminado': 'laminado_per_hour',
  'Barniz UV': 'barniz_per_hour',
  'Perforado': 'perforado_per_hour',
  'Hot Stamping': 'hot_stamping_per_hour',
  'UV Localizado': 'uv_localizado_per_hour',
  'Numeración': 'numeracion_per_hour',
  'Operador de Prensa': 'press_labor_per_hour',
  'Operador de Terminaciones': 'finish_labor_per_hour',
  'Impresión Digital': 'digital_click',
};

const OFFSET_KEY_BY_COLORS: Record<number, string> = {
  1: 'offset_1c', 2: 'offset_2c', 3: 'offset_4c', 4: 'offset_4c', 5: 'offset_4c',
};
/**
 * Every catalog_key the engine reads. The price-list template (D2,
 * src/lib/master-data) is built from this list, so a new key here shows up in
 * the template and in the loader's «missing price» report without a second
 * list to keep in step.
 */
export const ENGINE_CATALOG_KEYS: readonly string[] = [
  ...new Set([...Object.keys(KEY_TO_ENGINE), ...Object.values(OFFSET_KEY_BY_COLORS)]),
];

const OFFSET_NAME_BY_COLORS: Record<number, string> = {
  1: 'Offset 1 Color', 2: 'Offset 2 Colores', 3: 'Offset 4 Colores',
  4: 'Offset 4 Colores', 5: 'Offset 4 Colores',
};

// OT substrate_type → catalog/inventory name keyword.
const SUBSTRATE_KEYWORD: Record<string, string> = {
  couche: 'couch', cauche: 'couch', bond: 'bond', cartulina: 'cartulina',
  kraft: 'kraft', adhesivo: 'adhesiv',
};

function grammageOf(name: string): number | null {
  const m = name.match(/(\d{2,4})\s*(?:grs|gsm|g)?/i);
  return m ? parseInt(m[1], 10) : null;
}

/** Best material cost (real weighted when lots exist, else catalog) for a substrate spec. */
function resolveSubstrateCost(
  keyword: string | undefined,
  grammage: number,
  catalog: CostCenterItem[],
  materialCost?: MaterialCost[]
): number | undefined {
  if (!keyword) return undefined;
  const closest = <T extends { name: string }>(rows: T[]): T | undefined => {
    const matches = rows.filter((r) => r.name.toLowerCase().includes(keyword));
    if (matches.length === 0) return undefined;
    return matches.sort((a, b) =>
      Math.abs((grammageOf(a.name) ?? 1e9) - grammage) - Math.abs((grammageOf(b.name) ?? 1e9) - grammage)
    )[0];
  };

  // El costo real manda sobre el catálogo — pero sólo si es creíble.
  //
  // Antes esta preferencia era incondicional, y con lotes cargados en otra
  // escala hacía que el motor eligiera SIEMPRE el número equivocado: cartulina
  // a $3,20 el kilo en vez de $2.800, una subestimación de 875 veces en la
  // partida más grande de una imprenta. Y como los lotes conviven en kg, resma
  // y unidad sin conversión, un precio por resma cobrado como kilo erraba once
  // veces al otro lado.
  const real = closest((materialCost ?? []).filter((m) => m.lot_count > 0));
  const cat = closest(catalog.filter((c) => c.category === 'papel' && c.is_active));

  const choice = chooseMaterialPrice(
    real
      ? {
          value: Number(real.weighted_cost),
          unit: real.unit,
          // Con la geometría, una resma se traduce a kilos en vez de perderse.
          sheet:
            real.sheet_width_cm && real.sheet_height_cm && real.grammage_gsm
              ? {
                  widthCm: Number(real.sheet_width_cm),
                  heightCm: Number(real.sheet_height_cm),
                  gsm: Number(real.grammage_gsm),
                  sheetsPerPackage: real.sheets_per_package ?? undefined,
                }
              : null,
        }
      : null,
    // El catálogo de papel se cotiza por kilo; no trae columna de unidad.
    cat ? { value: cat.unit_cost, unit: 'kg' } : null,
    'kg',
  );

  return choice.value ?? undefined;
}

/**
 * Build the engine cost overrides for a spec. Only sets keys it can resolve;
 * everything else falls back to the engine's DEFAULT_COSTS.
 */
export function resolveCostOverrides(
  catalog: CostCenterItem[],
  spec: CostSpec,
  materialCost?: MaterialCost[]
): CostOverrides {
  const active = catalog.filter((c) => c.is_active);
  const byKey = new Map(active.filter((c) => c.catalog_key).map((c) => [c.catalog_key as string, c.unit_cost]));
  const byName = new Map(active.map((c) => [c.name, c.unit_cost]));
  const out: CostOverrides = {};

  // Stable keys first; legacy names fill anything still unset.
  for (const [key, engineKey] of Object.entries(KEY_TO_ENGINE)) {
    const v = byKey.get(key);
    if (v != null) out[engineKey] = v;
  }
  for (const [name, engineKey] of Object.entries(NAME_TO_KEY)) {
    if (out[engineKey] == null) {
      const v = byName.get(name);
      if (v != null) out[engineKey] = v;
    }
  }

  // Offset press rate by colour count (max of front/back), key → name.
  const colors = Math.max(COLOR_COUNT[spec.color_front] ?? 0, COLOR_COUNT[spec.color_back] ?? 0);
  const offsetRate = byKey.get(OFFSET_KEY_BY_COLORS[colors] ?? '') ?? byName.get(OFFSET_NAME_BY_COLORS[colors] ?? '');
  if (offsetRate != null) out.offset_print_per_hour = offsetRate;

  // Plates: key → category fallback.
  if (out.plate_per_unit == null) {
    const plate = active.find((c) => c.category === 'planchas');
    if (plate) out.plate_per_unit = plate.unit_cost;
  }

  // Ink: key → legacy name.
  if (out.ink_per_kg == null) {
    const ink = byName.get('Tinta Offset CMYK');
    if (ink != null) out.ink_per_kg = ink;
  }

  // Overhead: key → first overhead-category row (unit_cost stores the %).
  if (out.overhead_pct == null) {
    const oh = active.find((c) => c.category === 'overhead');
    if (oh) out.overhead_pct = oh.unit_cost;
  }

  // Substrate — real purchase-weighted cost when available, else catalog papel.
  const substrateCost = resolveSubstrateCost(
    SUBSTRATE_KEYWORD[spec.substrate_type],
    spec.grammage_gsm,
    active,
    materialCost
  );
  if (substrateCost != null) out.substrate_per_kg = substrateCost;

  return out;
}

/* ─── La tarifa de una etapa ───────────────────────────────────────────────
 *
 * El hilo dorado tenía cuatro precios para una hora de prensa (presupuesto por
 * defecto 25.000, inferencia de WhatsApp 55.000, catálogo 85.000, y el costo
 * derivado de la máquina) — auditoría 2026-11-05, C-1. El estimado y el real se
 * valorizaban con tarjetas distintas, así que la variación entre ellos medía la
 * diferencia de tarifas y no la del trabajo.
 *
 * Ahora la hora de una etapa sale de ACÁ, de la misma resolución con la que se
 * cotiza (`resolveCostOverrides`). Es costeo estándar: el real valoriza las
 * horas REALES a la tarifa con la que se cotizó, y la variación queda limpia —
 * horas de más o de menos. Lo que la máquina cuesta de verdad contra el
 * catálogo es otra pregunta, y ya tiene su pantalla (Equipos → Economía,
 * `compareToCatalog`).
 *
 * Sólo las etapas de MÁQUINA tienen tarifa por hora. El operario no está acá:
 * su costo real viene de los turnos (labor-from-shifts), y sumarlo también acá
 * lo contaría dos veces. Digital se cobra por click, no por hora; taller,
 * revisión y despacho son mano de obra.
 */

const STAGE_ENGINE_KEY: Partial<Record<string, { key: keyof CostOverrides; label: string }>> = {
  offset_printing:      { key: 'offset_print_per_hour', label: 'Impresión offset' },
  guillotine_first_cut: { key: 'cut_per_hour',          label: 'Primer corte' },
  guillotine_final_cut: { key: 'cut_per_hour',          label: 'Corte final' },
  die_cutting:          { key: 'troquelado_per_hour',   label: 'Troquelado' },
};

export interface StageRate {
  /** CLP por hora de máquina. */
  rate: number;
  label: string;
  /** `catalogo` = resuelta del catálogo como una cotización; `supuesto` = el defecto del motor. */
  source: 'catalogo' | 'supuesto';
}

/**
 * La tarifa por hora de máquina de una etapa del tablero, o null si la etapa
 * no se cobra por hora de máquina.
 *
 * @param fallback los defectos del motor (`DEFAULT_COSTS`), inyectados para
 *   que este módulo no importe valores de `ot-calculations` (sólo su tipo).
 */
export function stageMachineRate(
  stage: string,
  spec: CostSpec,
  catalog: CostCenterItem[],
  fallback: Required<Pick<CostOverrides, 'offset_print_per_hour' | 'cut_per_hour' | 'troquelado_per_hour'>>,
): StageRate | null {
  const def = STAGE_ENGINE_KEY[stage];
  if (!def) return null;
  const resolved = resolveCostOverrides(catalog, spec)[def.key];
  if (typeof resolved === 'number' && resolved > 0) return { rate: resolved, label: def.label, source: 'catalogo' };
  const assumed = fallback[def.key as keyof typeof fallback];
  return assumed > 0 ? { rate: assumed, label: def.label, source: 'supuesto' } : null;
}

/* ─── La tarifa de una máquina ─────────────────────────────────────────────
 *
 * Equipos → Economía compara lo que una máquina cuesta de verdad contra lo que
 * se cobra por su hora. Buscaba esa tarifa por su cuenta, con tres claves de
 * catálogo de las que sólo existía `operador_prensa` — el sueldo del operario,
 * $8.500/h — y la aplicaba a TODAS las máquinas, guillotinas incluidas. La
 * comparación salía contra un sueldo (auditoría 2026-11-13).
 *
 * La hora de una máquina es la hora de la etapa que esa máquina hace, y esa ya
 * tiene un solo dueño: `stageMachineRate`. Esto sólo traduce tipo de máquina →
 * etapa, para que la pantalla compare contra el mismo número que el libro
 * carga cuando se cierra una pasada.
 *
 * Los tipos que no están acá (dobladora, laminadora, taller, despacho) no se
 * cargan por hora de máquina en el libro: devolver un número para ellos sería
 * inventar una tarifa que nadie cobra.
 */
const MACHINE_TYPE_STAGE: Partial<Record<string, string>> = {
  offset_printer: 'offset_printing',
  guillotine: 'guillotine_final_cut',
  die_cutter: 'die_cutting',
};

/** Colores de la prensa → el modo de color con que se elige su tarifa offset. */
function colorModeFor(colors: number | null | undefined): string {
  const n = Number(colors);
  if (n === 1) return '1_color';
  if (n === 2) return '2_color';
  // 3 o más, o sin dato: la tarifa de cuatricromía, que es la que más se cotiza.
  return 'cmyk';
}

/**
 * La tarifa por hora que el libro carga por una máquina de este tipo, o null
 * si ese tipo no se cobra por hora de máquina.
 */
export function machineHourRate(
  machine: { type: string; colors?: number | null },
  catalog: CostCenterItem[],
  fallback: Required<Pick<CostOverrides, 'offset_print_per_hour' | 'cut_per_hour' | 'troquelado_per_hour'>>,
): StageRate | null {
  const stage = MACHINE_TYPE_STAGE[machine.type];
  if (!stage) return null;
  const spec: CostSpec = {
    color_front: colorModeFor(machine.colors),
    color_back: 'sin_impresion',
    substrate_type: '',
    grammage_gsm: 0,
  };
  return stageMachineRate(stage, spec, catalog, fallback);
}
