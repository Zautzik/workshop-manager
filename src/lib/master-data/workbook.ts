/**
 * Spreadsheets in and out for the master-data lists (D2 of plan.md).
 *
 * A template has two sheets: «Datos» (one header row, then one row per item)
 * and «Instrucciones» (what goes in each column). Reading finds the columns
 * by their header text — accents, case and a trailing «*» do not matter — so
 * moving a column or adding a notes column of your own does not break it.
 */

import * as XLSX from 'xlsx';
import { fold, type Cell } from './parse';
import { LISTS, type ListDef, type Problem, type Row, type Value } from './lists';

export const DATA_SHEET = 'Datos';
export const HELP_SHEET = 'Instrucciones';

export interface ReadResult {
	list: ListDef;
	rows: Row[];
	/** Excel row number of each entry of `rows`. */
	lines: number[];
	problems: Problem[];
}

/** The blank template of one list (the tarifas come pre-filled). */
export function buildTemplate(list: ListDef): XLSX.WorkBook {
	const wb = XLSX.utils.book_new();
	const header = list.columns.map((c) => (c.required ? `${c.header} *` : c.header));
	const body = (list.prefill ?? []).map((r) => list.columns.map((c) => (r[c.field] ?? '') as string | number | boolean));
	const data = XLSX.utils.aoa_to_sheet([header, ...body]);
	data['!cols'] = list.columns.map((c) => ({ wch: Math.max(12, Math.min(40, c.header.length + 4)) }));
	XLSX.utils.book_append_sheet(wb, data, DATA_SHEET);

	const help = XLSX.utils.aoa_to_sheet([
		[list.title],
		[`Revisa y firma: ${list.owner}. Una fila por ítem; las columnas con * son obligatorias.`],
		['Una celda en blanco no borra nada de lo que ya está en el sistema.'],
		[],
		['Columna', 'Obligatoria', 'Qué va', 'Ejemplo'],
		...list.columns.map((c) => [c.header, c.required ? 'sí' : '', c.help, c.example ?? '']),
	]);
	help['!cols'] = [{ wch: 30 }, { wch: 12 }, { wch: 90 }, { wch: 28 }];
	XLSX.utils.book_append_sheet(wb, help, HELP_SHEET);
	return wb;
}

/** Find which list a workbook is, by its header row. */
export function detectList(wb: XLSX.WorkBook): ListDef | null {
	const sheet = wb.Sheets[DATA_SHEET] ?? wb.Sheets[wb.SheetNames[0]];
	if (!sheet) return null;
	const header = (XLSX.utils.sheet_to_json<Cell[]>(sheet, { header: 1, blankrows: false })[0] ?? []).map((h) => fold(String(h ?? '').replace(/\*/g, '')));
	let best: ListDef | null = null;
	let bestScore = 0;
	for (const l of LISTS) {
		const required = l.columns.filter((c) => c.required).map((c) => fold(c.header));
		if (!required.every((h) => header.includes(h))) continue;
		const score = l.columns.filter((c) => header.includes(fold(c.header))).length;
		if (score > bestScore) [best, bestScore] = [l, score];
	}
	return best;
}

/** Read and check one list. Never throws on bad data: everything goes to `problems`. */
export function readList(wb: XLSX.WorkBook, list: ListDef): ReadResult {
	const problems: Problem[] = [];
	const add = (row: number, message: string, level: 'error' | 'aviso' = 'error', column?: string) =>
		problems.push({ list: list.id, row, column, message, level });

	const sheet = wb.Sheets[DATA_SHEET] ?? wb.Sheets[wb.SheetNames[0]];
	const grid = XLSX.utils.sheet_to_json<Cell[]>(sheet, { header: 1, blankrows: true, defval: null, raw: true });
	const header = (grid[0] ?? []).map((h) => fold(String(h ?? '').replace(/\*/g, '')));

	const at = new Map<string, number>();
	for (const c of list.columns) {
		const i = header.indexOf(fold(c.header));
		if (i >= 0) at.set(c.field, i);
		else if (c.required) add(1, `falta la columna «${c.header}»`, 'error', c.header);
	}
	if (problems.some((p) => p.level === 'error')) return { list, rows: [], lines: [], problems };

	const rows: Row[] = [];
	const lines: number[] = [];
	const all: Row[] = [];
	const keys = new Map<string, number>();
	for (let i = 1; i < grid.length; i++) {
		const line = i + 1;
		const cells = grid[i] ?? [];
		if (cells.every((v) => v === null || v === undefined || String(v).trim() === '')) continue;

		const row: Row = {};
		let bad = false;
		// A cell that failed to read is null in `row`; the row checks must not
		// then also call it «missing» (a giro too long is not «sin giro»).
		const failed = new Set<string>();
		for (const c of list.columns) {
			const idx = at.get(c.field);
			const r = c.read(idx === undefined ? null : (cells[idx] as Cell));
			if (!r.ok) {
				add(line, r.error, 'error', c.header);
				bad = true;
				failed.add(c.header);
				row[c.field] = null;
				continue;
			}
			row[c.field] = r.value as Value;
			if (c.required && r.value === null) {
				add(line, 'es obligatoria y está en blanco', 'error', c.header);
				bad = true;
			}
		}
		all.push(row);
		list.check?.(row, (message, level = 'error', column) => {
			if (column && failed.has(column)) return;
			add(line, message, level, column);
			if (level === 'error') bad = true;
		});
		if (bad) continue;
		if (list.skip?.(row)) continue;

		const k = list.key(row);
		if (k !== null) {
			if (keys.has(k)) {
				add(line, `repetido: ${k} ya está en la fila ${keys.get(k)}`, 'error');
				continue;
			}
			keys.set(k, line);
		}
		rows.push(row);
		lines.push(line);
	}
	list.checkAll?.(rows, (message, level = 'error') => add(0, message, level), all);
	return { list, rows, lines, problems };
}

/**
 * The SQL that loads every list given, in load order. No BEGIN/COMMIT: it
 * runs inside `npm run db:dry-run` (rolled back) and then inside one
 * transaction when applied for real (psql -1).
 */
export function buildSql(results: ReadResult[], stamp: string): string {
	const out = [
		`-- Datos maestros (D2 de plan.md). Generado por scripts/master-data.ts el ${stamp}.`,
		'-- Ensayar: npm run db:dry-run -- <este archivo>. Aplicar sólo con aprobación.',
		'',
	];
	for (const list of LISTS) {
		const r = results.find((x) => x.list.id === list.id);
		if (!r || r.rows.length === 0) continue;
		out.push(`-- ── ${list.title}: ${r.rows.length} filas ──`);
		r.rows.forEach((row, i) => {
			out.push(`-- fila ${r.lines[i]}`);
			out.push(list.sql(row));
		});
		out.push('');
	}
	return out.join('\n');
}

export function summarize(problems: Problem[]): { errors: number; warnings: number } {
	return {
		errors: problems.filter((p) => p.level === 'error').length,
		warnings: problems.filter((p) => p.level === 'aviso').length,
	};
}
