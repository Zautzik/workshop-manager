/**
 * Las reservas avisan, no bloquean (dueño, 2026-12-21) — contra la base local.
 *
 *   · retirar papel reservado para otra OT entra, guarda cuánto tomó y quién,
 *     la otra OT queda marcada como corta y se avisa;
 *   · sacar más de lo que hay, o de un lote retenido, sigue siendo un NO;
 *   · se puede reservar para una OT de papel, y retirar para ella gasta la reserva;
 *   · quien reservó primero y saca lo suyo no «toma» nada de nadie.
 *
 * Crea y borra sus propias filas (marca ZZTEST). Sin `TEST_SUPABASE_URL` se saltea.
 */
import { describe, it, expect, beforeAll, beforeEach, afterAll, vi } from 'vitest';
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

const sesion = { id: '', role: 'admin' };
(globalThis as Record<string, unknown>).__reservasSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__reservasSesion as { id: string; role: string };
		if (roles && !(Array.isArray(roles) ? roles : [roles]).includes(s.role)) {
			return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite reservas', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;

async function call(mod: Promise<J>, method: 'GET' | 'POST' | 'DELETE', url: string, body?: unknown) {
	const req = new NextRequest(new URL(`http://localhost${url}`), {
		method,
		...(body !== undefined ? { headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) } : {}),
	});
	const res: Response = await (await mod)[method](req, { params: Promise.resolve({}) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as J };
}
const reserve = () => import('@/app/api/lots/reserve/route');
const tx = () => import('@/app/api/inventory/transactions/route');
const scan = () => import('@/app/api/lots/scan/route');

describe.skipIf(!hayStack)('Las reservas avisan, no bloquean (base local)', () => {
	const marca = `ZZTEST-RES-${Date.now()}`;
	let itemId = '';
	let otA = '';
	let otB = '';
	let lotId = '';
	let n = 0;

	const estado = async () => {
		const { data, error } = await db.from('inventory_reservas_estado').select('*').eq('lot_id', lotId).order('created_at');
		if (error) throw new Error(error.message);
		return data as J[];
	};
	const saldo = async () =>
		Number(((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available);
	const reservar = (body: J) => call(reserve(), 'POST', '/api/lots/reserve', { lot_id: lotId, ...body });
	const mover = (body: J) => call(tx(), 'POST', '/api/inventory/transactions', { item_id: itemId, lot_id: lotId, ...body });
	const escanear = (ot: string, quantity: number) =>
		call(scan(), 'POST', '/api/lots/scan', { qr: lotId, ot_id: ot, quantity });

	beforeAll(async () => {
		sesion.id = ((await db.from('user_roles').select('user_id').eq('role', 'admin').limit(1).single()).data as J).user_id;
		const item = await db.from('inventory_items')
			.insert({ sku: marca, name: `${marca} Couché`, category: 'product_input', material_kind: 'papel', unit: 'pliego' } as never)
			.select('id').single();
		if (item.error) throw new Error(item.error.message);
		itemId = (item.data as J).id;
		const ots = await db.from('ots')
			.insert([{ ot_number: `${marca}-A`, client_name: marca }, { ot_number: `${marca}-B`, client_name: marca }] as never)
			.select('id, ot_number');
		if (ots.error) throw new Error(ots.error.message);
		otA = (ots.data as J[]).find((o) => o.ot_number.endsWith('-A'))!.id;
		otB = (ots.data as J[]).find((o) => o.ot_number.endsWith('-B'))!.id;
	});

	// Un lote nuevo de 100 por caso.
	beforeEach(async () => {
		sesion.role = 'admin';
		n += 1;
		const lot = await db.from('inventory_lots')
			.insert({ item_id: itemId, lot_number: `${marca}-L${n}`, quantity_received: 100, quantity_available: 0, unit_cost: 10 } as never)
			.select('id').single();
		if (lot.error) throw new Error(lot.error.message);
		lotId = (lot.data as J).id;
		const compra = await db.from('inventory_stock_transactions')
			.insert({ item_id: itemId, lot_id: lotId, tx_type: 'purchase', quantity: 100, unit_cost: 10 } as never);
		if (compra.error) throw new Error(compra.error.message);
	});

	afterAll(async () => {
		if (!hayStack || !itemId) return;
		const { data: lots } = await db.from('inventory_lots').select('id').eq('item_id', itemId);
		const ids = ((lots ?? []) as J[]).map((l) => l.id);
		await db.from('notifications').delete().in('resource_id', ids);
		await db.from('inventory_stock_transactions').delete().eq('item_id', itemId);
		await db.from('inventory_reservations').delete().in('lot_id', ids);
		await db.from('inventory_lots').delete().eq('item_id', itemId);
		await db.from('inventory_items').delete().eq('id', itemId);
		await db.from('ots').delete().in('id', [otA, otB]);
	});

	it('escanear papel reservado para otra OT entra, guarda quién y cuánto, y avisa', async () => {
		expect((await reservar({ ot_id: otA, quantity: 80 })).status).toBe(201);
		const r = await escanear(otB, 50);
		expect(r.status, JSON.stringify(r.json)).toBe(201);
		expect(Number(r.json.consumo.reserved_taken)).toBe(30);
		expect(r.json.aviso).toContain(`${marca}-A`);
		expect(r.json.aviso).toMatch(/30/);

		const { data: mov } = await db.from('inventory_stock_transactions').select('reserved_taken, created_by').eq('id', r.json.consumo.tx_id).single();
		expect(Number((mov as J).reserved_taken)).toBe(30);
		expect((mov as J).created_by).toBe(sesion.id);
		const [a] = await estado();
		expect(Number(a.faltan)).toBe(30);

		const { data: avisos } = await db.from('notifications').select('user_id, message').eq('resource_id', lotId);
		const { data: jefes } = await db.from('user_roles').select('user_id').in('role', ['admin', 'manager', 'supervisor', 'abastecimiento']);
		const esperados = new Set(((jefes ?? []) as J[]).map((j) => j.user_id).filter((id) => id !== sesion.id));
		expect(new Set(((avisos ?? []) as J[]).map((x) => x.user_id))).toEqual(esperados);
		if (avisos?.length) expect((avisos[0] as J).message).toContain(`OT ${marca}-A (faltan 30 pliego)`);
	});

	it('un movimiento a mano también avisa, y si vuelve papel la OT deja de estar corta', async () => {
		await reservar({ ot_id: otA, quantity: 80 });
		const r = await mover({ tx_type: 'adjustment_out', quantity: 40 });
		expect(r.status, JSON.stringify(r.json)).toBe(201);
		expect(Number(r.json.reserved_taken)).toBe(20);
		expect(r.json.aviso).toContain(`${marca}-A`);
		expect((await mover({ tx_type: 'adjustment_in', quantity: 40 })).json.aviso).toBeUndefined();
		expect(Number((await estado())[0].faltan)).toBe(0);
	});

	it('sin tocar lo reservado no hay aviso', async () => {
		await reservar({ ot_id: otA, quantity: 80 });
		const r = await escanear(otB, 20);
		expect(r.status).toBe(201);
		expect(Number(r.json.consumo.reserved_taken)).toBe(0);
		expect(r.json.aviso).toBeUndefined();
		const { count } = await db.from('notifications').select('id', { count: 'exact', head: true }).eq('resource_id', lotId);
		expect(count).toBe(0);
	});

	it('más de lo que hay, o un lote retenido, sigue sin poder salir', async () => {
		expect((await escanear(otB, 101)).status).toBe(422);
		expect((await mover({ tx_type: 'adjustment_out', quantity: 101 })).status).toBe(409);
		await db.from('inventory_lots').update({ blocked_reason: 'humedad' } as never).eq('id', lotId);
		const r = await escanear(otB, 10);
		expect(r.status).toBe(422);
		expect(r.json.error).toMatch(/retenido/);
		expect(await saldo()).toBe(100);
	});

	it('reservar encima de otra OT entra con aviso; más que el lote, no', async () => {
		await reservar({ ot_id: otA, quantity: 80 });
		const r = await reservar({ ot_id: otB, quantity: 50 });
		expect(r.status).toBe(201);
		expect(r.json.aviso).toMatch(/30/);
		const e = await estado();
		expect(e.map((x) => Number(x.faltan))).toEqual([0, 30]);

		const demasiado = await reservar({ ot_id: otB, quantity: 101 });
		expect(demasiado.status).toBe(409);
		expect(demasiado.json.error).toMatch(/100 pliego/);

		// A reservó primero: sacar lo suyo no le quita nada a B, que ya estaba corta.
		const saca = await escanear(otA, 80);
		expect(Number(saca.json.consumo.reserved_taken)).toBe(0);
		expect(saca.json.aviso).toBeUndefined();
	});

	it('se reserva para una OT de papel, y retirar para ella gasta la reserva', async () => {
		sesion.role = 'abastecimiento';
		const num = `Z${marca.slice(-6)}`;
		expect((await reservar({ external_ot_number: ` ${num} `, quantity: 60 })).status).toBe(201);
		let [e] = await estado();
		expect(e).toMatchObject({ ot_id: null, external_ot_number: num, ot_number: num });

		const r = await mover({ tx_type: 'issue_external_ot', quantity: 25, reference_code: num.toLowerCase() });
		expect(r.status).toBe(201);
		expect(Number(r.json.reserved_taken)).toBe(0);
		[e] = await estado();
		expect(Number(e.quantity)).toBe(35);
		await mover({ tx_type: 'issue_external_ot', quantity: 35, reference_code: num });
		expect(await estado()).toHaveLength(0);
	});

	it('una reserva externa ajena también avisa, y se libera con motivo', async () => {
		await reservar({ external_ot_number: '99001', quantity: 90 });
		const r = await mover({ tx_type: 'issue_external_ot', quantity: 30, reference_code: '99002' });
		expect(r.status).toBe(201);
		expect(r.json.aviso).toContain('99001');
		sesion.role = 'abastecimiento';
		const lib = await call(reserve(), 'DELETE', '/api/lots/reserve', { external_ot_number: '99001', lot_id: lotId, reason: 'se anuló el trabajo' });
		expect(lib.json.liberadas).toBe(1);
		expect(await estado()).toHaveLength(0);
	});

	it('una OT de la app no se reserva como externa, ni las dos a la vez', async () => {
		const r = await reservar({ external_ot_number: `${marca}-A`, quantity: 5 });
		expect(r.status).toBe(409);
		expect(r.json.error).toMatch(/ya está en la app/);
		expect((await reservar({ external_ot_number: '1', ot_id: otA, quantity: 5 })).status).toBe(400);
		expect((await reservar({ quantity: 5 })).status).toBe(400);
	});

	it('un consumo a mano gasta la reserva propia', async () => {
		await reservar({ ot_id: otA, quantity: 40 });
		const r = await mover({ tx_type: 'consumption', quantity: 40, work_order_id: otA });
		expect(r.status).toBe(201);
		expect(await estado()).toHaveLength(0);
	});

	it('la reserva de una OT cancelada no deja corto a nadie', async () => {
		await reservar({ ot_id: otA, quantity: 80 });
		const c = await db.from('ots').update({ cancelled_at: new Date().toISOString(), cancel_reason: 'ZZTEST se retiró' } as never).eq('id', otA);
		expect(c.error).toBeNull();
		const r = await escanear(otB, 50);
		await db.from('ots').update({ cancelled_at: null, cancel_reason: null } as never).eq('id', otA);
		expect(r.status).toBe(201);
		expect(Number(r.json.consumo.reserved_taken)).toBe(0);
	});

	it('GET lista las reservas de un lote con lo que falta', async () => {
		await reservar({ ot_id: otA, quantity: 80 });
		await escanear(otB, 50);
		const r = await call(reserve(), 'GET', `/api/lots/reserve?lot_id=${lotId}`);
		expect(r.status).toBe(200);
		expect(r.json.data).toHaveLength(1);
		expect(r.json.data[0]).toMatchObject({ ot_number: `${marca}-A`, quantity: 80, faltan: 30 });
	});
});
