#!/usr/bin/env node
/**
 * Regression check: reservations warn, they don't block (owner, 2026-12-21).
 * When two manual movements race for the same lot, what each one took from
 * another OT's reservation must add up exactly, and the physical balance must
 * never go below zero.
 *
 * Exercises the trigger sync_inventory_lot_quantities()
 * (supabase/migrations/20261221120000_reservas_avisan_no_bloquean.sql) through
 * `inventory_stock_transactions`, the table every channel writes to, so it
 * doesn't need the Next.js app running.
 *
 * SAFETY: writes and deletes real rows. The credentials come from
 * `supabase status`, which only knows the stack on this machine, and the host
 * is checked again below.
 *
 * Usage: npx supabase start && node scripts/verify-lot-reservation-race.mjs
 * Exit:  0 pass, 1 fail
 */

import { execSync } from 'node:child_process';

const env = {};
for (const linea of execSync('npx supabase status -o env', { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).split('\n')) {
	const m = linea.match(/^([A-Z_]+)="?(.*?)"?\s*$/);
	if (m) env[m[1]] = m[2];
}
const URL_BASE = env.API_URL;
const LLAVE = env.SERVICE_ROLE_KEY;

if (!URL_BASE || !LLAVE) {
	console.error('Faltan NEXT_PUBLIC_SUPABASE_URL o SUPABASE_SERVICE_ROLE_KEY en .env.local');
	process.exit(1);
}
if (!/^https?:\/\/(127\.0\.0\.1|localhost)(:|\/)/.test(URL_BASE)) {
	console.error(
		`Este script inserta y BORRA filas de prueba. NEXT_PUBLIC_SUPABASE_URL (${URL_BASE}) no es local — abortando por seguridad.`,
	);
	process.exit(1);
}

const headers = { apikey: LLAVE, Authorization: `Bearer ${LLAVE}`, 'Content-Type': 'application/json' };

async function post(tabla, fila) {
	const res = await fetch(`${URL_BASE}/rest/v1/${tabla}`, {
		method: 'POST',
		headers: { ...headers, Prefer: 'return=representation' },
		body: JSON.stringify(fila),
	});
	const text = await res.text();
	let json = null;
	try { json = JSON.parse(text); } catch { /* not json */ }
	return { ok: res.ok, status: res.status, json, text };
}

async function rpc(nombre, args) {
	const res = await fetch(`${URL_BASE}/rest/v1/rpc/${nombre}`, { method: 'POST', headers, body: JSON.stringify(args) });
	const text = await res.text();
	let json = null;
	try { json = JSON.parse(text); } catch { /* not json */ }
	return { ok: res.ok, status: res.status, json, text };
}

async function get(consulta) {
	const res = await fetch(`${URL_BASE}/rest/v1/${consulta}`, { headers });
	if (!res.ok) throw new Error(`GET ${consulta} -> ${res.status} ${await res.text()}`);
	return res.json();
}

async function del(tabla, filtro) {
	await fetch(`${URL_BASE}/rest/v1/${tabla}?${filtro}`, { method: 'DELETE', headers: { ...headers, Prefer: 'return=minimal' } });
}

const sufijo = Date.now().toString(36);
let fail = 0;
const ok = (m) => console.log(`  ✓ ${m}`);
const bad = (m) => { fail += 1; console.error(`  ✗ ${m}`); };

async function main() {
	console.log('\n■ Reserva vs. movimiento manual concurrente\n');

	const item = await post('inventory_items', {
		sku: `TEST-RACE-${sufijo}`,
		name: `[TEST] Papel de prueba ${sufijo}`,
		category: 'product_input',
		unit: 'hojas',
	});
	if (!item.ok) return bad(`crear item -> ${item.status} ${item.text}`);
	const itemId = item.json[0].id;
	ok(`item de prueba creado (${itemId})`);

	const lot = await post('inventory_lots', {
		item_id: itemId,
		lot_number: `L-TEST-${sufijo}`,
		quantity_received: 100,
		quantity_available: 100,
		unit_cost: 10,
	});
	if (!lot.ok) return bad(`crear lote -> ${lot.status} ${lot.text}`);
	const lotId = lot.json[0].id;
	ok(`lote de prueba creado con 100 disponibles (${lotId})`);

	const otA = await post('ots', { ot_number: `TEST-RACE-A-${sufijo}`, client_name: '[TEST] Cliente A' });
	const otB = await post('ots', { ot_number: `TEST-RACE-B-${sufijo}`, client_name: '[TEST] Cliente B' });
	if (!otA.ok) return bad(`crear OT-A -> ${otA.status} ${otA.text}`);
	if (!otB.ok) return bad(`crear OT-B -> ${otB.status} ${otB.text}`);
	const otAId = otA.json[0].id;
	const otBId = otB.json[0].id;
	ok('dos OTs de prueba creadas');

	// OT-A reserva 80 de los 100 disponibles. Libre para cualquier otra OT: 20.
	const reserva = await rpc('reservar_lote', { p_lot_id: lotId, p_ot_id: otAId, p_quantity: 80 });
	if (!reserva.ok) return bad(`reservar_lote -> ${reserva.status} ${reserva.text}`);
	ok('OT-A reserva 80/100 -> quedan 20 libres para cualquier otra OT');

	// Dos movimientos MANUALES a la vez contra OT-B, 15 cada uno. La reserva
	// avisa, no bloquea (dueño, 2026-12-21): entran los dos. Lo que tiene que
	// sostenerse compitiendo por el mismo lote es la CUENTA: el primero usa lo
	// libre (0 tomado) y el segundo se pasa en 10. Si alguno midiera un saldo
	// viejo, la suma no daría 10.
	const movimiento = (quantity) =>
		post('inventory_stock_transactions', {
			item_id: itemId,
			lot_id: lotId,
			tx_type: 'consumption',
			quantity,
			work_order_id: otBId,
			reference_code: `TEST-RACE-${sufijo}`,
		});
	const saldo = async () => Number((await get(`inventory_lots?id=eq.${lotId}&select=quantity_available`))[0].quantity_available);

	const juntos = await Promise.all([movimiento(15), movimiento(15)]);
	if (juntos.every((r) => r.ok)) {
		ok('los dos movimientos concurrentes entraron: la reserva no bloquea');
		const tomado = juntos.reduce((s, r) => s + Number(r.json[0].reserved_taken), 0);
		if (tomado === 10) ok('entre los dos quedaron registrados 10 tomados de la reserva de OT-A');
		else bad(`se esperaban 10 tomados de la reserva; quedaron ${tomado}`);
	} else {
		bad(`se esperaban 2 aceptados: ${juntos.map((r) => `${r.status} ${r.text}`).join(' | ')}`);
	}
	const trasDos = await saldo();
	if (trasDos === 70) ok('quedan 70');
	else bad(`quedaron ${trasDos}, se esperaban 70`);

	// El saldo físico sí es un límite: 60 + 60 sobre 70, entra uno solo.
	const grandes = await Promise.all([movimiento(60), movimiento(60)]);
	const rechazos = grandes.filter((r) => !r.ok);
	if (rechazos.length === 1 && /Insufficient stock/i.test(rechazos[0].text)) ok('de dos salidas de 60 entró una; la otra se rechazó por saldo');
	else bad(`se esperaba 1 rechazo por saldo: ${grandes.map((r) => `${r.status} ${r.ok ? '' : r.text}`).join(' | ')}`);
	const final = await saldo();
	if (final === 10) ok('quedan 10: el lote nunca baja de cero');
	else bad(`quedaron ${final}, se esperaban 10`);

	if (fail === 0) {
		await del('notifications', `resource_id=eq.${lotId}`);
		await del('inventory_stock_transactions', `reference_code=eq.TEST-RACE-${sufijo}`);
		await del('inventory_reservations', `lot_id=eq.${lotId}`);
		await del('inventory_lots', `id=eq.${lotId}`);
		await del('inventory_items', `id=eq.${itemId}`);
		await del('ots', `id=in.(${otAId},${otBId})`);
		console.log('\n  (filas de prueba borradas)');
	} else {
		console.log(
			`\n  Filas de prueba conservadas para inspección: item=${itemId} lot=${lotId} ot_a=${otAId} ot_b=${otBId}`,
		);
	}
}

const started = Date.now();
await main();
const secs = ((Date.now() - started) / 1000).toFixed(1);
if (fail > 0) {
	console.error(`\nFALLÓ (${fail}) en ${secs}s`);
	process.exit(1);
}
console.log(`\nOK en ${secs}s`);
