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
	/** El proveedor sale del lote: un papel es un ítem, venga de quien venga. */
	lot_id?: string | null;
	tx_type: string;
	quantity: number | string;
	unit_cost?: number | string | null;
	reference_code?: string | null;
	created_at: string;
}

/**
 * El importador de Excel registra el saldo inicial como una `purchase` con
 * referencia `IMPORT-<sku>`. No es una compra: contarla inflaría «comprado» en
 * el período del conteo de apertura.
 */
export const OPENING_REF_PREFIX = 'IMPORT-';

export function isOpeningBalance(tx: Pick<ReportTx, 'tx_type' | 'reference_code'>): boolean {
	return tx.tx_type === 'purchase' && !!tx.reference_code?.startsWith(OPENING_REF_PREFIX);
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
	/** Saldo inicial importado en el período: no es compra. */
	opening: number;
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
				opening: 0,
				used: 0,
				adjustments: 0,
				net: 0,
			};
			acc.set(g.key, row);
		}
		const qty = Math.abs(num(tx.quantity));
		if (isOpeningBalance(tx)) {
			row.opening += qty;
		} else if (tx.tx_type === 'purchase') {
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
	/** Bajo este stock hay que pedir: uso durante la entrega + seguridad. */
	reorderPoint: number;
	/** Stock al que se llega cuando se pide. */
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
			reorderPoint: 0,
			target: 0,
			suggestedOrder: 0,
		};
	}

	// Punto de pedido y nivel objetivo (política s, S): se pide SOLO cuando el
	// stock no alcanza para cubrir la entrega con su margen, y entonces se pide
	// lo necesario para cubrir entrega + revisión. Sin esta regla, un papel con
	// ocho semanas de stock podía «pedir» solo por tener uso irregular.
	const min = input.minStock ?? 0;
	const horizon = lead + review;
	const safetyStock = z * stdev * Math.sqrt(horizon);
	const reorderPoint = Math.max(avg * lead + z * stdev * Math.sqrt(Math.max(lead, 1)), min);
	const target = Math.max(avg * horizon + safetyStock, min);
	const mustOrder = input.stock <= reorderPoint;
	return {
		insufficientHistory: false,
		weeksOfHistory: n,
		avgWeekly: avg,
		stdevWeekly: stdev,
		coverageWeeks,
		safetyStock,
		reorderPoint,
		target,
		suggestedOrder: mustOrder ? Math.max(0, Math.ceil(target - input.stock)) : 0,
	};
}

/** Semanas completas (lunes a domingo) dentro de [from, to]. */
export function completeWeeks(from: string, to: string): string[] {
	return weeksBetween(from, to).filter((w) => {
		const sunday = new Date(`${w}T00:00:00Z`);
		sunday.setUTCDate(sunday.getUTCDate() + 6);
		return w >= from && sunday.toISOString().slice(0, 10) <= to;
	});
}

export interface ReportLot {
	id?: string;
	item_id: string;
	quantity_available: number | string;
	supplier_name?: string | null;
}

/** Lo mismo que la fila, repartido por el proveedor de cada lote. */
export interface SupplierFlow {
	supplier: string;
	bought: number;
	boughtCost: number;
	boughtWithoutCost: number;
	opening: number;
	used: number;
	stock: number;
}

export const NO_SUPPLIER = 'Sin proveedor';

export interface PurchaseReportRow extends ConsumedVsBought {
	stock: number;
	minStock: number;
	reorder: ReorderSuggestion;
	suppliers: SupplierFlow[];
}

export interface PurchaseReport {
	from: string;
	to: string;
	groupBy: GroupBy;
	/** Semanas completas usadas para el promedio y la sugerencia. */
	weeks: string[];
	leadTimeWeeks: number;
	reviewWeeks: number;
	rows: PurchaseReportRow[];
}

/**
 * El reporte completo: comprado vs usado en el período, stock de hoy y la
 * sugerencia de pedido calculada sobre las semanas COMPLETAS del período (una
 * semana a medias bajaría el promedio). Incluye los grupos con stock aunque no
 * hayan tenido movimiento: papel quieto también es información.
 */
export function purchaseReport(input: {
	txs: ReportTx[];
	items: PaperItem[];
	lots: ReportLot[];
	from: string;
	to: string;
	groupBy: GroupBy;
	leadTimeWeeks?: number;
	reviewWeeks?: number;
}): PurchaseReport {
	const { items, from, to, groupBy } = input;
	const leadTimeWeeks = input.leadTimeWeeks ?? 2;
	const reviewWeeks = input.reviewWeeks ?? 1;
	const byId = new Map(items.map((i) => [i.id, i]));
	const weeks = completeWeeks(from, to);

	const suppliers = supplierFlows(input.txs, input.lots, byId, { from, to, groupBy });
	const flows = new Map(consumedVsBought(input.txs, items, { from, to, groupBy }).map((r) => [r.key, r]));
	const usage = new Map(
		weekly(input.txs, items, weeks, groupBy).map((r) => [r.key, r.weeks.map((w) => w.used)]),
	);

	const stock = new Map<string, number>();
	for (const lot of input.lots) {
		const g = groupOf(byId.get(lot.item_id), lot.item_id, groupBy);
		stock.set(g.key, (stock.get(g.key) ?? 0) + num(lot.quantity_available));
	}
	const minStock = new Map<string, number>();
	const labels = new Map<string, { label: string; unit: string | null }>();
	for (const item of items) {
		const g = groupOf(item, item.id, groupBy);
		minStock.set(g.key, (minStock.get(g.key) ?? 0) + num(item.min_stock));
		if (!labels.has(g.key)) labels.set(g.key, { label: g.label, unit: item.unit ?? null });
	}

	const keys = new Set([...flows.keys(), ...[...stock.entries()].filter(([, q]) => q > 0).map(([k]) => k)]);
	const rows: PurchaseReportRow[] = [...keys].map((key) => {
		const flow = flows.get(key) ?? {
			key,
			label: labels.get(key)?.label ?? key,
			unit: labels.get(key)?.unit ?? null,
			bought: 0,
			boughtCost: 0,
			boughtWithoutCost: 0,
			opening: 0,
			used: 0,
			adjustments: 0,
			net: 0,
		};
		const s = stock.get(key) ?? 0;
		const min = minStock.get(key) ?? 0;
		return {
			...flow,
			stock: s,
			minStock: min,
			suppliers: suppliers.get(key) ?? [],
			reorder: reorderSuggestion({
				stock: s,
				weeklyUsed: usage.get(key) ?? weeks.map(() => 0),
				leadTimeWeeks,
				reviewWeeks,
				minStock: min,
			}),
		};
	});

	rows.sort((a, b) => b.used - a.used || a.label.localeCompare(b.label));
	return { from, to, groupBy, weeks, leadTimeWeeks, reviewWeeks, rows };
}

/**
 * Reparte cada fila por proveedor. `lots` tiene que traer también los lotes
 * agotados: si no, lo ya gastado de un proveedor aparecería «sin proveedor».
 */
function supplierFlows(
	txs: ReportTx[],
	lots: ReportLot[],
	byId: Map<string, PaperItem>,
	opts: { from: string; to: string; groupBy: GroupBy },
): Map<string, SupplierFlow[]> {
	const nameOf = (l?: ReportLot) => l?.supplier_name?.trim() || NO_SUPPLIER;
	const lotById = new Map(lots.filter((l) => l.id).map((l) => [l.id!, l]));
	const acc = new Map<string, Map<string, SupplierFlow>>();
	const slot = (itemId: string, supplier: string): SupplierFlow => {
		const { key } = groupOf(byId.get(itemId), itemId, opts.groupBy);
		const group = acc.get(key) ?? new Map<string, SupplierFlow>();
		acc.set(key, group);
		const row = group.get(supplier) ?? {
			supplier,
			bought: 0,
			boughtCost: 0,
			boughtWithoutCost: 0,
			opening: 0,
			used: 0,
			stock: 0,
		};
		group.set(supplier, row);
		return row;
	};

	for (const lot of lots) {
		const q = num(lot.quantity_available);
		if (q > 0) slot(lot.item_id, nameOf(lot)).stock += q;
	}

	// Una sola regla de qué es compra y qué es uso: la de consumedVsBought.
	const bySupplier = new Map<string, ReportTx[]>();
	for (const tx of txs) {
		const name = nameOf(tx.lot_id ? lotById.get(tx.lot_id) : undefined);
		const list = bySupplier.get(name);
		if (list) list.push(tx);
		else bySupplier.set(name, [tx]);
	}
	const items = [...byId.values()];
	for (const [supplier, own] of bySupplier) {
		for (const f of consumedVsBought(own, items, opts)) {
			if (!f.bought && !f.opening && !f.used) continue;
			const group = acc.get(f.key) ?? new Map<string, SupplierFlow>();
			acc.set(f.key, group);
			group.set(supplier, {
				supplier,
				bought: f.bought,
				boughtCost: f.boughtCost,
				boughtWithoutCost: f.boughtWithoutCost,
				opening: f.opening,
				used: f.used,
				stock: group.get(supplier)?.stock ?? 0,
			});
		}
	}

	return new Map(
		[...acc].map(([key, group]) => [
			key,
			[...group.values()].sort((a, b) => b.bought - a.bought || b.stock - a.stock || a.supplier.localeCompare(b.supplier)),
		]),
	);
}

/** Hoja «Por proveedor» de la planilla. */
export function supplierSheetRows(report: PurchaseReport): (string | number | null)[][] {
	return [
		['Papel', 'Unidad', 'Proveedor', 'Comprado', 'Costo comprado (CLP)', 'Comprado sin costo', 'Saldo inicial importado', 'Usado', 'Stock hoy'],
		...report.rows.flatMap((r) =>
			r.suppliers.map((s) => [
				r.label,
				r.unit,
				s.supplier,
				s.bought,
				Math.round(s.boughtCost),
				s.boughtWithoutCost,
				s.opening,
				s.used,
				s.stock,
			]),
		),
	];
}

/** Uso por semana sobre una lista fija de semanas. */
function weekly(txs: ReportTx[], items: PaperItem[], weeks: string[], groupBy: GroupBy): WeeklyUsage[] {
	if (weeks.length === 0) return [];
	const lastSunday = new Date(`${weeks[weeks.length - 1]}T00:00:00Z`);
	lastSunday.setUTCDate(lastSunday.getUTCDate() + 6);
	return weeklyUsage(txs, items, { from: weeks[0], to: lastSunday.toISOString().slice(0, 10), groupBy });
}

const round = (n: number, d = 1) => Math.round(n * 10 ** d) / 10 ** d;

/** Filas para la planilla Excel: encabezados en español, números sin formato. */
export function reportSheetRows(report: PurchaseReport): (string | number | null)[][] {
	const header = [
		'Papel',
		'Unidad',
		'Comprado',
		'Costo comprado (CLP)',
		'Comprado sin costo',
		'Saldo inicial importado',
		'Usado',
		'Comprado − usado',
		'Ajustes',
		'Stock hoy',
		'Stock mínimo',
		'Uso promedio por semana',
		'Cobertura (semanas)',
		'Punto de pedido',
		'Sugerido pedir',
		'Nota',
	];
	const body = report.rows.map((r) => [
		r.label,
		r.unit,
		r.bought,
		Math.round(r.boughtCost),
		r.boughtWithoutCost,
		r.opening,
		r.used,
		r.net,
		r.adjustments,
		r.stock,
		r.minStock,
		round(r.reorder.avgWeekly),
		r.reorder.coverageWeeks == null ? null : round(r.reorder.coverageWeeks),
		r.reorder.insufficientHistory ? null : Math.ceil(r.reorder.reorderPoint),
		r.reorder.insufficientHistory ? null : r.reorder.suggestedOrder,
		r.reorder.insufficientHistory
			? `Menos de ${MIN_HISTORY_WEEKS} semanas de historia: sin sugerencia`
			: r.reorder.avgWeekly === 0
				? 'Sin uso en el período'
				: '',
	]);
	const basis = [
		[`Período ${report.from} a ${report.to}`],
		[
			`${report.weeks.length} semanas completas · entrega ${report.leadTimeWeeks} semanas + revisión ${report.reviewWeeks} · agrupado por ${report.groupBy === 'paper' ? 'papel' : 'ítem'}`,
		],
		[],
	];
	return [...basis, header, ...body];
}
