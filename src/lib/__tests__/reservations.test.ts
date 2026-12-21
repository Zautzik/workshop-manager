import { describe, expect, it } from 'vitest';
import { overlapWarning, shortageWarning } from '@/lib/reservations';

const r = (ot_number: string, faltan: number, ot_id: string | null = ot_number) => ({
	ot_id, external_ot_number: ot_id ? null : ot_number, ot_number, faltan,
});

describe('avisos de reserva', () => {
	it('sin tomar nada reservado no hay aviso', () => {
		expect(shortageWarning(0, [r('100', 5)], {})).toBeNull();
	});
	it('nombra a las OT que quedaron cortas, no a la propia', () => {
		const m = shortageWarning(30, [r('100', 1200), r('200', 5), r('300', 0)], { otId: '200' });
		expect(m).toBe('Esta salida usó 30 que estaban reservados. Quedó corta: OT 100 (le faltan 1.200).');
	});
	it('una OT de papel propia se reconoce sin importar mayúsculas ni espacios', () => {
		const m = shortageWarning(3, [r('a-1', 2, null), r('b-2', 1, null)], { externalOt: ' A-1 ' });
		expect(m).not.toContain('a-1');
		expect(m).toContain('OT b-2');
	});
	it('avisa cuando se reserva más de lo que hay', () => {
		const base = { lot_number: 'L1', unit: 'pliego', disponible: 100, reservado_total: 130 };
		expect(overlapWarning({ ...base, faltan: 30 })).toMatch(/faltan 30/);
		expect(overlapWarning({ ...base, faltan: 0 })).toBeNull();
	});
});
