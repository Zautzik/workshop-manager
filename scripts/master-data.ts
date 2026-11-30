// Master data (D2 of plan.md): templates, checks and the SQL that loads them.
//
//   npx tsx scripts/master-data.ts plantillas            → datos-maestros/plantillas/*.xlsx
//   npx tsx scripts/master-data.ts revisar <archivo...>  → problems by row and column
//   npx tsx scripts/master-data.ts sql <archivo...>      → datos-maestros/carga-<fecha>.sql
//
// Then, before anything is loaded:
//   npm run db:dry-run -- datos-maestros/carga-<fecha>.sql
// and apply only with approval (the runbook is docs/datos-maestros.md).
//
// datos-maestros/ is gitignored: the filled sheets carry personal data
// (wages, phones) and this repository is public.
import fs from 'node:fs';
import path from 'node:path';
import * as XLSX from 'xlsx';
import { LISTS } from '../src/lib/master-data/lists';
import { buildSql, buildTemplate, detectList, readList, summarize, type ReadResult } from '../src/lib/master-data/workbook';

const DIR = 'datos-maestros';
const [cmd, ...args] = process.argv.slice(2);

function load(file: string): ReadResult | null {
	if (!fs.existsSync(file)) {
		console.error(`✗ No existe ${file}`);
		return null;
	}
	const wb = XLSX.read(fs.readFileSync(file), { cellDates: true });
	const list = detectList(wb);
	if (!list) {
		console.error(`✗ ${file}: no reconozco la planilla (¿cambiaron los encabezados de la fila 1?)`);
		return null;
	}
	return readList(wb, list);
}

function report(file: string, r: ReadResult) {
	const { errors, warnings } = summarize(r.problems);
	const mark = errors ? '✗' : warnings ? '!' : '✓';
	console.log(`\n${mark} ${path.basename(file)} — ${r.list.title}: ${r.rows.length} filas listas, ${errors} errores, ${warnings} avisos`);
	for (const p of [...r.problems].sort((a, b) => (a.level === b.level ? a.row - b.row : a.level === 'error' ? -1 : 1))) {
		const where = p.row === 0 ? 'planilla' : `fila ${p.row}`;
		console.log(`   ${p.level === 'error' ? 'ERROR' : 'aviso'}  ${where}${p.column ? `, ${p.column}` : ''}: ${p.message}`);
	}
}

if (cmd === 'plantillas') {
	const out = path.join(DIR, 'plantillas');
	fs.mkdirSync(out, { recursive: true });
	for (const l of LISTS) {
		const file = path.join(out, `${l.id}.xlsx`);
		XLSX.writeFile(buildTemplate(l), file);
		console.log(`✓ ${file} — ${l.title} (revisa: ${l.owner})`);
	}
} else if (cmd === 'revisar' || cmd === 'sql') {
	if (args.length === 0) {
		console.error(`uso: npx tsx scripts/master-data.ts ${cmd} <archivo.xlsx> [más archivos]`);
		process.exit(2);
	}
	const results: ReadResult[] = [];
	let failed = false;
	for (const f of args) {
		const r = load(f);
		if (!r) {
			failed = true;
			continue;
		}
		report(f, r);
		if (results.some((x) => x.list.id === r.list.id)) {
			console.error(`✗ Dos planillas de ${r.list.title}: van en una sola.`);
			failed = true;
		}
		results.push(r);
		if (summarize(r.problems).errors > 0) failed = true;
	}
	if (cmd === 'sql') {
		if (failed) {
			console.error('\n✗ No se generó el SQL: hay errores. Corregilos y volvé a correr.');
			process.exit(1);
		}
		const stamp = new Date().toISOString().slice(0, 10);
		const file = path.join(DIR, `carga-${stamp}.sql`);
		fs.mkdirSync(DIR, { recursive: true });
		fs.writeFileSync(file, buildSql(results, stamp));
		console.log(`\n✓ ${file}\n  Ensayo: npm run db:dry-run -- ${file.replace(/\\/g, '/')}`);
	}
	process.exit(failed ? 1 : 0);
} else {
	console.error('uso: npx tsx scripts/master-data.ts plantillas | revisar <archivos> | sql <archivos>');
	process.exit(2);
}
