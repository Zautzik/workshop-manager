/**
 * Hoja del taller manual: qué hay que hacer en cada estación, ordenado por el
 * día de entrega (brecha 6 de plan.md §1b, aprobada por el dueño 2026-12-21).
 *
 * La Hoja de Producción agrupa por máquina y por hora. En el taller manual la
 * gente trabaja por estación (desglose, plegado, pegado…) y lo que manda es
 * qué se entrega primero. Sale del MISMO programa (`buildSchedule`): esta hoja
 * no decide nada, sólo lo mira desde otro lado.
 *
 * El UV se hace afuera (dueño, 2026-12-21): no es trabajo de una estación del
 * taller, así que no se lista como tal.
 */
import { deadlineDay } from '@/lib/plant-calendar';
import type { Block, SchedOT } from '@/lib/production-scheduler';

export const STATIONS = [
	{ key: 'desglose', label: 'Desglose' },
	{ key: 'plegado', label: 'Plegado' },
	{ key: 'pegado', label: 'Pegado' },
	{ key: 'terminaciones', label: 'Terminaciones' },
	{ key: 'revision', label: 'Revisión de etiquetas' },
	{ key: 'embalaje', label: 'Embalaje' },
] as const;

export type StationKey = (typeof STATIONS)[number]['key'];

const FINISHES: Array<[keyof SchedOT, string]> = [
	['finish_barniz', 'Barniz'],
	['finish_relieve', 'Relieve'],
	['finish_perforado', 'Perforado'],
	['finish_hot_stamping', 'Hot stamping'],
	['finish_numeracion', 'Numeración'],
];

/** Las estaciones de un bloque. Plegar y pegar son un paso del plan y dos estaciones. */
function stationsOf(block: Block, ot: SchedOT): Array<{ station: StationKey; task: string }> {
	switch (block.step) {
		case 'desglose':
			return [{ station: 'desglose', task: 'Desglose' }];
		case 'plegado': {
			const out: Array<{ station: StationKey; task: string }> = [];
			if (ot.finish_plegado) out.push({ station: 'plegado', task: 'Plegado' });
			if (ot.finish_pegado) out.push({ station: 'pegado', task: 'Pegado' });
			// Ruta declarada sin marcar ninguno: se muestra, no se pierde.
			return out.length ? out : [{ station: 'plegado', task: 'Plegado / pegado' }];
		}
		case 'terminaciones': {
			const names = FINISHES.filter(([f]) => ot[f]).map(([, name]) => name);
			if (names.length === 0 && ot.finish_uv_localizado) return [];
			return [{ station: 'terminaciones', task: names.join(', ') || 'Terminaciones' }];
		}
		case 'revision_etiquetas':
			return [{ station: 'revision', task: 'Revisión' }];
		case 'embalaje':
			return [{ station: 'embalaje', task: 'Embalaje' }];
		default:
			return [];
	}
}

export interface WorkshopTask {
	/** Bloque del programa + estación: estable, sirve de clave. */
	id: string;
	otId: string;
	otNumber: string;
	client: string | null;
	product: string | null;
	quantity: number | null;
	task: string;
	/** Día de entrega en la planta, YYYY-MM-DD; null si la OT no tiene fecha. */
	delivery: string | null;
	overdue: boolean;
	/** Ya está en el taller: se puede trabajar ahora. */
	here: boolean;
	/** Columna del Tablero en que está la OT. */
	status: string;
	/** Cuándo la espera el programa (ms). */
	start: number;
}

export interface WorkshopStation {
	key: StationKey;
	label: string;
	days: Array<{ delivery: string | null; tasks: WorkshopTask[] }>;
	total: number;
}

const WORKSHOP_STATUSES = new Set(['workshop', 'workshop_revision']);

/**
 * @param today  día de la planta, YYYY-MM-DD
 * @param until  último día de entrega a incluir. Lo atrasado y lo que no tiene
 *   fecha entran siempre: esconderlos es justo cómo se olvidan.
 */
export function buildWorkshopSheet(
	blocks: Block[],
	ots: SchedOT[],
	opts: { today: string; until: string },
): WorkshopStation[] {
	const byId = new Map(ots.map((o) => [o.id, o]));
	// Un paso puede venir partido en varios bloques: es una sola tarea.
	const tasks = new Map<string, WorkshopTask & { station: StationKey }>();

	for (const block of blocks) {
		const ot = byId.get(block.otId);
		if (!ot) continue;
		const delivery = deadlineDay(ot.deadline);
		if (delivery !== null && delivery > opts.until) continue;

		for (const { station, task } of stationsOf(block, ot)) {
			const id = `${ot.id}:${station}`;
			const prev = tasks.get(id);
			if (prev) {
				prev.start = Math.min(prev.start, block.start);
				continue;
			}
			tasks.set(id, {
				id,
				station,
				otId: ot.id,
				otNumber: ot.ot_number,
				client: ot.client_name ?? null,
				product: ot.product_name ?? null,
				quantity: ot.quantity == null ? null : Number(ot.quantity),
				task,
				delivery,
				overdue: delivery !== null && delivery < opts.today,
				here: WORKSHOP_STATUSES.has(ot.status),
				status: ot.status,
				start: block.start,
			});
		}
	}

	return STATIONS.map(({ key, label }) => {
		const own = [...tasks.values()].filter((t) => t.station === key);
		const byDay = new Map<string | null, WorkshopTask[]>();
		for (const { station: _station, ...t } of own) {
			byDay.set(t.delivery, [...(byDay.get(t.delivery) ?? []), t]);
		}
		const days = [...byDay.entries()]
			.map(([delivery, list]) => ({
				delivery,
				// Lo que ya está en el taller primero; después, por hora del programa.
				tasks: list.sort(
					(a, b) => Number(b.here) - Number(a.here) || a.start - b.start || a.otNumber.localeCompare(b.otNumber),
				),
			}))
			// Sin fecha, al final.
			.sort((a, b) => (a.delivery ?? '9999').localeCompare(b.delivery ?? '9999'));
		return { key, label, days, total: own.length };
	}).filter((s) => s.total > 0);
}
