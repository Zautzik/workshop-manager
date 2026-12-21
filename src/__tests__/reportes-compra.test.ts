/**
 * Etapa 1: reporte de compras (comprado vs usado, stock, sugerencia) contra la base local.
 *
 * Dos ítems del mismo papel de dos proveedores, compras con costo y un retiro
 * para OT externa hace dos semanas. Crea sus filas (marca ZZTEST) y las borra.
 */
import { describe, it, expect, beforeAll, afterAll, vi } from 'vitest';
import { NextRequest, NextResponse } from 'next/server';
import { createClient } from '@supabase/supabase-js';

const URL_LOCAL = process.env.TEST_SUPABASE_URL ?? '';
const KEY_LOCAL = process.env.TEST_SUPABASE_SERVICE_ROLE_KEY ?? '';
const hayStack = Boolean(URL_LOCAL && KEY_LOCAL);
if (hayStack) {
	const host = new URL(URL_LOCAL).hostname;
	if (host !== '127.0.0.1' && host !== 'localhost') throw new Error(`TEST_SUPABASE_URL apunta a ${host}: sólo el stack local.`);
	process.env.NEXT_PUBLIC_SUPABASE_URL = URL_LOCAL;
	process.env.SUPABASE_SERVICE_ROLE_KEY = KEY_LOCAL;
}

const sesion = { role: 'abastecimiento' };
(globalThis as Record<string, unknown>).__reportesSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__reportesSesion as { role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: '00000000-0000-4000-8000-000000000001', email: 'suite@local', name: 'Suite', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;

async function reporte(qs = '') {
	const { GET } = await import('@/app/api/purchases/reports/route');
	const res: Response = await GET(new NextRequest(`http://localhost/api/purchases/reports${qs}`));
	return { status: res.status, json: (await res.json()) as J };
}

describe.skipIf(!hayStack)('Reporte de compras (base local)', () => {
	const marca = `ZZTEST${Date.now()}`;
	const itemIds: string[] = [];
	const haceDosSemanas = new Date(Date.now() - 14 * 86_400_000).toISOString();

	beforeAll(async () => {
		// Gramaje 139: no existe en el catálogo de prueba, así el grupo es sólo nuestro.
		for (const [i, [prov, w, h, cost, qty]] of ([
			['Prov A', 72, 102, 80, 600],
			['Prov B', 102, 72, 70, 300],
		] as const).entries()) {
			const item = await db
				.from('inventory_items')
				.insert({
					sku: `${marca}-${i}`, name: `${marca} 139 g ${w}×${h} – ${prov}`, category: 'product_input', material_kind: 'papel',
					unit: 'pliego', grammage_gsm: 139, sheet_width_cm: w, sheet_height_cm: h, min_stock: 100,
				} as never)
				.select('id')
				.single();
			if (item.error) throw new Error(`ítem: ${item.error.message}`);
			const id = (item.data as J).id as string;
			itemIds.push(id);
			const lot = await db
				.from('inventory_lots')
				.insert({ item_id: id, lot_number: `${marca}-L${i}`, quantity_received: qty, quantity_available: 0, unit_cost: cost, supplier_name: prov } as never)
				.select('id')
				.single();
			if (lot.error) throw new Error(`lote: ${lot.error.message}`);
			const lotId = (lot.data as J).id as string;
			const compra = await db.from('inventory_stock_transactions').insert({
				item_id: id, lot_id: lotId, tx_type: 'purchase', quantity: qty, unit_cost: cost, reference_code: marca, created_at: haceDosSemanas,
			} as never);
			if (compra.error) throw new Error(`compra: ${compra.error.message}`);
			if (i === 0) {
				const retiro = await db.from('inventory_stock_transactions').insert({
					item_id: id, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 200, reference_code: `${marca}-OT`, created_at: haceDosSemanas,
				} as never);
				if (retiro.error) throw new Error(`retiro: ${retiro.error.message}`);
			}
		}
	});

	afterAll(async () => {
		if (!hayStack || itemIds.length === 0) return;
		await db.from('inventory_stock_transactions').delete().in('item_id', itemIds);
		await db.from('inventory_lots').delete().in('item_id', itemIds);
		await db.from('inventory_items').delete().in('id', itemIds);
	});

	it('por papel: dos proveedores en una fila, con costo, stock y uso semanal', async () => {
		sesion.role = 'abastecimiento';
		const r = await reporte();
		expect(r.status).toBe(200);
		expect(r.json.warning).toBeNull();
		const rep = r.json.data as J;
		const fila = (rep.rows as J[]).find((x) => String(x.label).includes('139 g'))!;
		expect(fila).toMatchObject({ bought: 900, boughtCost: 69_000, boughtWithoutCost: 0, used: 200, net: 700, stock: 700, minStock: 200 });
		// El proveedor sale del lote, también para lo comprado y lo usado.
		expect(fila.suppliers).toEqual([
			{ supplier: 'Prov A', bought: 600, boughtCost: 48_000, boughtWithoutCost: 0, opening: 0, used: 200, stock: 400 },
			{ supplier: 'Prov B', bought: 300, boughtCost: 21_000, boughtWithoutCost: 0, opening: 0, used: 0, stock: 300 },
		]);
		// El retiro cae en una semana completa: entra en el promedio.
		expect(fila.reorder.avgWeekly * rep.weeks.length).toBeCloseTo(200, 6);
		expect(fila.reorder.insufficientHistory).toBe(false);
	});

	it('por ítem: una fila por ítem del catálogo', async () => {
		const rows = ((await reporte('?groupBy=item')).json.data.rows as J[]).filter((x) => String(x.label).startsWith(marca));
		expect(rows.map((x) => [x.bought, x.used, x.stock]).sort()).toEqual([[300, 0, 300], [600, 200, 400]]);
	});

	it('un período que no incluye los movimientos solo muestra el stock', async () => {
		const fila = ((await reporte('?from=2020-01-01&to=2020-06-30')).json.data.rows as J[]).find((x) => String(x.label).includes('139 g'))!;
		expect(fila).toMatchObject({ bought: 0, used: 0, stock: 700 });
	});

	it('fechas al revés → 400; vendedor y técnico no entran', async () => {
		expect((await reporte('?from=2026-12-10&to=2026-12-01')).status).toBe(400);
		for (const role of ['vendedor', 'technician']) {
			sesion.role = role;
			expect((await reporte()).status).toBe(403);
		}
		sesion.role = 'abastecimiento';
	});
});
