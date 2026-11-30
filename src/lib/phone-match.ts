/**
 * Who a phone number belongs to, comparing digits only.
 *
 * Meta sends the sender as digits («56912345678»); people type phones with
 * spaces and «+» («+56 9 1234 5678»). Comparing the text never matched those
 * (D2 review, 2026-11-30: 38 of 39 staff on staging). A Chilean mobile is 9
 * digits after the country code, so the last 9 digits identify the line with
 * or without «56».
 */

const SIGNIFICANT = 9;

export const phoneDigits = (s: string | null | undefined): string => (s ?? '').replace(/\D/g, '');

export interface PhoneOwner {
	id: string;
	full_name: string;
	phone: string | null;
}

/**
 * The one person whose phone matches `from`, or null. Two people with the same
 * number is null too: a report attributed to the wrong person writes cost to
 * the wrong person, so it goes to review instead of to whoever came first.
 */
export function pickEmployeeByPhone<T extends PhoneOwner>(from: string, people: T[]): T | null {
	const sent = phoneDigits(from);
	if (sent.length < 8) return null;
	const tail = sent.slice(-SIGNIFICANT);
	const hits = people.filter((p) => {
		const d = phoneDigits(p.phone);
		return d.length >= 8 && d.slice(-SIGNIFICANT) === tail;
	});
	return hits.length === 1 ? hits[0] : null;
}
