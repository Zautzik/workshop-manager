// The weekly health check (G3 of plan.md): what someone should look at once a
// week, in one read-only run.
//
//   node scripts/weekly-health.mjs                       # the linked project (staging today)
//   node scripts/weekly-health.mjs --remote=<db url>     # another database (production)
//
// Each line is ✓ (fine), ! (look at it) or ✗ (act now). Exits 1 when any ✗, so
// it can also run on a schedule and fail loudly.
//
//   1. Nightly jobs (pg_cron): each ran in the last 26 h, none failed in 7 days.
//   2. WhatsApp reports waiting for review: none older than 24 h.
//   3. Reports sent back for revision, still open.
//   4. Passes left open more than 3 days (hours never declared).
//   5. Planta: shifts generated for the next 7 days. Labour cost comes from
//      them; a week without shifts costs $0 of labour (found in H1, 2026-12-01).
//   6. Warehouse messages waiting for review.
//   7. Supabase's own security/performance advisors (warnings and up).
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const target = process.argv.find((a) => a.startsWith('--remote')) ?? '--remote';
// npx's own script run by this node: no shell, so a password in the URL stays intact.
const NPX = path.join(path.dirname(process.execPath), 'node_modules', 'npm', 'bin', 'npx-cli.js');

function cli(args) {
	return execFileSync(process.execPath, [NPX, 'supabase', ...args], {
		encoding: 'utf8',
		stdio: ['ignore', 'pipe', 'ignore'],
		maxBuffer: 32 * 1024 * 1024,
	});
}

function query(sql) {
	const file = path.join(os.tmpdir(), `weekly-health-${process.pid}.sql`);
	fs.writeFileSync(file, sql);
	try {
		const out = cli(['db', 'query', '-f', file, target, '--read-only']);
		return JSON.parse(out.slice(out.indexOf('{'))).rows;
	} finally {
		fs.rmSync(file, { force: true });
	}
}

const [row] = query(`
select
  (select coalesce(json_agg(json_build_object(
     'job', j.jobname,
     'hours_since', extract(epoch from now() - (select max(d.start_time) from cron.job_run_details d where d.jobid = j.jobid)) / 3600,
     'failed_7d', (select count(*) from cron.job_run_details d where d.jobid = j.jobid and d.start_time > now() - interval '7 days' and d.status <> 'succeeded'),
     'active', j.active)), '[]'::json) from cron.job j) as jobs,
  (select count(*) from public.capture_events where status = 'pending') as pending,
  (select coalesce(max(extract(epoch from now() - created_at) / 3600), 0) from public.capture_events where status = 'pending') as pending_oldest_h,
  (select count(*) from public.capture_events where status = 'needs_revision') as needs_revision,
  (select count(*) from public.ot_stage_reports where hours is null and created_at < now() - interval '3 days') as stale_passes,
  (select count(*) from public.worker_assignments where date between current_date and current_date + 6) as shifts_next_7d,
  (select max(date)::text from public.worker_assignments) as shifts_last_day,
  (select count(*) from public.whatsapp_warehouse_pending_v) as warehouse_pending
`);

const lines = [];
const add = (level, text) => lines.push({ level, text });

for (const j of row.jobs) {
	const h = j.hours_since == null ? null : Number(j.hours_since);
	if (!j.active) add('✗', `Trabajo nocturno «${j.job}»: desactivado`);
	else if (h == null) add('✗', `Trabajo nocturno «${j.job}»: nunca corrió`);
	else if (h > 26) add('✗', `Trabajo nocturno «${j.job}»: no corre hace ${Math.round(h)} h`);
	else if (Number(j.failed_7d) > 0) add('!', `Trabajo nocturno «${j.job}»: ${j.failed_7d} corridas fallidas en 7 días`);
	else add('✓', `Trabajo nocturno «${j.job}»: corrió hace ${Math.round(h)} h, sin fallas`);
}
if (row.jobs.length === 0) add('✗', 'No hay trabajos nocturnos programados (pg_cron)');

const oldest = Math.round(Number(row.pending_oldest_h));
if (Number(row.pending) === 0) add('✓', 'Partes de WhatsApp por revisar: ninguno');
else if (oldest > 24) add('!', `Partes de WhatsApp por revisar: ${row.pending}, el más viejo hace ${oldest} h (Operaciones → Capturas)`);
else add('✓', `Partes de WhatsApp por revisar: ${row.pending}, todos de las últimas 24 h`);

if (Number(row.needs_revision) > 0) add('!', `Partes devueltos para corregir, sin cerrar: ${row.needs_revision}`);
else add('✓', 'Partes devueltos para corregir: ninguno');

if (Number(row.stale_passes) > 0) add('!', `Pasadas abiertas hace más de 3 días (sin horas): ${row.stale_passes} — su costo de máquina y mano de obra no se cargó`);
else add('✓', 'Pasadas abiertas viejas: ninguna');

if (Number(row.shifts_next_7d) === 0) add('✗', `Planta: no hay turnos para los próximos 7 días (el último es ${row.shifts_last_day ?? '—'}). La mano de obra cuesta $0 hasta que alguien toque «Generar próximas 4 semanas»`);
else add('✓', `Planta: ${row.shifts_next_7d} turnos asignados en los próximos 7 días`);

if (Number(row.warehouse_pending) > 0) add('!', `Mensajes de bodega por revisar: ${row.warehouse_pending}`);
else add('✓', 'Mensajes de bodega por revisar: ninguno');

try {
	const out = cli(['db', 'advisors', target, '--output-format', 'json']);
	const results = JSON.parse(out.slice(out.indexOf('{'))).results ?? [];
	const byName = new Map();
	for (const r of results) {
		const k = `${r.level} ${r.title}`;
		byName.set(k, (byName.get(k) ?? 0) + 1);
	}
	const errors = results.filter((r) => r.level === 'ERROR').length;
	if (results.length === 0) add('✓', 'Avisos de Supabase (seguridad y rendimiento): ninguno');
	else add(errors ? '✗' : '!', `Avisos de Supabase: ${results.length} — ${[...byName].map(([k, n]) => `${n}× ${k}`).join('; ')}`);
} catch (e) {
	add('!', `Avisos de Supabase: no se pudieron leer (${e.message.split('\n')[0].slice(0, 80)})`);
}

console.log(`Revisión semanal — ${new Date().toISOString().slice(0, 10)} (${target === '--remote' ? 'proyecto enlazado' : 'otra base'})\n`);
for (const l of lines) console.log(`${l.level} ${l.text}`);
const bad = lines.filter((l) => l.level === '✗').length;
const warn = lines.filter((l) => l.level === '!').length;
console.log(`\n${bad ? `✗ ${bad} para actuar` : '✓ nada urgente'}${warn ? ` · ${warn} para mirar` : ''}`);
process.exit(bad ? 1 : 0);
