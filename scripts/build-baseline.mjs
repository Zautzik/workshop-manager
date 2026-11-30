// Builds the baseline that creates an EMPTY database equal to staging's schema
// (C1 of plan.md). The 220 migrations cannot do it: replay dies at #20 and
// some tables were created outside the history (docs/backup-y-restauracion.md
// §3b). So production starts from a snapshot of staging's schema instead.
//
//   powershell -File scripts/local-db-restore.ps1 -Refresh   # fresh dump first
//   node scripts/build-baseline.mjs                          # → supabase/baseline/
//
// Reads supabase/.dump/ (gitignored: it has personal data). Writes ONLY what
// carries no business data:
//   01_schema.sql   tables, views, functions, policies, publication (pg_dump)
//   01b_permissions.sql  grants exactly as staging (a new DB is more open)
//   03_config.sql   the system's own settings: role permissions, movement
//                   types, leave and retention policies… (CONFIG_TABLES)
//   04_history.sql  every migration staging has, marked applied: production
//                   then shares staging's history and `db push` keeps working
//                   for both, in the same order (staging first).
// 00_roles.sql and 02_platform.sql (buckets, storage rules, nightly jobs) are
// hand-written: they live in Supabase-managed schemas the dump leaves out.
//
// Business data (clients, machines, prices, skills, people) is NOT here: that
// is D2, loaded by the owner's templates.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildAclReset } from './lib/acl-reset.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dump = path.join(root, 'supabase/.dump');
const out = path.join(root, 'supabase/baseline');

/** System settings the app needs to work on day one. Not business data. */
export const CONFIG_TABLES = [
	'ot_role_transitions', // who may move an OT to which status
	'movement_types', // stock movement kinds
	'app_settings', // thresholds and switches
	'leave_policies', // leave types and accrual
	'hr_data_retention_policies', // how long personal data is kept
	'scheduling_cost_models', // weights of the scheduler
	'supplier_categories', // supplier kinds
];

const read = (f) => fs.readFileSync(path.join(dump, f), 'utf8').replace(/^﻿/, '').replace(/\r\n/g, '\n');
for (const f of ['schema.sql', 'data.sql', 'migrations_data.sql']) {
	if (!fs.existsSync(path.join(dump, f))) {
		console.error(`Falta supabase/.dump/${f}. Corré primero: powershell -File scripts/local-db-restore.ps1 -Refresh`);
		process.exit(1);
	}
}

/** The rows of one COPY block, already split into columns (\N → null). */
function copyBlock(data, qualified) {
	const head = `COPY ${qualified} (`;
	const a = data.indexOf(head);
	if (a < 0) return null;
	const end = data.indexOf('\n\\.\n', a);
	const [header, ...rows] = data.slice(a, end).split('\n');
	const cols = header
		.slice(head.length, header.indexOf(')'))
		.split(', ')
		.map((c) => c.replace(/"/g, ''));
	const unescape = (v) =>
		v === '\\N' ? null : v.replace(/\\(.)/g, (_, c) => ({ t: '\t', n: '\n', r: '\r', b: '\b', f: '\f', v: '\v' })[c] ?? c);
	return { cols, rows: rows.filter((r) => r.length > 0).map((r) => r.split('\t').map(unescape)) };
}

const lit = (v) => (v === null ? 'NULL' : `'${v.replace(/'/g, "''")}'`);

// The schema byte for byte: some function bodies on staging carry \r\n inside
// them, and normalising line endings here changed ~50 function definitions
// (caught by the structure comparison, 2026-11-30).
const schema = fs.readFileSync(path.join(dump, 'schema.sql'), 'utf8').replace(/^﻿/, '');
const history = copyBlock(read('migrations_data.sql'), '"supabase_migrations"."schema_migrations"');
if (!history) throw new Error('migrations_data.sql has no schema_migrations COPY block');
const vIdx = history.cols.indexOf('version');
const nIdx = history.cols.indexOf('name');
const versions = history.rows.map((r) => ({ version: r[vIdx], name: r[nIdx] })).sort((a, b) => a.version.localeCompare(b.version));
const last = versions.at(-1).version;

// Every migration file in the repo must be in staging's history, and the other
// way round — otherwise the baseline is not "staging at version <last>".
const files = fs
	.readdirSync(path.join(root, 'supabase/migrations'))
	.filter((f) => /^\d{14}_.*\.sql$/.test(f))
	.map((f) => f.slice(0, 14));
const inHistory = new Set(versions.map((v) => v.version));
const notApplied = files.filter((v) => !inHistory.has(v));
const notInRepo = versions.filter((v) => !files.includes(v.version)).map((v) => v.version);
if (notApplied.length) {
	console.error(`Migraciones del repo que staging no tiene: ${notApplied.join(', ')}. Empujalas a staging y volvé a sacar el dump.`);
	process.exit(1);
}

const stamp = `-- Generado por scripts/build-baseline.mjs el ${new Date().toISOString().slice(0, 10)} desde el dump de staging.\n-- Staging en la versión ${last} (${versions.length} migraciones). No editar a mano: regenerar.\n\n`;

fs.mkdirSync(out, { recursive: true });

// 01 — the schema, as pg_dump wrote it.
fs.writeFileSync(path.join(out, '01_schema.sql'), stamp + schema);

// 01b — permissions exactly as the dump says (see scripts/lib/acl-reset.mjs):
// without it the new database is MORE open than staging.
fs.writeFileSync(path.join(out, '01b_permissions.sql'), stamp + buildAclReset(schema));

// 03 — system settings, as INSERTs (they also run through the SQL API, which
// has no COPY … FROM stdin).
const data = read('data.sql');
// No BEGIN/COMMIT: apply-baseline.ps1 runs every file in one transaction
// (psql -1), and a COMMIT inside would end it early.
const cfg = [stamp];
const counts = {};
for (const t of CONFIG_TABLES) {
	const b = copyBlock(data, `"public"."${t}"`);
	counts[t] = b ? b.rows.length : 0;
	if (!b || b.rows.length === 0) continue;
	cfg.push(`\n-- ${t}: ${b.rows.length} filas`);
	for (const r of b.rows) {
		cfg.push(`INSERT INTO public."${t}" (${b.cols.map((c) => `"${c}"`).join(', ')}) VALUES (${r.map(lit).join(', ')}) ON CONFLICT DO NOTHING;`);
	}
}
cfg.push('');
fs.writeFileSync(path.join(out, '03_config.sql'), cfg.join('\n'));

// 04 — the migration history, marked applied.
const hist = [
	stamp,
	'CREATE SCHEMA IF NOT EXISTS supabase_migrations;',
	'CREATE TABLE IF NOT EXISTS supabase_migrations.schema_migrations (version text NOT NULL PRIMARY KEY, statements text[], name text);',
	'',
	'-- La base nació de 01_schema.sql, que es el efecto de todas estas: quedan marcadas aplicadas.',
	'INSERT INTO supabase_migrations.schema_migrations (version, name) VALUES',
	versions.map((v) => `  (${lit(v.version)}, ${lit(v.name)})`).join(',\n'),
	'ON CONFLICT (version) DO NOTHING;',
	'',
];
fs.writeFileSync(path.join(out, '04_history.sql'), hist.join('\n'));

console.log(`baseline: staging en ${last}, ${versions.length} migraciones marcadas aplicadas`);
console.log(`config: ${Object.entries(counts).map(([t, n]) => `${t} ${n}`).join(', ')}`);
if (notInRepo.length) console.log(`(staging tiene ${notInRepo.length} versiones sin archivo en el repo; quedan en la historia igual: ${notInRepo.slice(0, 5).join(', ')}${notInRepo.length > 5 ? '…' : ''})`);
