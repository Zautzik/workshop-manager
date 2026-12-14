import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { units } from '@/lib/limits';
import { isAuthError, requireAuth } from '@/lib/api-middleware';
import { supabaseAdmin } from '@/integrations/supabase/server';
import { summarizeCountsByItem } from '@/lib/inventory-count';
import { countErrorStatus } from '@/lib/inventory-count-errors';

export const dynamic = 'force-dynamic';

/**
 * Conteo físico (etapa 1). Registrar es de quien cuenta (Abastecimiento,
 * supervisor, admin); aprobar la diferencia es sólo de admin, en
 * /api/inventory/counts/[id]. Ver la migración 20261214120000.
 */

const STATUSES = ['pending', 'approved', 'rejected', 'superseded'] as const;

const QuerySchema = z.object({
  status: z.enum(STATUSES).optional(),
  since: z.coerce.date().optional(),
});

// GET /api/inventory/counts?status=pending&since=2026-12-01
// Sin `since`: los últimos 30 días. `summary` mide la prueba de ±2% por papel
// sobre el último conteo vigente (pendiente o aprobado) de cada lote.
export async function GET(req: NextRequest) {
  const auth = await requireAuth(['admin', 'manager', 'supervisor', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const sp = req.nextUrl.searchParams;
  const query = QuerySchema.safeParse({
    status: sp.get('status') ?? undefined,
    since: sp.get('since') ?? undefined,
  });
  if (!query.success) {
    return NextResponse.json({ error: 'Filtro de conteos inválido' }, { status: 400 });
  }
  const { status } = query.data;
  const since = query.data.since ?? new Date(Date.now() - 30 * 86_400_000);

  let q = supabaseAdmin
    .from('inventory_counts' as any)
    .select(
      'id, lot_id, item_id, counted_quantity, system_quantity, difference, notes, counted_by, counted_at, ' +
      'status, reviewed_by, reviewed_at, review_note, adjustment_tx_id, ' +
      'inventory_lots ( lot_number, supplier_name ), inventory_items ( name, unit )'
    )
    .gte('counted_at', since.toISOString())
    .order('counted_at', { ascending: false })
    .limit(2000);
  if (status) q = q.eq('status', status);

  const { data, error } = await q;
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });

  const counts = ((data ?? []) as any[]).map((r) => ({
    id: r.id,
    lot_id: r.lot_id,
    item_id: r.item_id,
    lot_number: r.inventory_lots?.lot_number ?? null,
    supplier_name: r.inventory_lots?.supplier_name ?? null,
    item_name: r.inventory_items?.name ?? null,
    unit: r.inventory_items?.unit ?? null,
    counted_quantity: Number(r.counted_quantity),
    system_quantity: Number(r.system_quantity),
    difference: Number(r.difference),
    notes: r.notes,
    counted_by: r.counted_by,
    counted_at: r.counted_at,
    status: r.status,
    reviewed_by: r.reviewed_by,
    reviewed_at: r.reviewed_at,
    review_note: r.review_note,
    adjustment_tx_id: r.adjustment_tx_id,
  }));

  // Más viejo primero, para que en el resumen el último conteo del lote pise al anterior.
  const vigentes = counts.filter((c) => c.status === 'pending' || c.status === 'approved').reverse();
  const names = new Map(counts.map((c) => [c.item_id, { item_name: c.item_name, unit: c.unit }]));
  const summary = summarizeCountsByItem(vigentes).map((s) => ({ ...s, ...names.get(s.item_id) }));

  return NextResponse.json({ counts, summary, since: since.toISOString() });
}

const CountSchema = z.object({
  counts: z
    .array(
      z.object({
        lot_id: z.string().guid(),
        counted_quantity: units().min(0),
        notes: z.string().max(1000).nullable().optional(),
      }),
    )
    .min(1)
    .max(500),
});

// POST /api/inventory/counts — una hoja de conteo: un renglón por lote.
// Cada renglón se guarda por separado (uno que falla no bota la hoja entera) y
// la respuesta dice cuál falló y por qué.
export async function POST(req: NextRequest) {
  const auth = await requireAuth(['admin', 'supervisor', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const parsed = CountSchema.safeParse(await req.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json(
      { error: 'Conteo inválido', details: parsed.error.flatten().fieldErrors },
      { status: 400 },
    );
  }

  const saved: unknown[] = [];
  const failed: { lot_id: string; error: string; code: string | null }[] = [];
  for (const c of parsed.data.counts) {
    const { data, error } = await supabaseAdmin.rpc('registrar_conteo_inventario' as never, {
      p_lot_id: c.lot_id,
      p_counted: c.counted_quantity,
      p_by: auth.id,
      p_notes: c.notes ?? null,
    } as never);
    if (error) failed.push({ lot_id: c.lot_id, error: error.message, code: error.code ?? null });
    else saved.push(data);
  }

  if (saved.length === 0) {
    const status = countErrorStatus({ code: failed[0]?.code, message: failed[0]?.error });
    return NextResponse.json({ error: failed[0]?.error ?? 'No se guardó el conteo', failed }, { status });
  }
  return NextResponse.json({ saved, failed }, { status: failed.length ? 207 : 201 });
}
