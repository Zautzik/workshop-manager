import { describe, it, expect } from 'vitest';
import { pickEmployeeByPhone } from '@/lib/phone-match';

/**
 * Who sent a WhatsApp report (found in the D2 review, 2026-11-30).
 *
 * Meta sends the sender as digits only («56912345678»). Phones are stored the
 * way people type them («+56 9 1234 5678»): 38 of 39 on staging. The lookup
 * compared the raw text — exact, then `ilike '%912345678'` — and neither can
 * match through the spaces, so those people's reports arrived from an
 * «unknown» sender. Probed against the local copy of staging: 3 of 3 missed.
 */
const people = [
	{ id: 'ana', full_name: 'Ana', phone: '+56 9 1234 5678' },
	{ id: 'luis', full_name: 'Luis', phone: '+56987654321' },
	{ id: 'eva', full_name: 'Eva', phone: '9 5555 0000' },
	{ id: 'sin', full_name: 'Sin teléfono', phone: null },
];

describe('pickEmployeeByPhone', () => {
	it('matches a phone stored with spaces against the digits Meta sends', () => {
		expect(pickEmployeeByPhone('56912345678', people)?.id).toBe('ana');
	});

	it('still matches the compact form, and numbers sent without country code', () => {
		expect(pickEmployeeByPhone('56987654321', people)?.id).toBe('luis');
		expect(pickEmployeeByPhone('955550000', people)?.id).toBe('eva');
		expect(pickEmployeeByPhone('+56 9 5555 0000', people)?.id).toBe('eva');
	});

	it('nobody, rather than a guess, when nothing matches', () => {
		expect(pickEmployeeByPhone('56911112222', people)).toBeNull();
		expect(pickEmployeeByPhone('123', people)).toBeNull();
	});

	it('nobody when two people share the number: the report goes to review, not to whoever came first', () => {
		const twins = [...people, { id: 'ana2', full_name: 'Ana bis', phone: '912345678' }];
		expect(pickEmployeeByPhone('56912345678', twins)).toBeNull();
	});
});
