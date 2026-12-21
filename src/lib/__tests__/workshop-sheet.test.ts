import { describe, expect, it } from 'vitest';
import { buildWorkshopSheet } from '@/lib/workshop-sheet';
import { deadlineDay } from '@/lib/plant-calendar';
import type { Block, SchedOT } from '@/lib/production-scheduler';

const ot = (id: string, extra: Partial<SchedOT> = {}): SchedOT => ({
	id, ot_number: id, status: 'die_cutting', quantity: 1000, steps: [], client_name: `Cliente ${id}`, ...extra,
});
const block = (otId: string, step: Block['step'], start = 0): Block =>
	({ id: `${otId}:${step}:${start}`, otId, step, start, end: start + 1 }) as Block;

const opts = { today: '2026-12-21', until: '2026-12-28' };
const numbers = (r: ReturnType<typeof buildWorkshopSheet>, key: string) =>
	r.find((s) => s.key === key)?.days.map((d) => [d.delivery, d.tasks.map((t) => t.otNumber)]);

describe('deadlineDay', () => {
	it('es el día elegido, no el anterior: se guarda como medianoche UTC', () => {
		expect(deadlineDay('2026-12-24T00:00:00+00:00')).toBe('2026-12-24');
		expect(deadlineDay('2026-12-24')).toBe('2026-12-24');
		expect(deadlineDay(null)).toBeNull();
	});
});

describe('buildWorkshopSheet', () => {
	it('plegar y pegar son dos estaciones aunque el plan las junte', () => {
		const r = buildWorkshopSheet([block('1', 'plegado')], [ot('1', { finish_plegado: true, finish_pegado: true })], opts);
		expect(r.map((s) => s.key)).toEqual(['plegado', 'pegado']);
	});

	it('ordena por día de entrega; lo atrasado primero y lo sin fecha al final', () => {
		const ots = [
			ot('1', { deadline: '2026-12-24T00:00:00+00:00' }),
			ot('2', { deadline: null }),
			ot('3', { deadline: '2026-12-18T00:00:00+00:00' }),
			ot('4', { deadline: '2027-01-15T00:00:00+00:00' }), // fuera del rango
		];
		const r = buildWorkshopSheet(ots.map((o) => block(o.id, 'embalaje')), ots, opts);
		expect(numbers(r, 'embalaje')).toEqual([['2026-12-18', ['3']], ['2026-12-24', ['1']], [null, ['2']]]);
		expect(r[0].days[0].tasks[0].overdue).toBe(true);
		expect(r[0].days[1].tasks[0].overdue).toBe(false);
	});

	it('el mismo día, primero lo que ya está en el taller y después por hora del programa', () => {
		const d = { deadline: '2026-12-24' };
		const ots = [ot('1', d), ot('2', d), ot('3', { ...d, status: 'workshop' })];
		const r = buildWorkshopSheet([block('1', 'desglose', 5), block('2', 'desglose', 2), block('3', 'desglose', 9)], ots, opts);
		expect(numbers(r, 'desglose')).toEqual([['2026-12-24', ['3', '2', '1']]]);
	});

	it('un paso partido en dos bloques es una sola tarea', () => {
		const r = buildWorkshopSheet([block('1', 'embalaje', 1), block('1', 'embalaje', 8)], [ot('1')], opts);
		expect(r[0].total).toBe(1);
	});

	it('el UV es externo: no es tarea del taller, pero el resto de la OT sí', () => {
		const ots = [ot('1', { finish_uv_localizado: true }), ot('2', { finish_uv_localizado: true, finish_barniz: true })];
		const r = buildWorkshopSheet(ots.map((o) => block(o.id, 'terminaciones')), ots, opts);
		expect(r[0].days[0].tasks.map((t) => [t.otNumber, t.task])).toEqual([['2', 'Barniz']]);
	});

	it('las etapas de máquina no van en esta hoja', () => {
		expect(buildWorkshopSheet([block('1', 'offset'), block('1', 'troquelado')], [ot('1')], opts)).toEqual([]);
	});
});
