/**
 * Cancelar, retroceder y partir, con papel de verdad (F7 de plan.md).
 *
 * PR #3 se probó en vivo sólo en lo que no toca stock. Nunca había corrido:
 * el papel que vuelve al lote al cancelar o al deshacer un movimiento
 * equivocado, el fragmento cuya dueña tiene un requisito pendiente, y el
 * fragmento partido directo a Completado. Esto lo corre contra la base local,
 * por las rutas reales, y mira el lote, el libro y la bitácora.
 *
 * Un ítem, un lote y cuatro OT ZZTEST, borrados al final. Sin
 * `TEST_SUPABASE_URL` se saltea.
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

const sesion = { id: '', role: 'admin' };
(globalThis as Record<string, unknown>).__f7Sesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__f7Sesion as { id: string; role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite F7', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;
const COSTO = 150;

async function post(mod: Promise<J>, url: string, params: Record<string, string>, body: unknown) {
	const req = new NextRequest(new URL(`http://localhost${url}`), { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) });
	const res: Response = await (await mod).POST(req, { params: Promise.resolve(params) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as J };
}
const scan = (body: J) => post(import('@/app/api/lots/scan/route'), '/api/lots/scan', {}, body);
const cancel = (id: string, body: J) => post(import('@/app/api/ots/[id]/cancel/route'), `/api/ots/${id}/cancel`, { id }, body);
const move = (id: string, body: J) => post(import('@/app/api/ots/[id]/transition/route'), `/api/ots/${id}/transition`, { id }, body);
const split = (id: string, body: J) => post(import('@/app/api/ots/[id]/split/route'), `/api/ots/${id}/split`, { id }, body);

describe.skipIf(!hayStack)('F7: cancelar, retroceder y partir con papel (base local)', () => {
	const marca = `ZZTEST-F7-${Date.now()}`;
	let itemId = '';
	let lotId = '';
	let qr = '';

	const lotBalance = async () => Number(((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available);
	const materialNet = async (otId: string) => {
		const { data } = await db.from('ot_cost_lines').select('total').eq('ot_id', otId).eq('kind', 'actual').eq('category', 'material');
		return ((data ?? []) as J[]).reduce((s, l) => s + Number(l.total), 0);
	};
	const newOT = async (suffix: string, extra: J) => {
		const r = await db.from('ots').insert({ ot_number: `${marca}-${suffix}`, client_name: 'ZZTEST cliente', quantity: 1000, total_price: 500_000, ...extra }).select('id').single();
		if (r.error) throw r.error;
		return (r.data as { id: string }).id;
	};

	beforeAll(async () => {
		const { data: admin } = await db.from('user_roles').select('user_id').eq('role', 'admin').limit(1).single();
		sesion.id = (admin as { user_id: string }).user_id;
		const it = await db.from('inventory_items').insert({ sku: `${marca}-PAPEL`, name: `${marca} Couché 170 g`, category: 'product_input', material_kind: 'papel', unit: 'pliegos', estimated_unit_cost: COSTO, is_certification_required: false } as never).select('id').single();
		if (it.error) throw it.error;
		itemId = (it.data as J).id;
		const lo = await db.from('inventory_lots').insert({ item_id: itemId, lot_number: `${marca}-L1`, quantity_received: 5_000, quantity_available: 5_000, unit_cost: COSTO } as never).select('id').single();
		if (lo.error) throw lo.error;
		lotId = (lo.data as J).id;
		const { encodeLotQR } = await import('@/lib/traceability');
		qr = encodeLotQR(lotId);
	});

	afterAll(async () => {
		const { data: ots } = await db.from('ots').select('id').like('ot_number', `${marca}%`);
		const ids = ((ots ?? []) as J[]).map((o) => o.id);
		if (ids.length) {
			for (const t of ['ot_cost_lines', 'ot_stage_reports', 'ot_status_history', 'ot_state_transitions', 'ot_requirements', 'ot_approvals', 'domain_events', 'ot_machine_schedule']) await db.from(t).delete().in('ot_id', ids);
		}
		if (lotId) await db.from('inventory_stock_transactions').delete().eq('lot_id', lotId);
		if (ids.length) await db.from('ots').delete().in('id', ids);
		if (lotId) await db.from('inventory_lots').delete().eq('id', lotId);
		if (itemId) await db.from('inventory_items').delete().eq('id', itemId);
	});

	it('1. cancelar con devolución parcial: el lote recupera lo devuelto y la OT se queda con lo que usó', async () => {
		const ot = await newOT('CANCEL', { status: 'guillotine_first_cut' });
		const s = await scan({ qr, ot_id: ot, quantity: 1000, stage: 'guillotine_first_cut' });
		expect(s.status, JSON.stringify(s.json)).toBe(201);
		expect(await lotBalance()).toBe(4_000);
		expect(await materialNet(ot)).toBe(1000 * COSTO);

		const c = await cancel(ot, { reason: 'ZZTEST el cliente desistió', returns: [{ lot_id: lotId, sheets: 300 }] });
		expect(c.status, JSON.stringify(c.json)).toBe(200);
		expect(await lotBalance()).toBe(4_300);
		expect(await materialNet(ot)).toBe(700 * COSTO);

		const { data: o } = await db.from('ots').select('status, cancelled_at, cancel_reason').eq('id', ot).single();
		expect((o as J).cancelled_at).toBeTruthy();
		expect((o as J).cancel_reason).toBe('ZZTEST el cliente desistió');
		expect((o as J).status).toBe('guillotine_first_cut'); // conserva hasta dónde llegó
		const { data: h } = await db.from('ot_status_history').select('reason, metadata').eq('ot_id', ot).order('created_at', { ascending: false }).limit(1).single();
		expect(JSON.stringify(h)).toMatch(/cancel/i);
	});

	it('2. deshacer un movimiento equivocado devuelve el papel al lote y lo saca del costo', async () => {
		const ot = await newOT('ROLLBACK', { status: 'guillotine_first_cut' });
		const before = await lotBalance();
		const s = await scan({ qr, ot_id: ot, quantity: 500, stage: 'guillotine_first_cut' });
		expect(s.status, JSON.stringify(s.json)).toBe(201);
		expect(await lotBalance()).toBe(before - 500);

		const r = await move(ot, { to_status: 'in_storage', rollback: true, rollback_kind: 'error_de_movimiento', reason: 'ZZTEST se movió de más' });
		expect(r.status, JSON.stringify(r.json)).toBe(200);
		expect(r.json.reversal?.returned ?? []).toHaveLength(1);
		expect(await lotBalance()).toBe(before);
		expect(await materialNet(ot)).toBe(0);
	});

	it('3. un fragmento no entra a bodega si su dueña tiene un requisito pendiente', async () => {
		const ot = await newOT('REQ', { status: 'paper_purchase' });
		const rq = await db.from('ot_requirements').insert({ ot_id: ot, description: 'ZZTEST Pantone 485 C', status: 'pendiente', kind: 'tinta_especial', source: 'comprar' } as never);
		if (rq.error) throw rq.error;
		const r = await split(ot, { advance_quantity: 400, target_status: 'in_storage' });
		expect(r.status).toBe(400);
		expect(r.json.code).toBe('REQUISITOS_PENDIENTES');
		const { count } = await db.from('ots').select('id', { count: 'exact', head: true }).like('ot_number', `${marca}-REQ%`);
		expect(count).toBe(1); // no nació ningún fragmento
	});

	it('4. un fragmento partido directo a Completado queda completado y con fecha', async () => {
		const ot = await newOT('DONE', { status: 'in_delivery' });
		const c = await db.from('ot_cost_lines').insert({ ot_id: ot, kind: 'actual', category: 'outsourced', description: 'ZZTEST despacho', quantity: 1, unit_cost: 50_000, source: 'correccion', ref_type: 'correccion' });
		if (c.error) throw c.error;
		const r = await split(ot, { advance_quantity: 400, target_status: 'completed' });
		expect(r.status, JSON.stringify(r.json)).toBe(200);
		const { data: all } = await db.from('ots').select('id, status, completed_at, quantity, split_group_id').like('ot_number', `${marca}-DONE%`);
		const rows = (all ?? []) as J[];
		const frag = rows.find((x) => x.id !== ot)!;
		const parent = rows.find((x) => x.id === ot)!;
		expect(frag.status).toBe('completed');
		expect(frag.completed_at).toBeTruthy();
		expect(Number(frag.quantity)).toBe(400);
		expect(parent.status).toBe('in_delivery');
		expect(parent.completed_at).toBeFalsy();
	});
});
