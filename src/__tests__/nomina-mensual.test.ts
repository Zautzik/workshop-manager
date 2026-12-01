/**
 * La nómina del mes se puede calcular (`calculate_monthly_payroll`).
 *
 * Fallaba siempre en staging con «column reference "employee_id" is
 * ambiguous»: la función devuelve columnas que se llaman igual que las de sus
 * propias consultas internas (employee_id, base_pay, overtime_pay…) y PL/pgSQL
 * no sabe si un nombre suelto es la columna de salida o la de la tabla.
 * Hallado por el auditor de esta sesión (C1, 2026-11-30); la nómina no está en
 * el piloto, pero una función rota es una función rota.
 *
 * Contra la base local, con los turnos y valores hora de la copia de staging.
 * Sólo lee. Sin `TEST_SUPABASE_URL` se saltea.
 */
import { describe, it, expect } from 'vitest';
import { createClient } from '@supabase/supabase-js';

const URL_LOCAL = process.env.TEST_SUPABASE_URL ?? '';
const KEY_LOCAL = process.env.TEST_SUPABASE_SERVICE_ROLE_KEY ?? '';
const hayStack = Boolean(URL_LOCAL && KEY_LOCAL);
if (hayStack) {
	const host = new URL(URL_LOCAL).hostname;
	if (host !== '127.0.0.1' && host !== 'localhost') throw new Error(`TEST_SUPABASE_URL apunta a ${host}: sólo el stack local.`);
}
const db = hayStack ? createClient(URL_LOCAL, KEY_LOCAL, { auth: { persistSession: false } }) : (null as never);

type Row = {
	employee_id: string;
	employee_name: string;
	regular_hours: number;
	base_pay: number;
	overtime_pay: number;
	night_differential: number;
	weekend_differential: number;
	incentives: number;
	gross_pay: number;
	assignments_count: number;
};

describe.skipIf(!hayStack)('calculate_monthly_payroll (base local)', () => {
	it('calcula octubre 2026 sin error, con horas y pago para quien tuvo turnos', async () => {
		const { data, error } = await db.rpc('calculate_monthly_payroll', { p_year: 2026, p_month: 10 });
		expect(error?.message ?? null).toBeNull();
		const rows = (data ?? []) as Row[];
		expect(rows.length).toBeGreaterThan(0);
		expect(rows.some((r) => Number(r.regular_hours) > 0 && Number(r.base_pay) > 0)).toBe(true);
	});

	it('el bruto de cada persona es la suma de sus partes', async () => {
		const { data } = await db.rpc('calculate_monthly_payroll', { p_year: 2026, p_month: 10 });
		for (const r of (data ?? []) as Row[]) {
			const parts = [r.base_pay, r.overtime_pay, r.night_differential, r.weekend_differential, r.incentives].reduce((s, x) => s + Number(x), 0);
			expect(Number(r.gross_pay), r.employee_name).toBeCloseTo(parts, 2);
		}
	});

	it('filtrada por una persona devuelve sólo esa persona', async () => {
		const { data: all } = await db.rpc('calculate_monthly_payroll', { p_year: 2026, p_month: 10 });
		const one = ((all ?? []) as Row[])[0];
		const { data, error } = await db.rpc('calculate_monthly_payroll', { p_year: 2026, p_month: 10, p_employee_id: one.employee_id });
		expect(error?.message ?? null).toBeNull();
		expect(((data ?? []) as Row[]).map((r) => r.employee_id)).toEqual([one.employee_id]);
	});

	it('un mes imposible se rechaza con un mensaje claro', async () => {
		const { error } = await db.rpc('calculate_monthly_payroll', { p_year: 2026, p_month: 13 });
		expect(error?.message).toMatch(/Invalid month/);
	});
});
