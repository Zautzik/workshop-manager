/**
 * Las reservas avisan, no bloquean (dueño, 2026-12-21).
 *
 * Quién está corto lo dice la vista `inventory_reservas_estado` (el que reservó
 * primero va primero); acá sólo se escribe el aviso.
 */

const fmt = (n: number) => n.toLocaleString('es-CL', { maximumFractionDigits: 2 });

export interface ShortReservation {
	ot_id: string | null;
	external_ot_number: string | null;
	ot_number: string;
	faltan: number | string;
}

export interface ReservationResult {
	lot_number: string;
	unit: string;
	reservado_total: number;
	disponible: number;
	faltan: number;
}

const same = (a?: string | null, b?: string | null) => !!a && !!b && a.trim().toUpperCase() === b.trim().toUpperCase();

/** Una salida tomó `taken` de lo reservado para otras OTs. `null` si no tomó nada. */
export function shortageWarning(
	taken: number,
	reservations: ShortReservation[],
	own: { otId?: string | null; externalOt?: string | null },
): string | null {
	if (!(taken > 0)) return null;
	const short = reservations.filter(
		(r) => Number(r.faltan) > 0 && !(own.otId && r.ot_id === own.otId) && !same(r.external_ot_number, own.externalOt),
	);
	if (short.length === 0) return `Esta salida usó ${fmt(taken)} que estaban reservados para otra OT.`;
	const list = short.map((r) => `OT ${r.ot_number} (le faltan ${fmt(Number(r.faltan))})`).join(', ');
	return `Esta salida usó ${fmt(taken)} que estaban reservados. ${short.length === 1 ? 'Quedó corta' : 'Quedaron cortas'}: ${list}.`;
}

/** Entre todas las reservas del lote suman más que el papel que hay. */
export function overlapWarning(r: ReservationResult | null): string | null {
	const missing = Number(r?.faltan ?? 0);
	if (!r || !(missing > 0)) return null;
	return `El lote ${r.lot_number} tiene ${fmt(Number(r.disponible))} ${r.unit} y ya hay ${fmt(Number(r.reservado_total))} reservados: faltan ${fmt(missing)} para todas las OT.`;
}
