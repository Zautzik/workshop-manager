import { NextResponse } from 'next/server';
import { isAuthError, requireAuth } from '@/lib/api-middleware';
import { supabaseAdmin } from '@/integrations/supabase/server';
import { forRole } from '@/lib/money-visibility';
import { stockByPaper } from '@/lib/paper-stock';

export const dynamic = 'force-dynamic';

/**
 * GET /api/inventory/by-paper — stock por papel, todos los proveedores.
 *
 * Un ítem es un papel y el proveedor va en el lote (2026-12-21); si el catálogo
 * tiene el mismo papel repetido, esta ruta junta los
 * ítems del mismo material + gramaje + tamaño y reparte el saldo por proveedor
 * del lote. La regla vive en src/lib/paper-stock.ts. Sin parámetros.
 *
 * El saldo es el físico (`quantity_available`), el mismo que se cuenta en
 * bodega; lo reservado para OTs se ve en Lotes.
 */
export async function GET() {
  const auth = await requireAuth(['admin', 'manager', 'supervisor', 'technician', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const [items, lots] = await Promise.all([
    supabaseAdmin
      .from('inventory_items')
      .select('id, name, unit, grammage_gsm, sheet_width_cm, sheet_height_cm, min_stock')
      .eq('is_active', true)
      .limit(5000),
    supabaseAdmin
      .from('inventory_lots')
      .select('item_id, supplier_name, quantity_available, unit_cost')
      .gt('quantity_available', 0)
      .limit(20000),
  ]);

  const error = items.error ?? lots.error;
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });

  // El costo se quita antes de agrupar: un rol sin dinero recibe el promedio en null.
  const visibleLots = forRole(auth.role, lots.data ?? []);
  const data = stockByPaper(items.data ?? [], visibleLots);

  return NextResponse.json({ data });
}
