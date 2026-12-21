import { describe, expect, it } from 'vitest';
import {
	completeWeeks,
	consumedVsBought,
	purchaseReport,
	reportSheetRows,
	supplierSheetRows,
	localDate,
	reorderSuggestion,
	weekStart,
	weeklyUsage,
	weeksBetween,
	type ReportTx,
} from '@/lib/purchase-reports';
import type { PaperItem } from '@/lib/paper-stock';

const items: PaperItem[] = [
	{ id: 'a', name: 'Couché 130 g 72×102 – Prov A', unit: 'pliego', grammage_gsm: 130, sheet_width_cm: 72, sheet_height_cm: 102 },
	{ id: 'b', name: 'Couché 130 g 102×72 – Prov B', unit: 'pliego', grammage_gsm: 130, sheet_width_cm: 102, sheet_height_cm: 72 },
	{ id: 'c', name: 'Bond 80 g', unit: 'kg', grammage_gsm: 80, sheet_width_cm: 70, sheet_height_cm: 100 },
];

const tx = (item_id: string, tx_type: string, quantity: number, created_at: string, unit_cost: number | null = null): ReportTx => ({
	item_id,
	tx_type,
	quantity,
	unit_cost,
	created_at,
});

describe('fechas en hora de Chile', () => {
	it('un movimiento a las 01:00 UTC cae el día anterior en Chile', () => {
		// 2026-12-01 01:00 UTC = 2026-11-30 22:00 en Santiago (UTC−3 en verano)
		expect(localDate('2026-12-01T01:00:00Z')).toBe('2026-11-30');
	});

	it('la semana empieza el lunes', () => {
		expect(weekStart('2026-12-13')).toBe('2026-12-07'); // domingo
		expect(weekStart('2026-12-14')).toBe('2026-12-14'); // lunes
		expect(weeksBetween('2026-12-02', '2026-12-15')).toEqual(['2026-11-30', '2026-12-07', '2026-12-14']);
	});
});

describe('consumedVsBought', () => {
	const txs = [
		tx('a', 'purchase', 1000, '2026-07-10T15:00:00Z', 80),
		tx('b', 'purchase', 500, '2026-08-10T15:00:00Z', null),
		tx('a', 'consumption', 300, '2026-09-01T15:00:00Z'),
		tx('b', 'issue_external_ot', 400, '2026-10-01T15:00:00Z'),
		tx('a', 'return_to_stock', 50, '2026-10-02T15:00:00Z'),
		tx('a', 'adjustment_out', 20, '2026-11-01T15:00:00Z'),
		tx('c', 'consumption', 99, '2026-01-01T15:00:00Z'), // fuera del período
	];

	it('por papel suma los dos proveedores (y el formato girado) en una fila', () => {
		const [row, ...rest] = consumedVsBought(txs, items, { from: '2026-06-15', to: '2026-12-15', groupBy: 'paper' });
		expect(rest).toHaveLength(0);
		expect(row.bought).toBe(1500);
		expect(row.boughtCost).toBe(80_000);
		expect(row.boughtWithoutCost).toBe(500);
		expect(row.used).toBe(650); // 300 + 400 − 50 devueltos
		expect(row.adjustments).toBe(-20); // el ajuste no es uso
		expect(row.net).toBe(850);
	});

	it('por ítem separa cada proveedor', () => {
		const rows = consumedVsBought(txs, items, { from: '2026-06-15', to: '2026-12-15', groupBy: 'item' });
		const a = rows.find((r) => r.key === 'item:a')!;
		const b = rows.find((r) => r.key === 'item:b')!;
		expect([a.bought, a.used]).toEqual([1000, 250]);
		expect([b.bought, b.used]).toEqual([500, 400]);
		expect(rows[0].key).toBe('item:b'); // ordenado por uso
	});
});

describe('weeklyUsage', () => {
	it('incluye las semanas sin uso como 0 y descuenta devoluciones', () => {
		const txs = [
			tx('c', 'consumption', 10, '2026-11-30T15:00:00Z'),
			tx('c', 'consumption', 5, '2026-12-02T15:00:00Z'),
			tx('c', 'return_to_stock', 3, '2026-12-03T15:00:00Z'),
			tx('c', 'purchase', 999, '2026-12-08T15:00:00Z'), // compra: no es uso
			tx('c', 'consumption', 7, '2026-12-15T15:00:00Z'),
		];
		const [row] = weeklyUsage(txs, items, { from: '2026-11-30', to: '2026-12-15', groupBy: 'item' });
		expect(row.weeks).toEqual([
			{ week: '2026-11-30', used: 12 },
			{ week: '2026-12-07', used: 0 },
			{ week: '2026-12-14', used: 7 },
		]);
	});
});

describe('reorderSuggestion', () => {
	it('con menos de 6 semanas no sugiere: no adivina', () => {
		const r = reorderSuggestion({ stock: 100, weeklyUsed: [50, 50, 50] });
		expect(r.insufficientHistory).toBe(true);
		expect(r.suggestedOrder).toBe(0);
		expect(r.coverageWeeks).toBe(2);
	});

	it('uso parejo: pide hasta cubrir entrega + revisión, sin stock de seguridad', () => {
		const r = reorderSuggestion({ stock: 100, weeklyUsed: [100, 100, 100, 100, 100, 100] });
		expect(r.insufficientHistory).toBe(false);
		expect(r.safetyStock).toBe(0);
		expect(r.target).toBe(300); // 100/semana × (2 entrega + 1 revisión)
		expect(r.suggestedOrder).toBe(200);
		expect(r.coverageWeeks).toBe(1);
	});

	it('uso irregular agrega stock de seguridad', () => {
		const r = reorderSuggestion({ stock: 0, weeklyUsed: [0, 200, 0, 200, 0, 200] });
		expect(r.avgWeekly).toBe(100);
		expect(r.safetyStock).toBeGreaterThan(0);
		expect(r.suggestedOrder).toBe(Math.ceil(300 + r.safetyStock));
	});

	it('nunca sugiere quedar bajo el mínimo, ni pedir si alcanza', () => {
		expect(reorderSuggestion({ stock: 0, weeklyUsed: [1, 1, 1, 1, 1, 1], minStock: 500 }).suggestedOrder).toBe(500);
		expect(reorderSuggestion({ stock: 10_000, weeklyUsed: [100, 100, 100, 100, 100, 100] }).suggestedOrder).toBe(0);
	});

	it('sin uso no hay cobertura que calcular', () => {
		expect(reorderSuggestion({ stock: 10, weeklyUsed: [0, 0, 0, 0, 0, 0] }).coverageWeeks).toBeNull();
	});
});

describe("purchaseReport", () => {
	it("solo usa semanas completas del período", () => {
		// miércoles 2026-12-02 a martes 2026-12-22: completas solo las del 7 y del 14
		expect(completeWeeks("2026-12-02", "2026-12-22")).toEqual(["2026-12-07", "2026-12-14"]);
	});

	it("junta flujo, stock y sugerencia; incluye papel quieto con stock", () => {
		const week = (d: string) => `${d}T15:00:00Z`;
		const txs = [
			// 6 semanas completas de uso parejo de couché (100 por semana), lunes 2026-11-02 en adelante
			...["2026-11-02", "2026-11-09", "2026-11-16", "2026-11-23", "2026-11-30", "2026-12-07"].map((d) =>
				tx("a", "issue_external_ot", 100, week(d)),
			),
			tx("a", "purchase", 400, week("2026-11-03"), 80),
			// semana en curso (no completa): no entra en el promedio
			tx("a", "consumption", 999, week("2026-12-15")),
		];
		const lots = [
			{ item_id: "a", quantity_available: 50 },
			{ item_id: "b", quantity_available: 100 },
			{ item_id: "c", quantity_available: 30 },
		];
		const r = purchaseReport({ txs, items, lots, from: "2026-11-02", to: "2026-12-16", groupBy: "paper" });
		expect(r.weeks).toHaveLength(6);
		const couche = r.rows[0];
		expect(couche.used).toBe(1599); // el período sí incluye la semana en curso
		expect(couche.stock).toBe(150); // dos proveedores
		expect(couche.reorder.avgWeekly).toBe(100); // pero el promedio no
		expect(couche.reorder.suggestedOrder).toBe(150); // 300 − 150
		const bond = r.rows.find((x) => x.label.startsWith("Bond"))!;
		expect([bond.used, bond.stock, bond.reorder.coverageWeeks]).toEqual([0, 30, null]);
	});

	it("la planilla lleva la base del cálculo y no inventa sugerencias", () => {
		const r = purchaseReport({ txs: [], items, lots: [{ item_id: "c", quantity_available: 30 }], from: "2026-12-01", to: "2026-12-16", groupBy: "item" });
		const sheet = reportSheetRows(r);
		expect(String(sheet[0][0])).toContain("2026-12-01");
		expect(sheet[3][0]).toBe("Papel");
		expect(sheet[4][14]).toBeNull();
		expect(String(sheet[4][15])).toContain("Menos de 6 semanas");
	});
});

describe("correcciones 2026-12-15", () => {
	it("el saldo inicial del importador no cuenta como compra", () => {
		const txs: ReportTx[] = [
			{ item_id: "c", tx_type: "purchase", quantity: 5000, unit_cost: 900, reference_code: "IMPORT-BOND80", created_at: "2026-12-05T15:00:00Z" },
			{ item_id: "c", tx_type: "purchase", quantity: 200, unit_cost: 950, reference_code: "OC-12", created_at: "2026-12-08T15:00:00Z" },
		];
		const [row] = consumedVsBought(txs, items, { from: "2026-12-01", to: "2026-12-15", groupBy: "item" });
		expect(row.bought).toBe(200);
		expect(row.boughtCost).toBe(190_000);
		expect(row.opening).toBe(5000);
		expect(row.net).toBe(200);
	});

	it("con stock de sobra no pide, aunque el uso sea irregular", () => {
		// promedio 650/semana, muy irregular; 5.075 de stock = 7,8 semanas
		const r = reorderSuggestion({ stock: 5075, weeklyUsed: [0, 0, 3900, 0, 0, 0] });
		expect(r.coverageWeeks).toBeCloseTo(7.8, 1);
		expect(r.suggestedOrder).toBe(0);
	});

	it("bajo el punto de pedido, pide hasta el objetivo", () => {
		const r = reorderSuggestion({ stock: 150, weeklyUsed: [100, 100, 100, 100, 100, 100] });
		expect(r.reorderPoint).toBe(200); // 2 semanas de entrega × 100
		expect(r.suggestedOrder).toBe(150); // hasta 300
		expect(reorderSuggestion({ stock: 250, weeklyUsed: [100, 100, 100, 100, 100, 100] }).suggestedOrder).toBe(0);
	});
});

describe('un ítem por papel, proveedor en el lote (2026-12-21)', () => {
	const lots = [
		{ id: 'l1', item_id: 'c', quantity_available: 0, supplier_name: 'Prov X' }, // agotado
		{ id: 'l2', item_id: 'c', quantity_available: 70, supplier_name: ' Prov Y ' },
		{ id: 'l3', item_id: 'c', quantity_available: 5, supplier_name: null },
	];
	const at = '2026-12-08T15:00:00Z';
	const txs: ReportTx[] = [
		{ ...tx('c', 'purchase', 100, at, 10), lot_id: 'l1' },
		{ ...tx('c', 'consumption', 110, at), lot_id: 'l1' },
		{ ...tx('c', 'return_to_stock', 10, at), lot_id: 'l1' },
		{ ...tx('c', 'purchase', 70, at, 12), lot_id: 'l2' },
		{ ...tx('c', 'purchase', 5, at, 9), lot_id: 'l3', reference_code: 'IMPORT-C' },
	];
	const report = purchaseReport({ txs, items, lots, from: '2026-12-01', to: '2026-12-15', groupBy: 'paper' });

	it('reparte por proveedor, incluido el lote ya agotado', () => {
		expect(report.rows).toHaveLength(1);
		expect(report.rows[0].suppliers).toEqual([
			{ supplier: 'Prov X', bought: 100, boughtCost: 1000, boughtWithoutCost: 0, opening: 0, used: 100, stock: 0 },
			{ supplier: 'Prov Y', bought: 70, boughtCost: 840, boughtWithoutCost: 0, opening: 0, used: 0, stock: 70 },
			{ supplier: 'Sin proveedor', bought: 0, boughtCost: 0, boughtWithoutCost: 0, opening: 5, used: 0, stock: 5 },
		]);
	});

	it('la suma de los proveedores es la fila del papel, y va en su hoja', () => {
		const [row] = report.rows;
		for (const k of ['bought', 'boughtCost', 'opening', 'used', 'stock'] as const) {
			expect(row.suppliers.reduce((s, x) => s + x[k], 0)).toBe(row[k]);
		}
		expect(supplierSheetRows(report)).toHaveLength(4);
	});
});
