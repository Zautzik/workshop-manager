/**
 * Una OT cancelada no aparece en ninguna lista de trabajo activo (B9).
 *
 * La cancelación es una marca (`cancelled_at`), no un estado, así que todo lo
 * que filtra por estado la seguía viendo: Planificación, la agenda de la
 * semana, Pre-Prensa, las pasadas abiertas, el cumplimiento, la bandeja, la
 * actividad de máquinas, el Resumen y las alertas de costo. Y Rentabilidad
 * sumaba su precio como si se hubiera vendido.
 *
 * Tres OT ZZTEST canceladas —una en Pre-Prensa, una en visto bueno con enlace
 * de cliente, una en producción con pasada abierta, bloque de agenda y costo—
 * y se llama cada ruta real contra la base local. Sólo escribe esas tres OT y
 * lo suyo, y lo borra al final. Sin `TEST_SUPABASE_URL` se saltea.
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
(globalThis as Record<string, unknown>).__canceladaSesion = sesion;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__canceladaSesion as { id: string; role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: s.id, email: 'suite@local', name: 'Suite cancelada', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);
type J = Record<string, any>;

async function call(mod: Promise<J>, method: 'GET' | 'POST', url: string, params: Record<string, string> = {}, body?: unknown) {
	const req = new NextRequest(new URL(`http://localhost${url}`), {
		method,
		...(body !== undefined ? { headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) } : {}),
	});
	const res: Response = await (await mod)[method](req, { params: Promise.resolve(params) });
	return { status: res.status, json: (await res.json().catch(() => ({}))) as J, text: '' };
}

describe.skipIf(!hayStack)('una OT cancelada sale de las listas activas (base local)', () => {
	const marca = `ZZTEST-B9-${Date.now()}`;
	const ot = { pre: '', vb: '', prod: '' };
	const numeros: string[] = [];
	const token = crypto.randomUUID();
	let machineId = '';
	let lotId = '';

	beforeAll(async () => {
		const { data: admin } = await db.from('user_roles').select('user_id').eq('role', 'admin').limit(1).single();
		sesion.id = (admin as { user_id: string }).user_id;
		machineId = ((await db.from('machines').select('id').limit(1).single()).data as { id: string }).id;
		lotId = ((await db.from('inventory_lots').select('id').gt('quantity_available', 10).limit(1).single()).data as { id: string }).id;
		const cancel = { cancelled_at: new Date().toISOString(), cancel_reason: 'ZZTEST el cliente se retiró', cancelled_by: sesion.id };
		const mk = async (suffix: string, extra: J) => {
			const n = `${marca}-${suffix}`;
			numeros.push(n);
			const r = await db.from('ots').insert({ ot_number: n, client_name: 'ZZTEST cliente', total_price: 900_000, deadline: new Date().toISOString().slice(0, 10), ...extra, ...cancel }).select('id').single();
			if (r.error) throw r.error;
			return (r.data as { id: string }).id;
		};
		ot.pre = await mk('PRE', { status: 'pre_press' });
		ot.vb = await mk('VB', { status: 'visto_bueno', share_token: token });
		ot.prod = await mk('PROD', { status: 'offset_printing', assigned_machine_id: machineId });
		// Lo que una OT en producción deja colgando al cancelarse. El costo supera
		// el precio a propósito: con el código viejo disparaba una alerta de costo.
		const today = new Date().toISOString();
		const s = await db.from('ot_machine_schedule').insert({ ot_id: ot.prod, machine_id: machineId, scheduled_start: today });
		if (s.error) throw s.error;
		const p = await db.from('ot_stage_reports').insert({ ot_id: ot.prod, workflow_step: 'offset_printing', hours: null });
		if (p.error) throw p.error;
		const c = await db.from('ot_cost_lines').insert({ ot_id: ot.prod, kind: 'actual', category: 'outsourced', description: 'ZZTEST tercerizado', quantity: 1, unit_cost: 1_200_000, source: 'correccion', ref_type: 'correccion' });
		if (c.error) throw c.error;
		// Mano de obra cargada al cerrar una pasada (lo que lee Mano de obra).
		const l = await db.from('ot_cost_lines').insert({ ot_id: ot.prod, kind: 'actual', category: 'labor', description: 'ZZTEST operador', quantity: 2, unit_cost: 10_000, source: 'correccion', ref_type: 'stage_pass', ref_id: crypto.randomUUID() });
		if (l.error) throw l.error;
		// Un parte de WhatsApp que llegó para la OT después de cancelarla.
		const ce = await db.from('capture_events').insert({ domain: 'production', event_type: 'end', channel: 'whatsapp', status: 'pending', ot_id: ot.prod, ot_number: `${marca}-PROD`, raw_message: 'ZZTEST fin', message_timestamp: today });
		if (ce.error) throw ce.error;
		const wa = await db.from('whatsapp_production_logs').insert({ ot_id: ot.prod, ot_number: `${marca}-PROD`, operator_phone: '+56900000000', raw_message: 'ZZTEST fin', message_type: 'end', review_status: 'pending' });
		if (wa.error) throw wa.error;
	});

	afterAll(async () => {
		const ids = Object.values(ot).filter(Boolean);
		if (ids.length === 0) return;
		for (const t of ['ot_cost_lines', 'ot_stage_reports', 'ot_machine_schedule', 'ot_status_history', 'ot_approvals', 'domain_events', 'capture_events', 'whatsapp_production_logs']) await db.from(t).delete().in('ot_id', ids);
		await db.from('ots').delete().in('id', ids);
	});

	const shows = (json: unknown) => numeros.some((n) => JSON.stringify(json).includes(n)) || Object.values(ot).some((id) => id && JSON.stringify(json).includes(id));

	const lists: [string, () => Promise<{ status: number; json: J }>][] = [
		['Planificación', () => call(import('@/app/api/planificacion/route'), 'GET', '/api/planificacion')],
		['Agenda de la semana', () => call(import('@/app/api/ot-schedule/week/route'), 'GET', `/api/ot-schedule/week?start=${new Date().toISOString().slice(0, 10)}`)],
		['Pre-Prensa', () => call(import('@/app/api/ots/pre-press/route'), 'GET', '/api/ots/pre-press')],
		['Pasadas abiertas', () => call(import('@/app/api/ots/open-passes/route'), 'GET', '/api/ots/open-passes')],
		['Cumplimiento', () => call(import('@/app/api/ots/fulfillment/route'), 'GET', '/api/ots/fulfillment')],
		['Bandeja', () => call(import('@/app/api/inbox/route'), 'GET', '/api/inbox')],
		['Hora de prensa', () => call(import('@/app/api/analytics/press-hour/route'), 'GET', '/api/analytics/press-hour')],
		['Resumen', () => call(import('@/app/api/analytics/resumen/route'), 'GET', '/api/analytics/resumen')],
		['Alertas de costo', () => call(import('@/app/api/cost-alerts/route'), 'GET', '/api/cost-alerts')],
		['Tablero (/api/ots)', () => call(import('@/app/api/ots/route'), 'GET', '/api/ots?board=true')],
	];

	for (const [name, run] of lists) {
		it(`${name}: no aparece`, async () => {
			const r = await run();
			expect(r.status, name).toBe(200);
			expect(shows(r.json), name).toBe(false);
		});
	}

	it('Rentabilidad: aparte, con ingreso $0 y su costo real', async () => {
		const r = await call(import('@/app/api/ots/cost-summary/route'), 'GET', `/api/ots/cost-summary?ot_id=${ot.prod}`);
		expect(r.status).toBe(200);
		const row = (r.json.data as J[]).find((x) => x.ot_id === ot.prod)!;
		expect(row.cancelled).toBe(true);
		expect(row.cancel_reason).toContain('se retiró');
		expect(row.revenue).toBe(0);
		expect(row.actual_cost).toBe(1_220_000); // tercerizado 1.200.000 + mano de obra 2 × 10.000
	});

	// La actividad de máquinas sólo devuelve conteos: se compara el «activas
	// ahora» de la máquina de prueba con lo que dice la base sin canceladas.
	it('Actividad de máquinas: la OT cancelada no cuenta como activa en su máquina', async () => {
		const prod = ['guillotine_first_cut', 'offset_printing', 'digital_printing', 'die_cutting', 'guillotine_final_cut', 'workshop', 'workshop_revision'];
		const { count } = await db.from('ots').select('id', { count: 'exact', head: true }).eq('assigned_machine_id', machineId).in('status', prod).is('cancelled_at', null);
		const r = await call(import('@/app/api/machines/activity/route'), 'GET', '/api/machines/activity');
		expect(r.status).toBe(200);
		const row = (r.json.machines as J[]).find((m) => m.machine_id === machineId)!;
		expect(row.current_active).toBe(count ?? 0);
	});

	it('Planta en vivo: la máquina no muestra la OT cancelada como su trabajo actual', async () => {
		const { data, error } = await db.from('planta_live').select('machine_id, active_ot').eq('machine_id', machineId).single();
		expect(error).toBeNull();
		expect((data as J).active_ot?.id ?? null).not.toBe(ot.prod);
	});

	it('Mano de obra: la OT cancelada aparece con ingreso $0 y marcada', async () => {
		const r = await call(import('@/app/api/analytics/labor-margin/route'), 'GET', `/api/analytics/labor-margin?ot_id=${ot.prod}`);
		expect(r.status).toBe(200);
		const row = (r.json.rows as J[]).find((x) => x.ot_id === ot.prod)!;
		expect(row.total_labor_cost).toBe(20_000);
		expect(row.revenue).toBe(0);
		expect(row.cancelled).toBe(true);
	});

	it('Capturas: el parte de una OT cancelada llega marcado «cancelada» con el motivo', async () => {
		const r = await call(import('@/app/api/captures/route'), 'GET', '/api/captures?status=pending');
		expect(r.status).toBe(200);
		const row = (r.json.data as J[]).find((x) => x.ot_id === ot.prod)!;
		expect(row.ot_cancelled).toBe(true);
		expect(row.ot_cancel_reason).toContain('se retiró');
		expect((r.json.data as J[]).filter((x) => x.ot_id !== ot.prod).every((x) => x.ot_cancelled === false)).toBe(true);
	});

	it('WhatsApp: el parte por revisar de una OT cancelada llega marcado «cancelada»', async () => {
		const r = await call(import('@/app/api/whatsapp/logs/route'), 'GET', '/api/whatsapp/logs?status=pending&type=end&limit=50');
		expect(r.status).toBe(200);
		const row = (r.json.data as J[]).find((x) => x.ot_id === ot.prod)!;
		expect(row.ot_cancelled).toBe(true);
		expect(row.ot_cancel_reason).toContain('se retiró');
	});

	it('Escanear: no saca papel para una OT cancelada', async () => {
		const { encodeLotQR } = await import('@/lib/traceability');
		const before = ((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available;
		const r = await call(import('@/app/api/lots/scan/route'), 'POST', '/api/lots/scan', {}, { qr: encodeLotQR(lotId), ot_id: ot.prod, quantity: 5, stage: 'offset_printing' });
		expect(r.status).toBe(409);
		expect(r.json.code).toBe('OT_CANCELADA');
		const after = ((await db.from('inventory_lots').select('quantity_available').eq('id', lotId).single()).data as J).quantity_available;
		expect(after).toBe(before);
	});

	it('El enlace del cliente: no se aprueba una prueba de un pedido cancelado', async () => {
		const r = await call(import('@/app/api/track/[token]/approval/route'), 'POST', `/api/track/${token}/approval`, { token }, { decision: 'approved', approverName: 'Cliente ZZTEST', proofedOn: 'pdf' });
		expect(r.status).toBe(409);
		const { count } = await db.from('ot_approvals').select('id', { count: 'exact', head: true }).eq('ot_id', ot.vb);
		expect(count).toBe(0);
	});
});
