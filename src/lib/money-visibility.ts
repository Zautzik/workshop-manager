/**
 * Who sees money, and taking it out of a response for those who don't.
 *
 * B4 of plan.md (2026-11-30): routes open to the technician —or to everyone—
 * returned the cost of every lot and stock movement, the budgeted cost of each
 * operation, the price and margin of each OT, the energy and depreciation cost
 * of each machine. The rule: a technician sees no money, and HR sees only its
 * own (wages live in its own routes, already limited to admin/hr_manager).
 *
 * The vendedor keeps seeing money for now: the quote wizard works out the cost
 * in the browser before adding the margin, so hiding it means pricing on the
 * server. That is an owner decision (B4 notes in plan.md), not a silent change.
 *
 * Removal is by key, at any depth: an OT list embeds its operations, and a
 * field added later under a known name is covered without touching each route.
 */

import type { AppRole } from '@/types/app-role';

const SEES_MONEY: readonly AppRole[] = ['admin', 'manager', 'supervisor', 'vendedor'];

export function seesMoney(role: AppRole | string | null | undefined): boolean {
	return !!role && (SEES_MONEY as readonly string[]).includes(role);
}

/** Every column that is money, in the tables these routes return. */
export const MONEY_KEYS: ReadonlySet<string> = new Set([
	// inventory
	'unit_cost', 'oc_unit_cost', 'estimated_unit_cost', 'weighted_cost', 'latest_cost', 'total_received_cost',
	// OT and its operations
	'total_cost', 'subtotal', 'margin_pct', 'margin_amount', 'increment_amount', 'commission_amount',
	'total_price', 'unit_price', 'price',
	// machines
	'energy_cost_per_hr', 'maintenance_cost_monthly', 'depreciation_monthly',
]);

/**
 * Lo que cuesta lo que se compra. Abastecimiento (Q11, 2026-12-04) compra y
 * recibe, así que ve estas llaves; todo lo demás (precio y margen de OT, costo
 * de máquina) le sigue oculto. La venta además le queda cerrada por rol.
 */
export const PURCHASE_MONEY_KEYS: ReadonlySet<string> = new Set([
	'unit_cost', 'oc_unit_cost', 'estimated_unit_cost', 'weighted_cost', 'latest_cost', 'total_received_cost',
]);

/** A copy of `data` without money keys (any depth), keeping `keep`. Plain JSON data only. */
export function withoutMoney<T>(data: T, keep: ReadonlySet<string> = new Set()): T {
	if (Array.isArray(data)) return data.map((x) => withoutMoney(x, keep)) as T;
	if (data && typeof data === 'object' && !(data instanceof Date)) {
		const out: Record<string, unknown> = {};
		for (const [k, v] of Object.entries(data as Record<string, unknown>)) {
			if (!MONEY_KEYS.has(k) || keep.has(k)) out[k] = withoutMoney(v, keep);
		}
		return out as T;
	}
	return data;
}

/** `data` as this role may see it. */
export function forRole<T>(role: AppRole | string | null | undefined, data: T): T {
	if (seesMoney(role)) return data;
	return withoutMoney(data, role === 'abastecimiento' ? PURCHASE_MONEY_KEYS : undefined);
}
