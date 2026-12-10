import { describe, it, expect } from 'vitest';
import { isUsage } from '@/lib/stock-usage';

describe('isUsage', () => {
	it('cuenta el consumo de una OT y el retiro para OT externa', () => {
		expect(isUsage('consumption')).toBe(true);
		expect(isUsage('issue_external_ot')).toBe(true);
	});

	it('no cuenta ajustes, compras ni devoluciones', () => {
		for (const t of ['adjustment_in', 'adjustment_out', 'purchase', 'return_to_stock', '', null, undefined]) {
			expect(isUsage(t)).toBe(false);
		}
	});
});
