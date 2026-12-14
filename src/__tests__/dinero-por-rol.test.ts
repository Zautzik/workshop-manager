/**
 * Un técnico no ve dinero (B4 de plan.md, 2026-11-30).
 *
 * La matriz de roles (scripts/role-matrix.mjs) mostró rutas abiertas al
 * técnico —o a todos— que devolvían costos y precios: el costo de cada lote y
 * de cada movimiento, el costo presupuestado de cada operación, el precio y el
 * margen de cada OT, el costo de energía y depreciación de cada máquina. La
 * regla de plan.md: «un técnico no ve dinero»; RR.HH. ve sólo lo suyo.
 *
 * Llama cada manejador real contra la base local, como técnico y como
 * supervisor, y busca en toda la respuesta (también en lo anidado) cualquier
 * campo de dinero. Sólo lee. Sin `TEST_SUPABASE_URL` se saltea.
 */
import { describe, it, expect, beforeAll, vi } from 'vitest';
import { NextRequest, NextResponse } from 'next/server';
import { createClient } from '@supabase/supabase-js';
import { MONEY_KEYS } from '@/lib/money-visibility';

const URL_LOCAL = process.env.TEST_SUPABASE_URL ?? '';
const KEY_LOCAL = process.env.TEST_SUPABASE_SERVICE_ROLE_KEY ?? '';
const hayStack = Boolean(URL_LOCAL && KEY_LOCAL);
if (hayStack) {
	const host = new URL(URL_LOCAL).hostname;
	if (host !== '127.0.0.1' && host !== 'localhost') throw new Error(`TEST_SUPABASE_URL apunta a ${host}: sólo el stack local.`);
	process.env.NEXT_PUBLIC_SUPABASE_URL = URL_LOCAL;
	process.env.SUPABASE_SERVICE_ROLE_KEY = KEY_LOCAL;
}

const quien = { role: 'technician' };
(globalThis as Record<string, unknown>).__dineroRol = quien;

vi.mock('@/lib/api-middleware', () => ({
	requireAuth: async (roles?: string | string[]) => {
		const s = (globalThis as Record<string, any>).__dineroRol as { role: string };
		if (roles) {
			const lista = Array.isArray(roles) ? roles : [roles];
			if (!lista.includes(s.role)) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
		}
		return { id: '00000000-0000-4000-8000-000000000001', email: 'probe@local', name: 'probe', role: s.role };
	},
	hasRole: (role: string | null, roles: string[]) => !!role && roles.includes(role),
	isAuthError: (v: unknown) => v instanceof NextResponse,
}));

const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);

async function get(mod: Promise<Record<string, any>>, url: string, params: Record<string, string> = {}) {
	const res: Response = await (await mod).GET(new NextRequest(new URL(`http://localhost${url}`)), { params: Promise.resolve(params) });
	return { status: res.status, json: await res.json().catch(() => null) };
}

/** Every money key found anywhere in the response, with a value. */
function moneyIn(v: unknown, found = new Set<string>()): Set<string> {
	if (Array.isArray(v)) v.forEach((x) => moneyIn(x, found));
	else if (v && typeof v === 'object') {
		for (const [k, x] of Object.entries(v)) {
			if (MONEY_KEYS.has(k) && x !== null && x !== undefined) found.add(k);
			moneyIn(x, found);
		}
	}
	return found;
}

describe.skipIf(!hayStack)('dinero por rol (base local)', () => {
	const ids = { lot: '', ot: '', machine: '' };
	beforeAll(async () => {
		ids.lot = ((await db.from('inventory_lots').select('id').not('unit_cost', 'is', null).limit(1).single()).data as { id: string }).id;
		ids.ot = ((await db.from('ot_operations').select('ot_id').not('total_cost', 'is', null).limit(1).single()).data as { ot_id: string }).ot_id;
		ids.machine = ((await db.from('machines').select('id').not('energy_cost_per_hr', 'is', null).limit(1).maybeSingle()).data as { id: string } | null)?.id
			?? ((await db.from('machines').select('id').limit(1).single()).data as { id: string }).id;
	});

	const routes: [string, () => Promise<{ status: number; json: unknown }>][] = [
		['inventory/lots', () => get(import('@/app/api/inventory/lots/route'), '/api/inventory/lots')],
		['lots/[id]', () => get(import('@/app/api/lots/[id]/route'), `/api/lots/${ids.lot}`, { id: ids.lot })],
		['inventory/movements', () => get(import('@/app/api/inventory/movements/route'), '/api/inventory/movements')],
		['inventory/items', () => get(import('@/app/api/inventory/items/route'), '/api/inventory/items')],
		['ots', () => get(import('@/app/api/ots/route'), '/api/ots')],
		['ots/[id]/operations', () => get(import('@/app/api/ots/[id]/operations/route'), `/api/ots/${ids.ot}/operations`, { id: ids.ot })],
		['ots/history', () => get(import('@/app/api/ots/history/route'), '/api/ots/history')],
		['machines/[id]', () => get(import('@/app/api/machines/[id]/route'), `/api/machines/${ids.machine}`, { id: ids.machine })],
	];

	for (const [name, call] of routes) {
		it(`${name}: el técnico no recibe dinero; el supervisor sí lo sigue recibiendo`, async () => {
			quien.role = 'technician';
			const t = await call();
			expect(t.status, `${name} como técnico`).toBe(200);
			expect([...moneyIn(t.json)], `${name} como técnico`).toEqual([]);

			quien.role = 'supervisor';
			const s = await call();
			expect(s.status).toBe(200);
			// The supervisor still gets money where the data has it (the screens need it).
			if (['inventory/lots', 'lots/[id]', 'ots/[id]/operations'].includes(name)) expect(moneyIn(s.json).size, name).toBeGreaterThan(0);
		});
	}

	// Q11 (2026-12-04): Abastecimiento compra y recibe, así que ve lo que cuesta
	// cada lote; lo que se vende sigue cerrado por rol, no por filtro de dinero.
	it('Abastecimiento recibe el costo de los lotes, y nada de dinero de OT ni de máquinas', async () => {
		quien.role = 'abastecimiento';
		for (const [name, call] of routes) {
			const r = await call();
			if (name.startsWith('ots') || name.startsWith('machines')) {
				// Entre o no, no se lleva precio, margen ni costo de máquina.
				expect([200, 403], name).toContain(r.status);
				expect([...moneyIn(r.json)], name).toEqual([]);
			} else {
				expect(r.status, name).toBe(200);
				if (['inventory/lots', 'lots/[id]'].includes(name)) expect(moneyIn(r.json).has('unit_cost'), name).toBe(true);
			}
		}
	});
});
