import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { isAuthError, requireAuth } from '@/lib/api-middleware';
import { supabaseAdmin } from '@/integrations/supabase/server';
import { fetchAll, truncationNote } from '@/lib/fetch-all';
import { localDate, purchaseReport, type ReportTx } from '@/lib/purchase-reports';

export const dynamic = 'force-dynamic';

const Day = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'fecha YYYY-MM-DD');

const QuerySchema = z
	.object({
		from: Day.optional(),
		to: Day.optional(),
		groupBy: z.enum(['paper', 'item']).default('paper'),
		leadTimeWeeks: z.coerce.number().int().min(0).max(26).default(2),
	})
	.refine((q) => !q.from || !q.to || q.from <= q.to, { message: '«desde» es posterior a «hasta»' });

const TX_TYPES = ['purchase', 'consumption', 'issue_external_ot', 'return_to_stock', 'adjustment_in', 'adjustment_out'] as const;

/**
 * GET /api/purchases/reports?from&to&groupBy=paper|item&leadTimeWeeks=2
 *
 * Comprado vs usado, stock de hoy y sugerencia de pedido, por papel (todos los
 * proveedores) o por ítem. El cálculo vive en src/lib/purchase-reports.ts.
 * Sin fechas: las últimas 26 semanas hasta hoy (hora de Chile).
 *
 * Lo ven quienes compran o controlan: el costo de compra es dinero de compras
 * (Q11), nunca dinero de venta, así que no hay nada que ocultar por rol.
 */
export async function GET(req: NextRequest) {
	const auth = await requireAuth(['admin', 'manager', 'supervisor', 'abastecimiento']);
	if (isAuthError(auth)) return auth;

	const parsed = QuerySchema.safeParse(Object.fromEntries(new URL(req.url).searchParams));
	if (!parsed.success) {
		return NextResponse.json({ error: parsed.error.issues[0]?.message ?? 'Parámetros inválidos' }, { status: 400 });
	}

	const today = localDate(new Date().toISOString());
	const to = parsed.data.to ?? today;
	const from =
		parsed.data.from ??
		new Date(new Date(`${to}T00:00:00Z`).getTime() - 26 * 7 * 86_400_000).toISOString().slice(0, 10);

	// Un día de margen a cada lado en UTC: el corte exacto por día de Chile lo hace la librería.
	const fromUtc = new Date(new Date(`${from}T00:00:00Z`).getTime() - 86_400_000).toISOString();
	const toUtc = new Date(new Date(`${to}T00:00:00Z`).getTime() + 2 * 86_400_000).toISOString();

	try {
		const [items, txs, lots] = await Promise.all([
			fetchAll<{ id: string; name: string; unit: string | null; grammage_gsm: number | null; sheet_width_cm: number | null; sheet_height_cm: number | null; min_stock: number | null; is_active: boolean | null }>(
				(a, b) =>
					supabaseAdmin
						.from('inventory_items')
						.select('id, name, unit, grammage_gsm, sheet_width_cm, sheet_height_cm, min_stock, is_active')
						.order('id')
						.range(a, b),
			),
			fetchAll<ReportTx>(
				(a, b) =>
					supabaseAdmin
						.from('inventory_stock_transactions')
						.select('item_id, lot_id, tx_type, quantity, unit_cost, reference_code, created_at')
						.in('tx_type', TX_TYPES)
						.gte('created_at', fromUtc)
						.lt('created_at', toUtc)
						.order('id')
						.range(a, b),
				{ max: 200_000 },
			),
			// Todos, también los agotados: de ellos sale el proveedor de lo ya gastado.
			fetchAll<{ id: string; item_id: string; quantity_available: number; supplier_name: string | null }>(
				(a, b) =>
					supabaseAdmin
						.from('inventory_lots')
						.select('id, item_id, quantity_available, supplier_name')
						.order('id')
						.range(a, b),
			),
		]);

		// El mínimo de un ítem inactivo no debe pedir compras.
		const itemRows = items.rows.map((i) => (i.is_active === false ? { ...i, min_stock: 0 } : i));

		const report = purchaseReport({
			txs: txs.rows,
			items: itemRows,
			lots: lots.rows,
			from,
			to,
			groupBy: parsed.data.groupBy,
			leadTimeWeeks: parsed.data.leadTimeWeeks,
		});

		const warning =
			truncationNote(txs, 'movimientos') ?? truncationNote(lots, 'lotes') ?? truncationNote(items, 'ítems');
		return NextResponse.json({ data: report, warning });
	} catch (err) {
		return NextResponse.json({ error: err instanceof Error ? err.message : 'Error' }, { status: 500 });
	}
}
