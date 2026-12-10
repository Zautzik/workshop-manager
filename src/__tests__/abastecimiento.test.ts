/**
 * Etapa 1 (inventario): el rol Abastecimiento y el retiro para OT externa,
 * contra la base local de verdad (Q&A con el dueño, 2026-12-04).
 *
 * Lo que se prueba es lo que el dueño decidió, no la forma del código:
 *   · la bodega registra cada salida de papel con lote, cantidad y el número
 *     de la OT de papel, y el lote baja;
 *   · ese retiro no es un ajuste ni carga costo a ninguna OT de la app;
 *   · Abastecimiento no puede ajustar stock por su cuenta (lo aprueba un
 *     admin); un admin sí;
 *   · Abastecimiento compra y recibe, pero no ve nada de lo que se vende.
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
(globalThis as Record<string, unknown>).__abastecimientoSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__abastecimientoSesion as { id: string; role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite abastecimiento', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;

async function call(mod: Promise<J>, method: 'GET' | 'POST', url: string, body?: unknown) {
	const req = new NextRequest(new URL(`http://localhost${url}`), {
		method,
		...(body !== undefined ? { headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) } : {}),
	});
	const res: Response = await (await mod)[method](req, { params: Promise.resolve({}) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as J };
}

const tx = () => import('@/app/api/inventory/transactions/route');

describe.skipIf(!hayStack)('Abastecimiento y el retiro para OT externa (base local)', () => {
	const marca = `ZZTEST-ABAST-${Date.now()}`;
	let itemId = '';
	let lotId = '';
	let adminId = '';

	const saldo = async () =>
		Number(((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available);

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

		// El lote nace en 0 y lo acredita el ledger, como en una recepción real.
		const compra = await db
			.from('inventory_stock_transactions')
			.insert({ item_id: itemId, lot_id: lotId, tx_type: 'purchase', quantity: 1000, unit_cost: 85, reference_code: marca } as never);
		if (compra.error) throw new Error(`compra: ${compra.error.message}`);
	});

	afterAll(async () => {
		if (!hayStack || !itemId) return;
		await db.from('inventory_stock_transactions').delete().eq('item_id', itemId);
		await db.from('inventory_lots').delete().eq('item_id', itemId);
		await db.from('inventory_items').delete().eq('id', itemId);
	});

	it('el retiro para OT externa descuenta el lote y guarda el número de la OT de papel', async () => {
		sesion.role = 'abastecimiento';
		const antes = await saldo();
		const r = await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 250, reference_code: ' 41230 ',
		});
		expect(r.status).toBe(201);
		expect(r.json.tx_type).toBe('issue_external_ot');
		expect(r.json.reference_code).toBe('41230');
		expect(r.json.work_order_id).toBeNull();
		expect(await saldo()).toBe(antes - 250);
	});

	it('no carga costo a ninguna OT: en la etapa 1 no hay OT en la app', async () => {
		const { data: movs } = await db.from('inventory_stock_transactions').select('id').eq('item_id', itemId).eq('tx_type', 'issue_external_ot');
		const ids = (movs ?? []).map((m: J) => m.id);
		expect(ids.length).toBeGreaterThan(0);
		const { count } = await db.from('ot_cost_lines').select('id', { count: 'exact', head: true }).eq('ref_type', 'inventory_tx').in('ref_id', ids);
		expect(count).toBe(0);
	});

	it('sin el número de la OT de papel, se rechaza y el lote no se mueve', async () => {
		sesion.role = 'abastecimiento';
		const antes = await saldo();
		const r = await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 10, reference_code: '   ',
		});
		expect(r.status).toBe(400);
		expect(r.json.details?.reference_code?.[0]).toMatch(/OT de papel/);
		expect(await saldo()).toBe(antes);
	});

	it('si la OT existe en la app, se rechaza: eso es un consumo', async () => {
		const { data: ot } = await db.from('ots').select('id').limit(1).single();
		const r = await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 10, reference_code: '41230', work_order_id: (ot as J).id,
		});
		expect(r.status).toBe(400);
		expect(r.json.details?.work_order_id?.[0]).toMatch(/consumo/);
	});

	it('no deja sacar más de lo que hay en el lote', async () => {
		const r = await call(tx(), 'POST', '/api/inventory/transactions', {
			item_id: itemId, lot_id: lotId, tx_type: 'issue_external_ot', quantity: 999_999, reference_code: '41230',
		});
		expect(r.status).toBe(409);
	});

	it('Abastecimiento no ajusta stock por su cuenta; un admin sí', async () => {
		sesion.role = 'abastecimiento';
		const antes = await saldo();
		for (const tipo of ['adjustment_in', 'adjustment_out']) {
			const r = await call(tx(), 'POST', '/api/inventory/transactions', { item_id: itemId, lot_id: lotId, tx_type: tipo, quantity: 5 });
			expect(r.status, tipo).toBe(403);
			expect(r.json.error).toMatch(/administrador/);
		}
		expect(await saldo()).toBe(antes);

		sesion.role = 'admin';
		const r = await call(tx(), 'POST', '/api/inventory/transactions', { item_id: itemId, lot_id: lotId, tx_type: 'adjustment_out', quantity: 5, notes: 'conteo' });
		expect(r.status).toBe(201);
		expect(await saldo()).toBe(antes - 5);
		sesion.role = 'abastecimiento';
	});

	it('Abastecimiento ve bodega y compras', async () => {
		sesion.role = 'abastecimiento';
		const lots = await call(import('@/app/api/inventory/lots/route'), 'GET', `/api/inventory/lots?item_id=${itemId}`);
		expect(lots.status).toBe(200);
		const mov = await call(import('@/app/api/inventory/movements/route'), 'GET', '/api/inventory/movements');
		expect(mov.status).toBe(200);
		const oc = await call(import('@/app/api/purchases/route'), 'GET', '/api/purchases');
		expect(oc.status).toBe(200);
		const prov = await call(import('@/app/api/suppliers/route'), 'GET', '/api/suppliers');
		expect(prov.status).toBe(200);
		const tipos = await call(import('@/app/api/admin/movement-types/route'), 'GET', '/api/admin/movement-types');
		expect(tipos.status).toBe(200);
		expect((tipos.json as unknown as J[]).map((t) => t.code)).toContain('issue_external_ot');
	});

	it('Abastecimiento no ve nada de lo que se vende', async () => {
		sesion.role = 'abastecimiento';
		const cerradas: [string, () => Promise<J>, string][] = [
			['costo de material para cotizar', () => import('@/app/api/inventory/material-cost/route'), '/api/inventory/material-cost'],
			['resumen de costo de OT', () => import('@/app/api/ots/cost-summary/route'), '/api/ots/cost-summary'],
			['margen de mano de obra', () => import('@/app/api/analytics/labor-margin/route'), '/api/analytics/labor-margin'],
		];
		for (const [nombre, mod, url] of cerradas) {
			const r = await call(mod(), 'GET', url);
			expect(r.status, nombre).toBe(403);
		}
	});
});
