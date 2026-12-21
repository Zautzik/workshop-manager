/**
 * Etapa 1: stock por papel, todos los proveedores, contra la base local.
 *
 * Un ítem = un papel; el proveedor va en el lote (2026-12-21). Si el catálogo
 * tiene el papel repetido, dos ítems del mismo Couché de dos
 * proveedores deben salir como UN papel con su saldo repartido; el costo
 * medio lo ve quien compra (Abastecimiento) y no el técnico.
 *
 * Crea sus ítems y lotes (marca ZZTEST) y los borra al final.
 */
import { describe, it, expect, beforeAll, afterAll, vi } from 'vitest';
import { NextResponse } from 'next/server';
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
(globalThis as Record<string, unknown>).__porPapelSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__porPapelSesion as { role: string };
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

async function porPapel() {
	const res: Response = await (await import('@/app/api/inventory/by-paper/route')).GET();
	return { status: res.status, json: (await res.json()) as J };
}

describe.skipIf(!hayStack)('Stock por papel, todos los proveedores (base local)', () => {
	const marca = `ZZTEST${Date.now()}`;
	const itemIds: string[] = [];

	beforeAll(async () => {
		// Gramaje 137: no existe en el catálogo de prueba, así el grupo es sólo nuestro.
		for (const [i, [prov, w, h, cost, qty]] of ([
			['Prov A', 72, 102, 80, 600],
			['Prov B', 102, 72, 70, 300],
		] as const).entries()) {
			const item = await db
				.from('inventory_items')
				.insert({
					sku: `${marca}-${i}`, name: `${marca} 137 g ${w}×${h} – ${prov}`, category: 'product_input', material_kind: 'papel',
					unit: 'pliego', grammage_gsm: 137, sheet_width_cm: w, sheet_height_cm: h, min_stock: 500,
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
			const compra = await db
				.from('inventory_stock_transactions')
				.insert({ item_id: id, lot_id: (lot.data as J).id, tx_type: 'purchase', quantity: qty, unit_cost: cost, reference_code: marca } as never);
			if (compra.error) throw new Error(`compra: ${compra.error.message}`);
		}
	});

	afterAll(async () => {
		if (!hayStack || itemIds.length === 0) return;
		await db.from('inventory_stock_transactions').delete().in('item_id', itemIds);
		await db.from('inventory_lots').delete().in('item_id', itemIds);
		await db.from('inventory_items').delete().in('id', itemIds);
	});

	const nuestro = (json: J) => (json.data as J[]).find((p) => p.itemIds.includes(itemIds[0]));

	it('junta los dos proveedores en un papel y reparte el saldo, con costo para Abastecimiento', async () => {
		sesion.role = 'abastecimiento';
		const r = await porPapel();
		expect(r.status).toBe(200);
		const p = nuestro(r.json)!;
		expect(p.itemIds.sort()).toEqual([...itemIds].sort());
		expect(p).toMatchObject({ total: 900, minStock: 1000, belowMin: true, unit: 'pliego' });
		expect(p.suppliers).toEqual([
			{ supplier: 'Prov A', quantity: 600, lots: 1, avgUnitCost: 80 },
			{ supplier: 'Prov B', quantity: 300, lots: 1, avgUnitCost: 70 },
		]);
	});

	it('el técnico ve el saldo pero no el costo', async () => {
		sesion.role = 'technician';
		const p = nuestro((await porPapel()).json)!;
		expect(p.total).toBe(900);
		expect(p.suppliers.map((s: J) => s.avgUnitCost)).toEqual([null, null]);
	});

	it('vendedor no entra', async () => {
		sesion.role = 'vendedor';
		expect((await porPapel()).status).toBe(403);
	});
});
