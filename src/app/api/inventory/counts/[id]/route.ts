import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { isAuthError, requireAuth } from '@/lib/api-middleware';
import { supabaseAdmin } from '@/integrations/supabase/server';
import { countErrorMessage, countErrorStatus } from '@/lib/inventory-count-errors';

export const dynamic = 'force-dynamic';

const ResolveSchema = z.object({
  action: z.enum(['approve', 'reject']),
  note: z.string().max(1000).nullable().optional(),
});

/**
 * PATCH /api/inventory/counts/[id] — sólo admin (Q11, 2026-12-04: quien compra
 * y guarda el papel no corrige su propio stock). Aprobar crea el ajuste por el
 * camino normal de stock; rechazar no mueve nada. Un rechazo pide el motivo:
 * sin él, quien contó no sabe qué volver a revisar.
 */
export async function PATCH(req: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const auth = await requireAuth(['admin']);
  if (isAuthError(auth)) return auth;
  const { id } = await params;
  if (!z.string().guid().safeParse(id).success) {
    return NextResponse.json({ error: 'Conteo inválido' }, { status: 400 });
  }

  const parsed = ResolveSchema.safeParse(await req.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json({ error: 'Acción inválida' }, { status: 400 });
  }
  const { action, note } = parsed.data;
  if (action === 'reject' && !note?.trim()) {
    return NextResponse.json({ error: 'Indica por qué se rechaza el conteo.' }, { status: 400 });
  }

  const { data, error } = await supabaseAdmin.rpc('resolver_conteo_inventario' as never, {
    p_count_id: id,
    p_approve: action === 'approve',
    p_by: auth.id,
    p_note: note ?? null,
  } as never);

  if (error) {
    return NextResponse.json({ error: countErrorMessage(error) }, { status: countErrorStatus(error) });
  }
  return NextResponse.json({ count: data });
}
