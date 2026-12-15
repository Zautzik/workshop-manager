/**
 * Reportes de compras: cálculos puros sobre movimientos de bodega.
 *
 * - `consumedVsBought`: cuánto se compró y cuánto se usó en un período, por
 *   ítem o por papel (sumando proveedores, con la misma clave que «Por papel»).
 * - `weeklyUsage`: uso por semana (lunes a domingo, hora de Chile), con ceros
 *   en las semanas sin movimiento: una semana sin uso también es dato.
 * - `reorderSuggestion`: semanas de cobertura y cuánto pedir, con la base del
 *   cálculo a la vista para que se pueda revisar.
 *
 * Uso = `isUsage` (consumo contra OT de la app + retiro para OT externa) menos
 * devoluciones a bodega. Los ajustes NO son uso ni compra: van aparte.
 */
import { isUsage } from '@/lib/stock-usage';
import { paperKey, type PaperItem } from '@/lib/paper-stock';

export interface ReportTx {
	item_id: string;
	tx_type: string;
	quantity: number | string;
	unit_cost?: number | string | null;
	created_at: string;
}

export type GroupBy = 'item' | 'paper';

export const TIME_ZONE = 'America/Santiago';

/** Semanas mínimas de historia antes de sugerir una compra. */
export const MIN_HISTORY_WEEKS = 6;

const num = (v: number | string | null | undefined): number => {
	const n = typeof v === 'string' ? Number(v) : (v ?? 0);
	return Number.isFinite(n) ? n : 0;
};

function groupOf(item: PaperItem | undefined, itemId: string, by: GroupBy): { key: string; label: string } {
	if (!item) return { key: `item:${itemId}`, label: itemId };
	if (by === 'item') return { key: `item:${item.id}`, label: item.name };
	return paperKey(item);
}

/** Fecha local (Chile) de un timestamp, como YYYY-MM-DD. */
export function localDate(iso: string, timeZone = TIME_ZONE): string {
	return new Intl.DateTimeFormat('en-CA', {
		timeZone,
		year: 'numeric',
		month: '2-digit',
		day: '2-digit',
	}).format(new Date(iso));
}

/** Lunes de la semana de una fecha YYYY-MM-DD. */
export function weekStart(date: string): string {
	const d = new Date(`${date}T00:00:00Z`);
	const dow = (d.getUTCDay() + 6) % 7; // lunes = 0
	d.setUTCDate(d.getUTCDate() - dow);
	return d.toISOString().slice(0, 10);
}

function inRange(tx: ReportTx, from: string, to: string): boolean {
	const day = localDate(tx.created_at);
	return day >= from && day <= to;
}

export interface ConsumedVsBought {
	key: string;
	label: string;
	unit: string | null;
	bought: number;
	/** Costo de lo comprado; solo líneas con costo conocido. */
	boughtCost: number;
	/** Cantidad comprada sin costo registrado (no entra en boughtCost). */
	boughtWithoutCost: number;
	used: number;
	/** Ajustes netos (entradas − salidas): diferencias de conteo, no uso. */
	adjustments: number;
	/** Comprado − usado. Positivo: se compró más de lo que se usó. */
	net: number;
}

/**
 * Comprado vs usado entre `from` y `to` (fechas locales YYYY-MM-DD, ambas
 * incluidas). Devuelve solo los grupos con algún movimiento, ordenados por uso.
 */
export function consumedVsBought(
	txs: ReportTx[],
	items: PaperItem[],
	opts: { from: string; to: string; groupBy: GroupBy },
): ConsumedVsBought[] {
	const byId = new Map(items.map((i) => [i.id, i]));
	const acc = new Map<string, ConsumedVsBought>();

	for (const tx of txs) {
		if (!inRange(tx, opts.from, opts.to)) continue;
		const item = byId.get(tx.item_id);
		const g = groupOf(item, tx.item_id, opts.groupBy);
		let row = acc.get(g.key);
		if (!row) {
			row = {
				key: g.key,
				label: g.label,
				unit: item?.unit ?? null,
				bought: 0,
				boughtCost: 0,
				boughtWithoutCost: 0,
				used: 0,
				adjustments: 0,
				net: 0,
			};
			acc.set(g.key, row);
		}
		const qty = Math.abs(num(tx.quantity));
		if (tx.tx_type === 'purchase') {
			row.bought += qty;
			if (tx.unit_cost == null || tx.unit_cost === '') row.boughtWithoutCost += qty;
			else row.boughtCost += qty * num(tx.unit_cost);
		} else if (isUsage(tx.tx_type)) {
			row.used += qty;
		} else if (tx.tx_type === 'return_to_stock') {
			row.used -= qty;
		} else if (tx.tx_type === 'adjustment_in') {
			row.adjustments += qty;
		} else if (tx.tx_type === 'adjustment_out') {
			row.adjustments -= qty;
		}
	}

	return [...acc.values()]
		.map((r) => ({ ...r, net: r.bought - r.used }))
		.sort((a, b) => b.used - a.used || a.label.localeCompare(b.label));
}

export interface WeeklyUsage {
	key: string;
	label: string;
	/** Lunes de cada semana, en orden, con su uso (0 si no hubo). */
	weeks: { week: string; used: number }[];
}

/** Lunes desde la semana de `from` hasta la de `to`, ambas incluidas. */
export function weeksBetween(from: string, to: string): string[] {
	const out: string[] = [];
	const d = new Date(`${weekStart(from)}T00:00:00Z`);
	const end = weekStart(to);
	while (d.toISOString().slice(0, 10) <= end) {
		out.push(d.toISOString().slice(0, 10));
		d.setUTCDate(d.getUTCDate() + 7);
	}
	return out;
}

export function weeklyUsage(
	txs: ReportTx[],
	items: PaperItem[],
	opts: { from: string; to: string; groupBy: GroupBy },
): WeeklyUsage[] {
	const byId = new Map(items.map((i) => [i.id, i]));
	const weeks = weeksBetween(opts.from, opts.to);
	const acc = new Map<string, { label: string; used: Map<string, number> }>();

	for (const tx of txs) {
		const sign = isUsage(tx.tx_type) ? 1 : tx.tx_type === 'return_to_stock' ? -1 : 0;
		if (sign === 0 || !inRange(tx, opts.from, opts.to)) continue;
		const g = groupOf(byId.get(tx.item_id), tx.item_id, opts.groupBy);
		let row = acc.get(g.key);
		if (!row) {
			row = { label: g.label, used: new Map() };
			acc.set(g.key, row);
		}
		const w = weekStart(localDate(tx.created_at));
		row.used.set(w, (row.used.get(w) ?? 0) + sign * Math.abs(num(tx.quantity)));
	}

	return [...acc.entries()].map(([key, r]) => ({
		key,
		label: r.label,
		weeks: weeks.map((week) => ({ week, used: r.used.get(week) ?? 0 })),
	}));
}

export interface ReorderInput {
	stock: number;
	/** Uso por semana, semanas completas, la más antigua primero. */
	weeklyUsed: number[];
	/** Semanas desde que se pide hasta que llega. */
	leadTimeWeeks?: number;
	/** Cada cuántas semanas se revisa y se pide. */
	reviewWeeks?: number;
	/** Nivel de servicio: 1.65 ≈ no quedarse sin stock en 95% de los ciclos. */
	z?: number;
	minStock?: number | null;
}

export interface ReorderSuggestion {
	/** No hay semanas suficientes para sugerir: no se adivina. */
	insufficientHistory: boolean;
	weeksOfHistory: number;
	avgWeekly: number;
	stdevWeekly: number;
	/** Semanas que alcanza el stock al ritmo promedio; null si no hay uso. */
	coverageWeeks: number | null;
	safetyStock: number;
	/** Stock al que conviene llegar al pedir. */
	target: number;
	/** Cuánto pedir hoy (0 si alcanza). */
	suggestedOrder: number;
}

export function reorderSuggestion(input: ReorderInput): ReorderSuggestion {
	const lead = input.leadTimeWeeks ?? 2;
	const review = input.reviewWeeks ?? 1;
	const z = input.z ?? 1.65;
	const n = input.weeklyUsed.length;
	const avg = n ? input.weeklyUsed.reduce((s, v) => s + v, 0) / n : 0;
	const variance =
		n > 1 ? input.weeklyUsed.reduce((s, v) => s + (v - avg) ** 2, 0) / (n - 1) : 0;
	const stdev = Math.sqrt(variance);
	const coverageWeeks = avg > 0 ? input.stock / avg : null;

	if (n < MIN_HISTORY_WEEKS) {
		return {
			insufficientHistory: true,
			weeksOfHistory: n,
			avgWeekly: avg,
			stdevWeekly: stdev,
			coverageWeeks,
			safetyStock: 0,
			target: 0,
			suggestedOrder: 0,
		};
	}

	const horizon = lead + review;
	const safetyStock = z * stdev * Math.sqrt(horizon);
	const target = Math.max(avg * horizon + safetyStock, input.minStock ?? 0);
	return {
		insufficientHistory: false,
		weeksOfHistory: n,
		avgWeekly: avg,
		stdevWeekly: stdev,
		coverageWeeks,
		safetyStock,
		target,
		suggestedOrder: Math.max(0, Math.ceil(target - input.stock)),
	};
}
