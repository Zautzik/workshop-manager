/**
 * Una OT cancelada salió del flujo (B9 de plan.md).
 *
 * La cancelación es una marca (`ots.cancelled_at`), no un estado: la OT
 * conserva su `status` para decir hasta dónde llegó. Por eso cualquier lectura
 * que filtre por estado la sigue viendo como activa. Hasta 2026-12-01 sólo
 * `/api/ots` la escondía; Planificación, Pre-Prensa, las pasadas abiertas, la
 * bandeja, Planta y las analíticas la seguían mostrando, y su ingreso contaba
 * en Rentabilidad.
 *
 * Tres usos:
 *   - una consulta a `ots` → `.is('cancelled_at', null)` (ACTIVE_OTS_FILTER);
 *   - filas de otra tabla o vista con `ot_id` → `withoutCancelled`, con el
 *     conjunto de `cancelledOtIds` (pocas OT se cancelan: una lectura chica);
 *   - una acción sobre una OT → `cancelledRefusal` devuelve el motivo.
 *
 * Lo histórico NO se filtra: la ficha, la bitácora, el expediente y el retiro
 * de producto (recall) tienen que seguir encontrando una OT cancelada.
 */

import type { SupabaseClient } from '@supabase/supabase-js';

/** Las OT canceladas, para filtrar filas que no son de `ots`. */
export async function cancelledOtIds(db: SupabaseClient): Promise<Set<string>> {
	const { data, error } = await db.from('ots').select('id').not('cancelled_at', 'is', null);
	if (error) {
		// Sin la columna (base anterior a 20261128120000) no hay canceladas.
		if (/cancelled_at.*does not exist/i.test(error.message)) return new Set();
		throw new Error(`No se pudieron leer las OT canceladas: ${error.message}`);
	}
	return new Set(((data ?? []) as { id: string }[]).map((r) => r.id));
}

/** Saca las filas de OT canceladas. `key` es la columna que nombra la OT. */
export function withoutCancelled<T extends Record<string, unknown>>(rows: T[], cancelled: Set<string>, key: keyof T = 'ot_id' as keyof T): T[] {
	if (cancelled.size === 0) return rows;
	return rows.filter((r) => !cancelled.has(String(r[key] ?? '')));
}

export interface CancelledOt {
	ot_number: string | null;
	cancel_reason: string | null;
}

/** Las OT canceladas con su número y motivo, por id. */
export async function cancelledOts(db: SupabaseClient): Promise<Map<string, CancelledOt>> {
	const { data, error } = await db.from('ots').select('id, ot_number, cancel_reason').not('cancelled_at', 'is', null);
	if (error) {
		if (/cancelled_at.*does not exist/i.test(error.message)) return new Map();
		throw new Error(`No se pudieron leer las OT canceladas: ${error.message}`);
	}
	return new Map(((data ?? []) as ({ id: string } & CancelledOt)[]).map((r) => [r.id, { ot_number: r.ot_number, cancel_reason: r.cancel_reason }]));
}

/**
 * Marca las filas de una OT cancelada sin sacarlas (`ot_cancelled`,
 * `ot_cancel_reason`). Para los partes por revisar: el dueño decidió
 * (2026-11-30) que una OT cancelada todavía acepta costos tardíos, así que el
 * parte se puede aprobar, pero quien revisa tiene que saber que la OT ya no
 * corre. Se reconoce por `ot_id` y, si falta, por `ot_number`.
 */
export function flagCancelled<T extends { ot_id?: string | null; ot_number?: string | null }>(
	rows: T[],
	cancelled: Map<string, CancelledOt>,
): (T & { ot_cancelled: boolean; ot_cancel_reason: string | null })[] {
	const byNumber = new Map<string, CancelledOt>();
	for (const c of cancelled.values()) if (c.ot_number) byNumber.set(c.ot_number, c);
	return rows.map((r) => {
		const c = (r.ot_id ? cancelled.get(r.ot_id) : undefined) ?? (r.ot_number ? byNumber.get(r.ot_number) : undefined);
		return { ...r, ot_cancelled: Boolean(c), ot_cancel_reason: c?.cancel_reason ?? null };
	});
}

/** El motivo para negar una acción sobre una OT cancelada, o null si sigue vigente. */
export async function cancelledRefusal(db: SupabaseClient, otId: string): Promise<string | null> {
	const { data, error } = await db.from('ots').select('ot_number, cancelled_at, cancel_reason').eq('id', otId).maybeSingle();
	if (error || !data) return null;
	const o = data as { ot_number: string | null; cancelled_at: string | null; cancel_reason: string | null };
	if (!o.cancelled_at) return null;
	return `La OT ${o.ot_number ?? ''} está cancelada${o.cancel_reason ? ` (${o.cancel_reason})` : ''}: ya no se trabaja ni se le carga nada nuevo.`.replace('OT  ', 'OT ');
}
