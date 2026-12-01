// How long screens take to open (F5 of plan.md): cold cache, throttled to two
// Wi-Fi qualities, one fresh browser per screen.
//
//   node scripts/measure-screens.mjs <cuentas.json> [base-url] [rol] [pantalla…]
//
// <cuentas.json> holds real accounts by role (outside the repo, never printed).
// Defaults: the local production build on :3002, the supervisor, and the
// screens F5 named plus the Tablero. On the plant's real Wi-Fi, pass the live
// URL and drop the throttling (--sin-limite) to measure the network as it is.
import { createRequire } from 'node:module';
import fs from 'node:fs';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');
const args = process.argv.slice(3).filter((a) => !a.startsWith('--'));
const BASE = args[0] ?? 'http://localhost:3002';
const ROLE = args[1] ?? 'supervisor';
if (!process.argv[2]) { console.error('uso: node scripts/measure-screens.mjs <cuentas.json> [base-url] [rol] [pantalla…] [--sin-limite]'); process.exit(2); }
const users = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const NO_LIMIT = process.argv.includes('--sin-limite');
const PROFILES = NO_LIMIT ? { 'red real (sin limitar)': null } : {
	'wifi razonable (20 Mbps, 40 ms)': { latency: 40, downloadThroughput: (20 * 1024 * 1024) / 8, uploadThroughput: (10 * 1024 * 1024) / 8 },
	'wifi mala (5 Mbps, 120 ms)': { latency: 120, downloadThroughput: (5 * 1024 * 1024) / 8, uploadThroughput: (2 * 1024 * 1024) / 8 },
};
const SCREENS = (args.length > 2 ? args.slice(2) : ['/personas/talento', '/equipos/mecanica', '/calidad/certificaciones', '/operaciones/ordenes-en-proceso']).map((p) => [ROLE, p]);
const browser = await chromium.launch();
// Sign in once (the app rate-limits logins); every measured context starts
// from this session with an empty cache.
const login = await browser.newContext();
const lp = await login.newPage();
await lp.goto(`${BASE}/login`);
await lp.fill('#email', users[ROLE].email);
await lp.fill('#password', users[ROLE].password);
await lp.getByRole('button', { name: 'Iniciar Sesión' }).click();
await lp.waitForURL((u) => !u.pathname.startsWith('/login'), { timeout: 30000 });
const state = await login.storageState();
await login.close();
for (const [label, cond] of Object.entries(PROFILES)) {
	console.log(`\n== ${label}`);
	for (const [role, path] of SCREENS) {
		const ctx = await browser.newContext({ storageState: state });
		const page = await ctx.newPage();
		const cdp = await ctx.newCDPSession(page);
		await cdp.send('Network.enable');
		await cdp.send('Network.setCacheDisabled', { cacheDisabled: true });
		if (cond) await cdp.send('Network.emulateNetworkConditions', { offline: false, ...cond });
		let bytes = 0;
		page.on('response', async (r) => { try { bytes += (await r.body()).length; } catch {} });
		const t0 = Date.now();
		await page.goto(`${BASE}${path}`, { waitUntil: 'load' });
		const loaded = Date.now() - t0;
		await page.waitForLoadState('networkidle', { timeout: 120000 }).catch(() => {});
		const idle = Date.now() - t0;
		console.log(`${path.padEnd(32)} usable≈load ${String(loaded).padStart(6)} ms · todo cargado ${String(idle).padStart(6)} ms · ${Math.round(bytes / 1024)} KB`);
		await ctx.close();
	}
}
await browser.close();
