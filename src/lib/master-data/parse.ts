/**
 * Reading one cell of a master-data spreadsheet (D2 of plan.md).
 *
 * The spreadsheets are filled by people in Chile, in Excel: numbers arrive as
 * real numbers or as text in the Chilean style («1.234,5»), dates as Excel
 * dates or as «15-03-2024», yes/no as «sí», «x», «no». Each reader returns a
 * value or an error message in Spanish, never throws: the loader collects
 * every problem of the file in one pass so the owner fixes them all at once.
 */

import { normalizeRut, isValidRut } from '@/lib/dte/validate';

export type Cell = string | number | boolean | Date | null | undefined;
export type Read<T> = { ok: true; value: T | null } | { ok: false; error: string };

const ok = <T>(value: T | null): Read<T> => ({ ok: true, value });
const fail = (error: string): Read<never> => ({ ok: false, error });

/** Lowercase, no accents, single spaces: for matching headers and choices. */
export function fold(s: string): string {
	return s
		.normalize('NFD')
		.replace(/[̀-ͯ]/g, '')
		.toLowerCase()
		.replace(/\s+/g, ' ')
		.trim();
}

function isBlank(c: Cell): boolean {
	return c === null || c === undefined || (typeof c === 'string' && c.trim() === '');
}

export function readText(c: Cell, max?: number): Read<string> {
	if (isBlank(c)) return ok(null);
	const s = (c instanceof Date ? c.toISOString().slice(0, 10) : String(c)).trim();
	if (max && s.length > max) return fail(`tiene ${s.length} caracteres; el máximo es ${max}`);
	return ok(s);
}

/**
 * «1.234,5» → 1234.5 · «1234.5» → 1234.5 · «1.234» → 1234 · «$ 85.000» → 85000.
 * A comma is always the decimal mark (Chilean usage). Without a comma, dots
 * grouping exactly three digits are thousands; any other dot is a decimal.
 */
export function readNumber(c: Cell, opts: { min?: number; max?: number; integer?: boolean } = {}): Read<number> {
	if (isBlank(c)) return ok(null);
	let n: number;
	if (typeof c === 'number') n = c;
	else if (typeof c === 'boolean' || c instanceof Date) return fail('no es un número');
	else {
		let s = String(c).replace(/[$\s]/g, '').replace(/clp/i, '');
		if (s.includes(',')) s = s.replace(/\./g, '').replace(',', '.');
		else if (/^-?\d{1,3}(\.\d{3})+$/.test(s)) s = s.replace(/\./g, '');
		if (!/^-?\d+(\.\d+)?$/.test(s)) return fail(`«${String(c).trim()}» no es un número`);
		n = Number(s);
	}
	if (!Number.isFinite(n)) return fail('no es un número');
	if (opts.integer && !Number.isInteger(n)) return fail(`${n} tiene decimales; va un número entero`);
	if (opts.min !== undefined && n < opts.min) return fail(`${n} es menor que ${opts.min}`);
	if (opts.max !== undefined && n > opts.max) return fail(`${n} es mayor que ${opts.max}`);
	return ok(n);
}

/** Excel date, Date, «15-03-2024», «15/03/2024» or «2024-03-15» → «2024-03-15». */
export function readDate(c: Cell): Read<string> {
	if (isBlank(c)) return ok(null);
	const iso = (y: number, m: number, d: number): Read<string> => {
		const dt = new Date(Date.UTC(y, m - 1, d));
		if (dt.getUTCFullYear() !== y || dt.getUTCMonth() !== m - 1 || dt.getUTCDate() !== d) return fail('no es una fecha válida');
		if (y < 1950 || y > 2100) return fail(`el año ${y} no parece correcto`);
		return ok(`${y}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`);
	};
	if (c instanceof Date) {
		if (Number.isNaN(c.getTime())) return fail('no es una fecha válida');
		// Excel dates read with cellDates carry the local midnight; use the
		// calendar day the person typed, not its UTC shift.
		return iso(c.getFullYear(), c.getMonth() + 1, c.getDate());
	}
	if (typeof c === 'number') {
		// Excel serial date (1900 system): day 25569 is 1970-01-01.
		const d = new Date(Math.round((c - 25569) * 86400 * 1000));
		return iso(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate());
	}
	const s = String(c).trim();
	let m = /^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})$/.exec(s);
	if (m) return iso(Number(m[3]), Number(m[2]), Number(m[1]));
	m = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(s);
	if (m) return iso(Number(m[1]), Number(m[2]), Number(m[3]));
	return fail(`«${s}» no es una fecha (va como 15-03-2024)`);
}

const YES = new Set(['si', 's', 'x', 'yes', 'y', 'true', '1', 'verdadero']);
const NO = new Set(['no', 'n', 'false', '0', 'falso']);

export function readBool(c: Cell): Read<boolean> {
	if (isBlank(c)) return ok(null);
	if (typeof c === 'boolean') return ok(c);
	const f = fold(String(c));
	if (YES.has(f)) return ok(true);
	if (NO.has(f)) return ok(false);
	return fail(`«${String(c).trim()}»: va «sí» o «no»`);
}

/** A choice from a list of Spanish labels → its stored value. */
export function readChoice<V extends string>(c: Cell, choices: Record<string, V>): Read<V> {
	if (isBlank(c)) return ok(null);
	const f = fold(String(c));
	for (const [label, value] of Object.entries(choices)) {
		if (fold(label) === f || fold(value) === f) return ok(value);
	}
	return fail(`«${String(c).trim()}» no es una opción; van: ${Object.keys(choices).join(', ')}`);
}

/** RUT with its check digit verified → «76543210-3». */
export function readRut(c: Cell): Read<string> {
	if (isBlank(c)) return ok(null);
	const raw = String(c).trim();
	const n = normalizeRut(raw);
	if (!n) return fail(`«${raw}» no es un RUT (va como 76.543.210-3)`);
	if (!isValidRut(n)) return fail(`«${raw}»: el dígito verificador no corresponde`);
	return ok(n);
}

export function readEmail(c: Cell): Read<string> {
	const t = readText(c, 200);
	if (!t.ok || t.value === null) return t;
	return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(t.value) ? ok(t.value.toLowerCase()) : fail(`«${t.value}» no es un correo`);
}
