// Who reaches which screen and which API route, read from the code (B4).
//
//   node scripts/role-matrix.mjs            → docs/matriz-roles.md (screens + API)
//   node scripts/role-matrix.mjs --check    → exit 1 if a money/HR route is open
//                                             to vendedor or technician and not
//                                             in REVIEWED below
//
// Screens are gated by <ProtectedRoute allowedRoles>; that is convenience, not
// security. The API is gated by requireAuth([...]) in each handler — door 1.
// What the browser can do straight against the database (door 2) is measured
// by scripts/check-role-access.mjs, not here.
import fs from 'node:fs';
import path from 'node:path';

const ROLES = ['admin', 'manager', 'supervisor', 'vendedor', 'technician', 'hr_manager', 'abastecimiento'];
const ALL = 'todos los roles';
const root = process.cwd();

function walk(dir, name, out = []) {
	for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
		const p = path.join(dir, e.name);
		if (e.isDirectory()) walk(p, name, out);
		else if (e.name === name) out.push(p);
	}
	return out;
}

/** Literal role arrays, possibly through a const in the same file or an export in src/lib. */
const libConsts = new Map();
function findConst(name, src) {
	const re = new RegExp(`const\\s+${name}\\b[^=]*=\\s*(\\[[^\\]]*\\])`);
	let m = re.exec(src);
	if (m) return m[1];
	if (!libConsts.size) {
		for (const f of walkAll(path.join(root, 'src'))) {
			const s = fs.readFileSync(f, 'utf8');
			for (const x of s.matchAll(/export const (\w+)\b[^=]*=\s*(\[[^\]]*\])/g)) libConsts.set(x[1], x[2]);
		}
	}
	return libConsts.get(name) ?? null;
}
function walkAll(dir, out = []) {
	for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
		const p = path.join(dir, e.name);
		if (e.isDirectory()) walkAll(p, out);
		else if (/\.(ts|tsx)$/.test(e.name) && !p.includes('__tests__')) out.push(p);
	}
	return out;
}
function rolesOf(expr, src) {
	if (expr === undefined) return null;
	const e = expr.trim();
	if (e === '') return [ALL];
	if (e === 'mod.roles') return ['según el menú (navigation.ts)'];
	const lits = [...e.matchAll(/'([a-z_]+)'/g)].map((m) => m[1]).filter((r) => ROLES.includes(r));
	const spreads = [...e.matchAll(/\.\.\.\s*([A-Za-z_]\w*)/g)].map((m) => m[1]);
	const bare = /^[A-Za-z_]\w*$/.test(e) ? [e] : [];
	const out = new Set(lits);
	for (const n of [...spreads, ...bare]) {
		const arr = findConst(n, src);
		if (!arr) return [`? (${n})`];
		for (const m of arr.matchAll(/'([a-z_]+)'/g)) if (ROLES.includes(m[1])) out.add(m[1]);
	}
	return out.size ? [...out] : [`? (${e.slice(0, 30)})`];
}

/* ── API ─────────────────────────────────────────────────────────────────── */
const PUBLIC = /^\/api\/(auth|health|cron|whatsapp\/webhook|whatsapp\/warehouse\/webhook|track\/|maquina\/)/;
const api = [];
for (const f of walk(path.join(root, 'src/app/api'), 'route.ts')) {
	const src = fs.readFileSync(f, 'utf8');
	const route = '/' + path.relative(path.join(root, 'src/app'), path.dirname(f)).replace(/\\/g, '/');
	const parts = src.split(/export\s+(?:async\s+)?function\s+(GET|POST|PUT|PATCH|DELETE)\b/);
	for (let i = 1; i < parts.length; i += 2) {
		const method = parts[i];
		const body = parts[i + 1];
		const m = /requireAuth\(([^)]*)\)/.exec(body);
		let roles = m ? rolesOf(m[1].replace(/\s+/g, ' '), src) : null;
		if (!m) {
			// A shared helper in the same file may do it (e.g. const auth = await guard()).
			const helper = /requireAuth\(([^)]*)\)/.exec(src);
			roles = PUBLIC.test(route) ? ['pública (token o firma)'] : helper ? rolesOf(helper[1], src) : ['SIN requireAuth'];
		}
		// requireAuth() for anyone, then `if (!hasRole(auth.role, [...])) → 403`:
		// the real gate is the second one.
		const gate = /if\s*\(\s*!\s*hasRole\(\s*\w+\.role\s*,\s*(\[[^\]]*\]|[A-Za-z_]\w*)\s*\)\s*\)/.exec(body);
		let filters = null;
		if (roles?.includes(ALL) && gate) roles = rolesOf(gate[1], src);
		else if (roles?.includes(ALL)) {
			// Open to all, but some data only for some roles (hasRole used as a filter).
			const f = /hasRole\(\s*\w+\.role\s*,\s*(\[[^\]]*\]|[A-Za-z_]\w*)\s*\)/.exec(body);
			if (f) filters = rolesOf(f[1], src);
		}
		api.push({ route, method, roles, filters });
	}
}
api.sort((a, b) => a.route.localeCompare(b.route) || a.method.localeCompare(b.method));

/* ── screens ─────────────────────────────────────────────────────────────── */
const screens = [];
for (const f of walk(path.join(root, 'src/app'), 'page.tsx')) {
	if (f.includes(`${path.sep}api${path.sep}`)) continue;
	const src = fs.readFileSync(f, 'utf8');
	const route = '/' + path.relative(path.join(root, 'src/app'), path.dirname(f)).replace(/\\/g, '/').replace(/^\.$/, '');
	const m = /allowedRoles=\{([^}]*)\}/.exec(src);
	// A page that only redirects is not a screen: it has its target's roles
	// (/personas/certificaciones → /personas/talento was listed as open to all).
	const redirect = /\bredirect\(\s*['"`]([^'"`?]+)/.exec(src);
	screens.push({ route: route === '/' ? '/' : route, roles: m ? rolesOf(m[1], src) : [ALL], redirect: !m && redirect ? redirect[1] : null });
}
for (const s of screens) {
	if (!s.redirect) continue;
	const target = screens.find((t) => t.route === s.redirect);
	s.roles = [`→ ${s.redirect}${target ? ` (${target.roles.join(', ')})` : ''}`];
}
screens.sort((a, b) => a.route.localeCompare(b.route));

/* ── what B4 asks: money and HR, open to vendedor or technician ──────────── */
const MONEY = /(cost|price|precio|invoice|factura|purchase|compra|financ|margin|rentab|payroll|compensation|incentive|salary|sueldo|dte|billing|machine-costs|real-cost|valuation|estimator|cotiz|quote|budget|equipment-investments)/i;
const HR = /\/(hr|leave-requests|employees|certifications|retention|incentives|workers)(\/|$)/;
/**
 * Reviewed on 2026-11-30 and kept open on purpose, with the reason. Anything
 * else that matches is reported by --check.
 */
const REVIEWED = {
	'GET /api/employees': 'sí — sin pago ni datos de contacto salvo admin/hr_manager',
	'GET /api/employees/[id]': 'sí — sin pago ni datos de contacto salvo admin/hr_manager',
	'GET /api/workers': 'sí — sin pago salvo admin/hr_manager',
	'GET /api/employees/[id]/skills': 'sí — habilidades, no dinero',
	'GET /api/cost-catalog': 'decisión del dueño: el vendedor cotiza y hoy ve el costo (ver b4-roles.md)',
	'GET /api/inventory/material-cost': 'decisión del dueño: el vendedor cotiza y hoy ve el costo (ver b4-roles.md)',
};
const flagged = api.filter(
	(a) =>
		(MONEY.test(a.route) || HR.test(a.route)) &&
		(a.roles.includes(ALL) || a.roles.includes('vendedor') || a.roles.includes('technician')),
);

const cell = (roles, filters) =>
	(roles.includes(ALL) ? ALL : roles.join(', ')) + (filters ? ` (parte sólo para: ${filters.join(', ')})` : '');
const md = [
	'# Matriz de roles — pantallas y API',
	'',
	'Generado por `node scripts/role-matrix.mjs` desde el código (B4 de [plan.md](../plan.md)). No editar a mano.',
	'',
	'Lo que el navegador puede hacer directo contra la base (la otra puerta) se mide con',
	'`node scripts/check-role-access.mjs`; el resultado está en [b4-roles.md](b4-roles.md).',
	'',
	`## Rutas de dinero o RR.HH. abiertas a vendedor o técnico (${flagged.length})`,
	'',
	'| Ruta | Método | Roles | Revisada |',
	'|---|---|---|---|',
	...flagged.map((a) => `| \`${a.route}\` | ${a.method} | ${cell(a.roles, a.filters)} | ${REVIEWED[`${a.method} ${a.route}`] ?? '**pendiente**'} |`),
	'',
	`## Pantallas (${screens.length})`,
	'',
	'`<ProtectedRoute allowedRoles>` — comodidad, no seguridad: los datos los cuida la API.',
	'',
	'| Pantalla | Roles |',
	'|---|---|',
	...screens.map((s) => `| \`${s.route}\` | ${cell(s.roles)} |`),
	'',
	`## API (${api.length} manejadores)`,
	'',
	'| Ruta | Método | Roles |',
	'|---|---|---|',
	...api.map((a) => `| \`${a.route}\` | ${a.method} | ${cell(a.roles, a.filters)} |`),
	'',
];
fs.writeFileSync(path.join(root, 'docs/matriz-roles.md'), md.join('\n'));

const unresolved = [...api, ...screens].filter((x) => x.roles.some((r) => r.startsWith('?') || r === 'SIN requireAuth'));
console.log(`pantallas ${screens.length}, manejadores API ${api.length}, dinero/RR.HH. abiertos a vendedor o técnico: ${flagged.length}`);
for (const u of unresolved) console.log(`  ! ${u.method ?? 'pantalla'} ${u.route}: ${u.roles.join(', ')}`);
if (process.argv.includes('--check')) {
	const pending = flagged.filter((a) => !REVIEWED[`${a.method} ${a.route}`]);
	if (pending.length || unresolved.length) process.exit(1);
}
