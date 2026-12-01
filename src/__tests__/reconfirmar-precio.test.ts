/**
 * Un precio que subió se reconfirma, y queda escrito quién (B10 de plan.md).
 *
 * Una OT cuyo precio firme subió sobre lo cotizado se frena al comprar papel
 * (REPRICE_REQUIRED). La compuerta pedía `metadata.reprice_approved`, que
 * ninguna pantalla mandaba: la OT quedaba trabada para siempre. Ahora el
 * Tablero lo pregunta a admin o supervisor y repite el movimiento con la
 * reconfirmación; el servidor sólo la acepta de esos dos roles.
 *
 * Por la ruta real, contra la base local: frenada sin reconfirmar, también en
 * un salto largo (B8); reconfirmada pasa, y la bitácora guarda quién y que
 * fue reconfirmada. Una OT ZZTEST, borrada al final. Sin `TEST_SUPABASE_URL`
 * se saltea.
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

const sesion = { id: '', role: 'supervisor' };
(globalThis as Record<string, unknown>).__repriceSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__repriceSesion as { id: string; role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite reconfirmar', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);

async function mover(otId: string, body: Record<string, unknown>) {
	const mod = await import('@/app/api/ots/[id]/transition/route');
	const req = new NextRequest(new URL(`http://localhost/api/ots/${otId}/transition`), {
		method: 'POST',
		headers: { 'content-type': 'application/json' },
		body: JSON.stringify(body),
	});
	const res: Response = await mod.POST(req, { params: Promise.resolve({ id: otId }) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as Record<string, any> };
}

describe.skipIf(!hayStack)('reconfirmar un precio que subió (base local)', () => {
	let otId = '';
	let vbId = '';

	beforeAll(async () => {
		const { data: admin } = await db.from('user_roles').select('user_id').eq('role', 'admin').limit(1).single();
		sesion.id = (admin as { user_id: string }).user_id;
		const vb = await db.from('vistos_buenos').insert({ total_price: 1_000_000 }).select('id').single();
		if (vb.error) throw vb.error;
		vbId = (vb.data as { id: string }).id;
		// Cotizado $1.000.000, firme $1.460.000: 46 % arriba.
		const ot = await db
			.from('ots')
			.insert({ ot_number: `ZZTEST-B10-${Date.now()}`, client_name: 'ZZTEST cliente', status: 'visto_bueno', vb_id: vbId, total_price: 1_460_000 })
			.select('id')
			.single();
		if (ot.error) throw ot.error;
		otId = (ot.data as { id: string }).id;
		const ap = await db.from('ot_approvals').insert({ ot_id: otId, status: 'approved' });
		if (ap.error) throw ap.error;
	});

	afterAll(async () => {
		if (otId) {
			for (const t of ['ot_status_history', 'ot_state_transitions', 'ot_approvals', 'domain_events']) await db.from(t).delete().eq('ot_id', otId);
			await db.from('ots').delete().eq('id', otId);
		}
		if (vbId) await db.from('vistos_buenos').delete().eq('id', vbId);
	});

	it('sin reconfirmar, no se compra papel', async () => {
		const r = await mover(otId, { to_status: 'paper_purchase' });
		expect(r.status).toBe(400);
		expect(r.json.code).toBe('REPRICE_REQUIRED');
	});

	it('un salto largo por encima de la compra de papel también se frena (B8)', async () => {
		const r = await mover(otId, { to_status: 'in_storage' });
		expect(r.status).toBe(400);
		expect(r.json.code).toBe('REPRICE_REQUIRED');
	});

	it('reconfirmado por el supervisor, pasa, y la bitácora dice quién y que fue reconfirmado', async () => {
		const r = await mover(otId, { to_status: 'paper_purchase', metadata: { reprice_approved: true } });
		expect(r.status).toBe(200);
		const { data: ot } = await db.from('ots').select('status').eq('id', otId).single();
		expect((ot as { status: string }).status).toBe('paper_purchase');
		const { data: hist } = await db
			.from('ot_status_history')
			.select('to_status, changed_by, metadata')
			.eq('ot_id', otId)
			.eq('to_status', 'paper_purchase')
			.order('created_at', { ascending: false })
			.limit(1)
			.single();
		const h = hist as { changed_by: string | null; metadata: Record<string, unknown> | null };
		expect(h.changed_by).toBe(sesion.id);
		expect(JSON.stringify(h.metadata)).toContain('reprice_approved');
	});
});
