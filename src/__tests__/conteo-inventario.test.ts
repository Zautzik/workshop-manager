/**
 * Etapa 1: el conteo físico y su aprobación, contra la base local de verdad.
 *
 * Lo que el dueño decidió (Q&A 2026-12-04) y se prueba acá:
 *   · Abastecimiento registra el conteo; el stock NO cambia todavía;
 *   · la diferencia pasa a ajuste sólo cuando un admin la aprueba, una vez;
 *   · un retiro registrado entre el conteo y la aprobación no se descuenta dos
 *     veces (la diferencia es contra el saldo al momento de contar);
 *   · la prueba de salida se mide por papel, ±2%.
 *
 * Crea su propio ítem y lote (marca ZZTEST) y los borra al final.
 * Sin `TEST_SUPABASE_URL` se saltea.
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

const sesion = { id: '', role: 'abastecimiento' };
(globalThis as Record<string, unknown>).__conteoSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__conteoSesion as { id: string; role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite conteo', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;

async function call(mod: Promise<J>, method: 'GET' | 'POST' | 'PATCH', url: string, body?: unknown, id = '') {
	const req = new NextRequest(new URL(`http://localhost${url}`), {
		method,
		...(body !== undefined ? { headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) } : {}),
	});
	const res: Response = await (await mod)[method](req, { params: Promise.resolve({ id }) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as J };
}

const counts = () => import('@/app/api/inventory/counts/route');
const resolve = () => import('@/app/api/inventory/counts/[id]/route');
const tx = () => import('@/app/api/inventory/transactions/route');

describe.skipIf(!hayStack)('Conteo físico con aprobación de admin (base local)', () => {
	const marca = `ZZTEST-CONTEO-${Date.now()}`;
	let itemId = '';
	let lotId = '';
	let adminId = '';

	const saldo = async () =>
		Number(((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available);

	const como = (role: string) => {
		sesion.role = role;
	};

	const contar = async (cantidad: number, notes?: string) => {
		como('abastecimiento');
		const r = await call(counts(), 'POST', '/api/inventory/counts', { counts: [{ lot_id: lotId, counted_quantity: cantidad, notes }] });
		expect(r.status).toBe(201);
		return r.json.saved[0] as J;
	};

	const resolver = (id: string, action: 'approve' | 'reject', note?: string) =>
		call(resolve(), 'PATCH', `/api/inventory/counts/${id}`, { action, note }, id);

	beforeAll(async () => {
		const { data: admin } = await db.from('user_roles').select('user_id').eq('role', 'admin').limit(1).single();
		adminId = (admin as { user_id: string }).user_id;
		sesion.id = adminId;

		const item = await db
			.from('inventory_items')
			.insert({ sku: marca, name: `${marca} Couché 130 g 72×102`, category: 'product_input', material_kind: 'papel', unit: 'pliego' } as never)
			.select('id')
			.single();
		if (item.error) throw new Error(`ítem: ${item.error.message}`);
		itemId = (item.data as J).id;

		const lot = await db
			.from('inventory_lots')
			.insert({ item_id: itemId, lot_number: `${marca}-L1`, quantity_received: 1000, quantity_available: 0, unit_cost: 85 } as never)
			.select('id')
			.single();
		if (lot.error) throw new Error(`lote: ${lot.error.message}`);
		lotId = (lot.data as J).id;

		const compra = await db
			.from('inventory_stock_transactions')
			.insert({ item_id: itemId, lot_id: lotId, tx_type: 'purchase', quantity: 1000, unit_cost: 85, reference_code: marca } as never);
		if (compra.error) throw new Error(`compra: ${compra.error.message}`);
	});

	afterAll(async () => {
		if (!hayStack || !itemId) return;
		await db.from('inventory_counts' as never).delete().eq('item_id', itemId);
		await db.from('inventory_stock_transactions').delete().eq('item_id', itemId);
		await db.from('inventory_lots').delete().eq('item_id', itemId);
		await db.from('inventory_items').delete().eq('id', itemId);
	});

	it('registrar un conteo guarda el saldo de la app y la diferencia, sin mover el stock', async () => {
		const c = await contar(980, 'resma abierta');
		expect(c.status).toBe('pending');
		expect(Number(c.system_quantity)).toBe(1000);
		expect(Number(c.difference)).toBe(-20);
		expect(await saldo()).toBe(1000);
	});

	it('Abastecimiento no aprueba su propio conteo', async () => {
		const c = await contar(990);
		como('abastecimiento');
		expect((await resolver(c.id, 'approve')).status).toBe(403);
		como('supervisor');
		expect((await resolver(c.id, 'approve')).status).toBe(403);
	});

	it('un conteo nuevo del mismo lote reemplaza al pendiente', async () => {
		const viejo = await contar(500);
		const nuevo = await contar(995);
		const { data } = await db.from('inventory_counts' as never).select('status').eq('id', viejo.id).single();
		expect((data as unknown as J).status).toBe('superseded');
		como('admin');
		expect((await resolver(viejo.id, 'approve')).status).toBe(409);
		expect(nuevo.status).toBe('pending');
	});

	it('admin aprueba: el ajuste sale por el camino de stock y el lote queda en lo contado; una sola vez', async () => {
		const c = await contar(970);
		como('admin');
		const r = await resolver(c.id, 'approve');
		expect(r.status).toBe(200);
		expect(r.json.count.status).toBe('approved');
		expect(await saldo()).toBe(970);

		const { data: ajuste } = await db
			.from('inventory_stock_transactions')
			.select('tx_type, quantity, reference_code, created_by, unit_cost')
			.eq('id', r.json.count.adjustment_tx_id)
			.single();
		expect(ajuste).toMatchObject({ tx_type: 'adjustment_out', reference_code: 'CONTEO', created_by: adminId });
		expect(Number((ajuste as J).quantity)).toBe(30);
		expect(Number((ajuste as J).unit_cost)).toBe(85);

		expect((await resolver(c.id, 'approve')).status).toBe(409);
		expect(await saldo()).toBe(970);
	});

	it('un retiro entre el conteo y la aprobación no se descuenta dos veces', async () => {
		const c = await contar(900); // la app dice 970: faltan 70
		como('abastecimiento');
		const retiro = await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 50, reference_code: '41230',
		});
		expect(retiro.status).toBe(201);
		expect(await saldo()).toBe(920);

		como('admin');
		expect((await resolver(c.id, 'approve')).status).toBe(200);
		// En el estante quedaron 900 - 50 = 850.
		expect(await saldo()).toBe(850);
	});

	it('rechazar pide el motivo y no mueve el stock', async () => {
		const c = await contar(10);
		como('admin');
		expect((await resolver(c.id, 'reject')).status).toBe(400);
		const r = await resolver(c.id, 'reject', 'Contaron el lote equivocado');
		expect(r.status).toBe(200);
		expect(r.json.count.status).toBe('rejected');
		expect(r.json.count.adjustment_tx_id).toBeNull();
		expect(await saldo()).toBe(850);
	});

	it('una diferencia que el lote ya no cubre se rechaza con un mensaje claro', async () => {
		const c = await contar(0); // faltan 850
		como('abastecimiento');
		await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 800, reference_code: '41231',
		});
		como('admin');
		const r = await resolver(c.id, 'approve');
		expect(r.status).toBe(409);
		expect(r.json.error).toMatch(/Cuenta el lote de nuevo/);
		expect(await saldo()).toBe(50);
	});

	it('el resumen mide ±2% por papel sobre el último conteo vigente', async () => {
		await contar(49); // la app dice 50: -2%
		como('manager');
		const r = await call(counts(), 'GET', '/api/inventory/counts');
		expect(r.status).toBe(200);
		const s = (r.json.summary as J[]).find((x) => x.item_id === itemId)!;
		expect(s).toMatchObject({ lots: 1, system: 50, counted: 49, difference: -1, withinTolerance: true });
		expect(s.item_name).toContain(marca);
	});

	it('una hoja con un lote inexistente guarda el resto y dice cuál falló', async () => {
		como('abastecimiento');
		const r = await call(counts(), 'POST', '/api/inventory/counts', {
			counts: [
				{ lot_id: lotId, counted_quantity: 50 },
				{ lot_id: '00000000-0000-4000-8000-000000000000', counted_quantity: 5 },
			],
		});
		expect(r.status).toBe(207);
		expect(r.json.saved).toHaveLength(1);
		expect(r.json.failed[0].error).toMatch(/no existe/);
	});
});
