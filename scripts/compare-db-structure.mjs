// Compares a database's structure with staging, item by item (C1 of plan.md).
//
//   node scripts/compare-db-structure.mjs "<postgres url of the other database>"
//
// Read-only on both sides (supabase db query --read-only). Compares what an
// empty production database must share with staging — not the data:
//   tables and columns, functions (full definitions), views, triggers, indexes,
//   constraints, RLS switches, policies (public and storage), table, column
//   and function permissions, the realtime publication, buckets and nightly
//   jobs.
//
// Why item by item: totals hid the one thing that mattered. On 2026-11-30 the
// counts all matched while 14 tables and 42 functions had MORE permissions
// than staging (anon could execute calculate_monthly_payroll). Only a
// per-object comparison of the ACLs showed it.
//
// Exit 0 when the only differences are the KNOWN ones listed below.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const target = process.argv[2];
if (!target) {
	console.error('uso: node scripts/compare-db-structure.mjs "<postgres url>"');
	process.exit(2);
}

// Names print with or without "public." depending on the session's search
// path; strip it so the comparison does not depend on who asks.
const np = (expr) => `regexp_replace(coalesce(${expr}, ''), '\\mpublic\\.', '', 'g')`;
const SQL = `
select 'col ' || table_name || '.' || column_name || ' ' || md5(data_type || is_nullable || ${np('column_default')}) as x from information_schema.columns where table_schema = 'public'
union all select 'fn ' || p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ') ' || md5(pg_get_functiondef(p.oid)) from pg_proc p where p.pronamespace = 'public'::regnamespace and p.prokind in ('f','p')
union all select 'view ' || viewname || ' ' || md5(${np('definition')}) from pg_views where schemaname = 'public'
union all select 'trg ' || c.relname || ' ' || t.tgname || ' ' || md5(${np('pg_get_triggerdef(t.oid)')}) from pg_trigger t join pg_class c on c.oid = t.tgrelid where c.relnamespace = 'public'::regnamespace and not t.tgisinternal
union all select 'idx ' || indexname || ' ' || md5(${np('indexdef')}) from pg_indexes where schemaname = 'public'
union all select 'con ' || c.relname || ' ' || k.conname || ' ' || md5(regexp_replace(${np('pg_get_constraintdef(k.oid)')}, '[()]', '', 'g')) from pg_constraint k join pg_class c on c.oid = k.conrelid where k.connamespace = 'public'::regnamespace
union all select 'rls ' || relname || ' ' || relrowsecurity::text from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r'
union all select 'pol ' || schemaname || '.' || tablename || ' ' || policyname || ' ' || md5(cmd || ${np('qual')} || ${np('with_check')} || array_to_string(roles, ',') || permissive) from pg_policies where schemaname in ('public', 'storage')
union all select 'acl ' || relname || ' ' || md5(coalesce(relacl::text, '')) from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r','v','m','S')
union all select 'colacl ' || c.relname || '.' || a.attname || ' ' || md5(a.attacl::text) from pg_attribute a join pg_class c on c.oid = a.attrelid where c.relnamespace = 'public'::regnamespace and a.attnum > 0 and not a.attisdropped and a.attacl is not null
union all select 'facl ' || p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ') ' || md5(coalesce(p.proacl::text, '')) from pg_proc p where p.pronamespace = 'public'::regnamespace
union all select 'pub ' || tablename from pg_publication_tables where pubname = 'supabase_realtime'
union all select 'bucket ' || id || ' ' || public::text || ' ' || coalesce(file_size_limit::text, '') from storage.buckets
union all select 'cron ' || jobname || ' ' || md5(schedule || command) from cron.job
order by 1`;

// Differences that are expected and harmless. Each one is explained.
const KNOWN = [
	// Postgres minor versions print CHECK expressions with different brackets;
	// brackets are stripped above, so nothing is expected here today.
];

const file = path.join(os.tmpdir(), `compare-structure-${process.pid}.sql`);
fs.writeFileSync(file, SQL);

// npx's own script, run by this same node: no shell in between, so a database
// password with & ^ % $ reaches the CLI intact instead of being parsed by cmd.
const NPX = path.join(path.dirname(process.execPath), 'node_modules', 'npm', 'bin', 'npx-cli.js');
if (!fs.existsSync(NPX)) {
	console.error(`No encuentro ${NPX} (npx de esta instalación de Node).`);
	process.exit(2);
}

function items(remoteFlag) {
	const out = execFileSync(process.execPath, [NPX, 'supabase', 'db', 'query', '-f', file, remoteFlag, '--read-only'], {
		encoding: 'utf8',
		stdio: ['ignore', 'pipe', 'ignore'],
		maxBuffer: 64 * 1024 * 1024,
	});
	const json = JSON.parse(out.slice(out.indexOf('{')));
	return json.rows.map((r) => r.x);
}

try {
	console.log('staging (proyecto enlazado)…');
	const a = items('--remote');
	console.log('la otra base…');
	const b = items(`--remote=${target}`);
	const A = new Set(a);
	const B = new Set(b);
	const onlyA = a.filter((x) => !B.has(x) && !KNOWN.some((k) => k.test(x)));
	const onlyB = b.filter((x) => !A.has(x) && !KNOWN.some((k) => k.test(x)));
	const kind = (l) => l.reduce((m, x) => ((m[x.split(' ')[0]] = (m[x.split(' ')[0]] ?? 0) + 1), m), {});
	console.log(`\n${a.length} objetos en staging, ${b.length} en la otra base.`);
	if (onlyA.length === 0 && onlyB.length === 0) {
		console.log('✓ Idénticas en estructura y permisos.');
		process.exit(0);
	}
	console.log(`✗ Sólo en staging: ${onlyA.length} ${JSON.stringify(kind(onlyA))}`);
	console.log(`✗ Sólo en la otra: ${onlyB.length} ${JSON.stringify(kind(onlyB))}`);
	for (const x of onlyA.slice(0, 25)) console.log('   staging:', x);
	for (const x of onlyB.slice(0, 25)) console.log('   otra:   ', x);
	process.exit(1);
} finally {
	fs.rmSync(file, { force: true });
}
