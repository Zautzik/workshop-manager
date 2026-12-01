// F3 (plan.md): two people, two isolated browsers. A moves an OT on the Tablero;
// B's Tablero and Cronograma must update without reloading, within seconds.
//
//   node scripts/check-realtime.mjs <cuentas.json> [base-url] [ot-id] [ot-number]
//
// <cuentas.json> = {"supervisor":{"email","password"},"manager":{...}} — two
// real accounts; kept OUTSIDE the repo, never printed. Defaults: local
// production build (next start -p 3002, NEXT_PUBLIC_DEV_BYPASS=false — in
// dev-bypass mode the browser listens as anon, which reads nothing since B4).
//
// Moves the OT one stage (closing the pass with 1 h) and undoes it as a
// mistaken move, so its machine cost nets to zero; the two history rows stay.
// The default OT is 41215 of the staging seed (offset → troquelado).
import { createRequire } from 'node:module';
import fs from 'node:fs';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const BASE = process.argv[3] ?? 'http://localhost:3002';
const OT_ID = process.argv[4] ?? '3ed138a1-2797-435c-8d39-9f6432fc626a';
const OT_NUMBER = process.argv[5] ?? '41215';
if (!process.argv[2]) { console.error('uso: node scripts/check-realtime.mjs <cuentas.json> [base-url] [ot-id] [ot-number]'); process.exit(2); }
const users = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const log = (...a) => console.log(new Date().toISOString().slice(11, 23), ...a);

const browser = await chromium.launch();
async function signIn(role) {
	const ctx = await browser.newContext();
	const page = await ctx.newPage();
	await page.goto(`${BASE}/login`);
	await page.fill('#email', users[role].email);
	await page.fill('#password', users[role].password);
	await page.getByRole('button', { name: 'Iniciar Sesión' }).click();
	await page.waitForURL((u) => !u.pathname.startsWith('/login'), { timeout: 30000 });
	log(`${role} signed in → ${new URL(page.url()).pathname}`);
	return { ctx, page };
}

const A = await signIn('supervisor');
const B = await signIn('manager');
const B2 = await B.ctx.newPage(); // the same person's second tab: Cronograma

await Promise.all([
	A.page.goto(`${BASE}/operaciones/ordenes-en-proceso`),
	B.page.goto(`${BASE}/operaciones/ordenes-en-proceso`),
	B2.goto(`${BASE}/operaciones/calendar`),
]);
for (const [who, p] of [['A', A.page], ['B', B.page]]) {
	await p.locator('[title="Actualizaciones en vivo activas"]').first().waitFor({ timeout: 30000 });
	log(`${who} Tablero: live indicator on`);
}
await B.page.waitForFunction((n) => document.body.innerText.includes(n), OT_NUMBER, { timeout: 30000 });
log(`B Tablero shows OT ${OT_NUMBER}`);

// Nothing on B may reload during the test: count navigations.
let reloads = 0;
for (const p of [B.page, B2]) p.on('framenavigated', (f) => { if (f === p.mainFrame()) reloads++; });

/** Resolves with ms when B's Tablero card for the OT shows `label` (polled from the screen). */
function watchBoard(label, t0) {
	return (async () => {
		for (;;) {
			const card = await B.page.evaluate((n) => {
				const el = [...document.querySelectorAll('*')].find((e) => e.children.length === 0 && e.textContent?.trim() === n);
				const c = el?.closest('[data-status], [class*="card"], li, tr, article') ?? el?.parentElement;
				return c ? c.textContent : '';
			}, OT_NUMBER);
			if (card.includes(label)) return Date.now() - t0;
			await new Promise((r) => setTimeout(r, 100));
		}
	})();
}
function watchPlan(t0) {
	return new Promise((resolve) => {
		const on = (res) => { if (res.url().includes('/api/planificacion')) { B2.off('response', on); resolve(Date.now() - t0); } };
		B2.on('response', on);
	});
}
const within = (p, ms) => Promise.race([p, new Promise((r) => setTimeout(() => r(null), ms))]);

async function move(body) {
	return A.page.evaluate(async ([id, b]) => {
		const r = await fetch(`/api/ots/${id}/transition`, { method: 'POST', credentials: 'include', headers: { 'content-type': 'application/json' }, body: JSON.stringify(b) });
		return { status: r.status, body: (await r.text()).slice(0, 300) };
	}, [OT_ID, body]);
}

const results = {};
for (const [label, body, expect] of [
	['avanzar', { to_status: 'die_cutting', stage_report: { hours: 1 } }, 'Troquelado'],
	['deshacer', { to_status: 'offset_printing', rollback: true, rollback_kind: 'error_de_movimiento', reason: 'Prueba F3 (tiempo real), local' }, 'Impresión Offset'],
]) {
	const t0 = Date.now();
	const board = watchBoard(expect, t0);
	const plan = watchPlan(t0);
	const r = await move(body);
	log(`A ${label}: HTTP ${r.status}${r.status >= 300 ? ' ' + r.body : ''}`);
	if (r.status >= 300) { results[label] = { error: r.body }; break; }
	const [boardMs, planMs] = await Promise.all([within(board, 20000), within(plan, 20000)]);
	// What B actually shows after the refetch.
	await B.page.waitForTimeout(400);
	const shown = await B.page.evaluate((n) => {
		const el = [...document.querySelectorAll('*')].find((e) => e.children.length === 0 && e.textContent?.trim() === n);
		const card = el?.closest('[data-status], [class*="card"], li, tr, article') ?? el?.parentElement;
		return card ? card.textContent.replace(/\s+/g, ' ').slice(0, 160) : null;
	}, OT_NUMBER);
	results[label] = { boardMs, planMs, shown };
	log(`B ${label}: Tablero ${boardMs ?? 'NO refetch in 20 s'} ms · Cronograma ${planMs ?? 'NO refetch in 20 s'} ms`);
}
results.reloadsOnB = reloads;
console.log('RESULT ' + JSON.stringify(results));
await browser.close();
