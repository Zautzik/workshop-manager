import { describe, it, expect } from 'vitest';
import { readFileSync } from 'node:fs';
import * as XLSX from 'xlsx';
import { Constants } from '@/integrations/supabase/types';
import { ENGINE_CATALOG_KEYS } from '@/lib/costing-resolver';
import { readDate, readNumber, readRut, readBool } from '@/lib/master-data/parse';
import {
	CONTRACT_TYPES,
	ENGINE_KEY_ROWS,
	LISTS,
	MACHINE_TYPES,
	SUPPLIER_CATEGORIES,
	USAGE_UNITS,
	listById,
	upsert,
} from '@/lib/master-data/lists';
import { buildSql, buildTemplate, detectList, readList, DATA_SHEET } from '@/lib/master-data/workbook';

/**
 * D2 of plan.md: the shop's master data arrives in spreadsheets filled by
 * people in Chile. These tests pin what a person would actually type, and keep
 * the template in step with the database and the costing engine.
 */

/** A workbook with the given header and rows in «Datos». */
function sheet(header: string[], ...rows: unknown[][]) {
	const wb = XLSX.utils.book_new();
	XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet([header, ...rows]), DATA_SHEET);
	return wb;
}

describe('reading cells the way they are typed in Chile', () => {
	it('numbers: dot for thousands, comma for decimals', () => {
		expect(readNumber('1.234,5')).toEqual({ ok: true, value: 1234.5 });
		expect(readNumber('85.000')).toEqual({ ok: true, value: 85000 });
		expect(readNumber('$ 1.250.000')).toEqual({ ok: true, value: 1250000 });
		expect(readNumber('12.5')).toEqual({ ok: true, value: 12.5 });
		expect(readNumber(6500)).toEqual({ ok: true, value: 6500 });
		expect(readNumber('seis mil').ok).toBe(false);
		expect(readNumber('3,5', { integer: true }).ok).toBe(false);
	});

	it('dates: Excel dates, 15-03-2024, 15/03/2024, 2024-03-15', () => {
		expect(readDate('15-03-2024')).toEqual({ ok: true, value: '2024-03-15' });
		expect(readDate('5/3/2024')).toEqual({ ok: true, value: '2024-03-05' });
		expect(readDate('2024-03-15')).toEqual({ ok: true, value: '2024-03-15' });
		expect(readDate(45366)).toEqual({ ok: true, value: '2024-03-15' }); // Excel serial
		expect(readDate('31-02-2024').ok).toBe(false);
	});

	it('RUT: any common spelling, check digit verified', () => {
		expect(readRut('76.543.210-3')).toEqual({ ok: true, value: '76543210-3' });
		expect(readRut('765432103')).toEqual({ ok: true, value: '76543210-3' });
		const wrong = readRut('76.543.210-4');
		expect(wrong.ok).toBe(false);
		if (!wrong.ok) expect(wrong.error).toMatch(/dígito verificador/);
	});

	it('yes/no in the forms people use', () => {
		for (const y of ['sí', 'Si', 'x', 'SI']) expect(readBool(y)).toEqual({ ok: true, value: true });
		expect(readBool('no')).toEqual({ ok: true, value: false });
		expect(readBool('quizás').ok).toBe(false);
	});
});

describe('the templates stay in step with the database and the engine', () => {
	it('every key the costing engine reads comes pre-filled in the tarifas template', () => {
		for (const k of ENGINE_CATALOG_KEYS) expect(ENGINE_KEY_ROWS[k], k).toBeDefined();
		const prefilled = listById('tarifas')!.prefill!.map((r) => r.catalog_key);
		expect(new Set(prefilled)).toEqual(new Set(ENGINE_CATALOG_KEYS));
	});

	it('machine types, usage units and contract types are exactly the database enums', () => {
		expect(new Set(Object.values(MACHINE_TYPES))).toEqual(new Set(Constants.public.Enums.machine_type));
		expect(new Set(Object.values(USAGE_UNITS))).toEqual(new Set(Constants.public.Enums.machine_usage_unit));
		expect(new Set(Object.values(CONTRACT_TYPES))).toEqual(new Set(Constants.public.Enums.employment_contract_type));
	});

	it('supplier categories are the ones the baseline ships', () => {
		const config = readFileSync('supabase/baseline/03_config.sql', 'utf8');
		const shipped = [...config.matchAll(/INSERT INTO public\."supplier_categories" \([^)]*\) VALUES \('[^']*', '([^']*)'/g)].map((m) => m[1]);
		expect(shipped.length).toBe(10);
		expect(new Set(SUPPLIER_CATEGORIES)).toEqual(new Set(shipped));
	});

	it('a blank template is recognised as its own list, and reads with no rows and no errors', () => {
		for (const l of LISTS) {
			const wb = XLSX.read(XLSX.write(buildTemplate(l), { type: 'buffer', bookType: 'xlsx' }));
			expect(detectList(wb)?.id, l.id).toBe(l.id);
			const r = readList(wb, l);
			expect(r.problems.filter((p) => p.level === 'error'), l.id).toEqual([]);
			expect(r.rows).toEqual([]);
		}
	});
});

describe('checking a filled list', () => {
	const clientes = listById('clientes')!;
	const H = ['Razón social *', 'RUT *', 'Giro', 'Código región', 'Código comuna'];

	it('a good row loads; a client without giro loads with a warning', () => {
		const r = readList(sheet(H, ['Alimentos del Sur SpA', '76.543.210-3', 'Alimentos', 13, 13101], ['Ferretería Malloco', '96.511.460-2']), clientes);
		expect(r.rows).toHaveLength(2);
		expect(r.problems.filter((p) => p.level === 'error')).toEqual([]);
		expect(r.problems.filter((p) => p.level === 'aviso').map((p) => p.row)).toEqual([3, 3, 3]);
	});

	it('Excel dropping the leading zero of a comuna code is undone', () => {
		const r = readList(sheet(H, ['Pesquera Norte', '76.543.210-3', 'Pesca', 1, 1101]), clientes);
		expect(r.rows[0].comuna_code).toBe('01101');
		expect(r.rows[0].region_code).toBe('1');
	});

	it('errors point at the row and column, and stop only that row', () => {
		const r = readList(sheet(H, ['Uno', '76.543.210-4'], ['', '96.511.460-2'], ['Tres', '76.543.210-3', 'x', 13, 5101]), clientes);
		const errors = r.problems.filter((p) => p.level === 'error');
		expect(errors.map((e) => [e.row, e.column])).toEqual([
			[2, 'RUT'],
			[3, 'Razón social'],
			[4, 'Código comuna'],
		]);
		expect(r.rows).toEqual([]);
	});

	it('a giro too long is one error, not also «sin giro»', () => {
		const r = readList(sheet(H, ['A', '76.543.210-3', 'x'.repeat(41), 13, 13101]), clientes);
		expect(r.problems.map((p) => [p.level, p.column])).toEqual([['error', 'Giro']]);
	});

	it('the same RUT twice in one file is an error on the second row', () => {
		const r = readList(sheet(H, ['A', '76.543.210-3'], ['B', '76543210-3']), clientes);
		expect(r.problems.find((p) => p.level === 'error')).toMatchObject({ row: 3, message: expect.stringMatching(/repetido.*fila 2/) });
		expect(r.rows).toHaveLength(1);
	});

	it('a missing required column is reported once, for the file', () => {
		const r = readList(sheet(['Razón social', 'Giro'], ['A', 'x']), clientes);
		expect(r.problems).toEqual([expect.objectContaining({ row: 1, column: 'RUT', level: 'error' })]);
	});

	it('tarifas: an engine key left blank is skipped with a warning; a wrong unit is an error', () => {
		const tarifas = listById('tarifas')!;
		const head = ['Clave', 'Nombre *', 'Categoría *', 'Unidad *', 'Valor'];
		const r = readList(
			sheet(head, ['offset_4c', 'Offset 4 colores', 'Impresión', 'hrs', '85.000'], ['offset_1c', 'Offset 1 color', 'Impresión', 'hrs', ''], ['barniz', 'Barniz UV', 'Tinta', 'kg', 25000]),
			tarifas,
		);
		expect(r.rows.map((x) => x.catalog_key)).toEqual(['offset_4c']);
		expect(r.problems).toContainEqual(expect.objectContaining({ row: 3, level: 'aviso' }));
		expect(r.problems).toContainEqual(expect.objectContaining({ row: 4, level: 'error', column: 'Unidad' }));
		// …and every engine key with no row at all is listed once, for the file —
		// not the three that are in it (blank or wrong still means «present»).
		const missing = r.problems.filter((p) => p.row === 0);
		expect(missing).toHaveLength(ENGINE_CATALOG_KEYS.length - 3);
		expect(missing.map((p) => p.message).join()).not.toMatch(/clave (offset_4c|offset_1c|barniz)\)/);
	});

	it('personal: a rate needs its start date; without a rate the hours cost $0 (warning)', () => {
		const personal = listById('personal')!;
		const head = ['Código *', 'Nombre completo *', 'Área *', 'Fecha de ingreso', 'Tipo de contrato', 'Valor hora', 'Valor hora desde'];
		const r = readList(
			sheet(head, ['EMP-1', 'Ana Pérez', 'Corte', '01-03-2024', 'Jornada completa', '6.500', '01-03-2024'], ['EMP-2', 'Luis Soto', 'corte', '', '', 7000, ''], ['EMP-3', 'Eva Díaz', 'Terminaciones']),
			personal,
		);
		expect(r.rows.map((x) => x.employee_code)).toEqual(['EMP-1', 'EMP-3']);
		expect(r.problems).toContainEqual(expect.objectContaining({ row: 3, column: 'Valor hora desde', level: 'error' }));
		expect(r.problems).toContainEqual(expect.objectContaining({ row: 4, column: 'Valor hora', level: 'aviso' }));
	});
});

describe('review fixes (2026-11-30)', () => {
	it('real Excel date cells come back as the calendar day that was typed', () => {
		const ws = XLSX.utils.aoa_to_sheet([['Código *', 'Nombre completo *', 'Área *', 'Fecha de ingreso'], ['E1', 'Ana', 'Corte', new Date(2024, 2, 15)]], { cellDates: true });
		const wb = XLSX.utils.book_new();
		XLSX.utils.book_append_sheet(wb, ws, DATA_SHEET);
		const back = XLSX.read(XLSX.write(wb, { type: 'buffer', bookType: 'xlsx' }), { cellDates: true });
		expect(readList(back, listById('personal')!).rows[0].hire_date).toBe('2024-03-15');
	});

	it('a phone must have the digits of a phone', () => {
		const head = ['Código *', 'Nombre completo *', 'Área *', 'Teléfono'];
		const r = readList(sheet(head, ['E1', 'Ana', 'Corte', '+56 9 1234 5678'], ['E2', 'Luis', 'Corte', 'anexo 12']), listById('personal')!);
		expect(r.rows.map((x) => x.phone)).toEqual(['+56 9 1234 5678']);
		expect(r.problems).toContainEqual(expect.objectContaining({ row: 3, column: 'Teléfono', level: 'error' }));
	});

	it('machines and suppliers are found whatever the case, so a reload does not duplicate them', () => {
		const m = readList(sheet(['Nombre *', 'Tipo *'], ['Heidelberg SM 74', 'prensa offset']), listById('maquinas')!);
		expect(buildSql([m], 'x')).toContain(`lower(name) = lower('Heidelberg SM 74')`);
		const s = readList(sheet(['Nombre *'], ['Papeles Andinos']), listById('proveedores')!);
		expect(buildSql([s], 'x')).toContain(`lower(supplier_name) = lower('Papeles Andinos')`);
	});

	it('a value containing $$ cannot break out of the guard block', () => {
		const tro = readList(sheet(['Código *', 'Nombre *', 'RUT del cliente'], ['T-$$1', 'x', '76.543.210-3']), listById('troqueles')!);
		const sql = buildSql([tro], 'x');
		const guard = sql.split('\n').find((l) => l.startsWith('DO '))!;
		const tag = /^DO (\$\w*\$)/.exec(guard)![1];
		expect(tag).not.toBe('$$');
		expect(guard.endsWith(`END ${tag};`)).toBe(true);
		expect(guard.split(tag)).toHaveLength(3); // opens and closes once, nothing in between ends it
	});

	it('a changed hire date stops the load instead of adding a second contract', () => {
		const p = readList(sheet(['Código *', 'Nombre completo *', 'Área *', 'Fecha de ingreso', 'Tipo de contrato'], ['E1', 'Ana', 'Corte', '01-03-2024', 'Jornada completa']), listById('personal')!);
		expect(buildSql([p], 'x')).toMatch(/ya tiene un contrato con otra fecha de inicio/);
	});
});

describe('the SQL', () => {
	it('upsert writes only filled values and is safe with quotes', () => {
		const sql = upsert('clients', `rut = '1-9'`, { name: `'O''Higgins Ltda'`, giro: null });
		expect(sql).toContain(`UPDATE public.clients SET name = 'O''Higgins Ltda' WHERE rut = '1-9';`);
		expect(sql).toContain(`INSERT INTO public.clients (name) SELECT 'O''Higgins Ltda' WHERE NOT EXISTS`);
		expect(sql).not.toContain('giro');
	});

	it('loads lists in dependency order whatever order the files came in', () => {
		const tro = readList(sheet(['Código *', 'Nombre *', 'RUT del cliente'], ['T-1', 'Estuche', '76.543.210-3']), listById('troqueles')!);
		const cli = readList(sheet(['Razón social *', 'RUT *'], ['A', '76.543.210-3']), listById('clientes')!);
		const sql = buildSql([tro, cli], '2026-11-30');
		expect(sql.indexOf('public.clients (')).toBeLessThan(sql.indexOf('public.dies ('));
		expect(sql).toMatch(/RAISE EXCEPTION 'Troquel %: no hay un cliente con RUT %'/);
		expect(sql).not.toMatch(/\bBEGIN;|\bCOMMIT;/);
	});
});
