import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';

import { isAuthError, requireAuth } from '@/lib/api-middleware';
import { supabaseAdmin } from '@/integrations/supabase/server';
import { overlapWarning, type ReservationResult } from '@/lib/reservations';

export const dynamic = 'force-dynamic';

/**
 * Comprometer papel con una OT, o soltarlo.
 *
 * Elegir un lote en Compras anotaba de qué lote sale y nada más: otro vendedor
 * podía ofrecer el mismo pallet y otra OT consumirlo primero. El que llegaba
 * segundo se enteraba al escanear, con el trabajo montado.
 *
 * Una reserva avisa, no bloquea (dueño, 2026-12-21): reservar encima de otra OT
 * entra y devuelve `aviso`. Quien reservó primero va primero; el otro figura
 * con lo que le falta (`inventory_reservas_estado`).
 *
 * Reservar no toca el saldo físico —el papel sigue ahí— sino lo que se puede
 * PROMETER. Y vence solo: una reserva de un trabajo que se cayó suelta el papel
 * sin que nadie tenga que acordarse.
 */

/** Una OT de la app, o el número de una OT de papel. Una de las dos. */
const unaOT = (d: { ot_id?: string | null; external_ot_number?: string | null }) =>
  !!d.ot_id !== !!d.external_ot_number;
const UNA_OT = 'Indica una OT de la app o el número de una OT de papel, no las dos.';
const externalOt = z.string().trim().min(1).max(60).nullish();

/** GET ?lot_id= o ?ot_id= — reservas activas, con lo que le falta a cada una. */
export async function GET(req: NextRequest) {
  const auth = await requireAuth(['admin', 'manager', 'supervisor', 'vendedor', 'technician', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const q = z
    .object({ lot_id: z.string().guid().optional(), ot_id: z.string().guid().optional() })
    .refine((d) => !!d.lot_id || !!d.ot_id)
    .safeParse(Object.fromEntries(req.nextUrl.searchParams));
  if (!q.success) return NextResponse.json({ error: 'Indica un lote o una OT.' }, { status: 400 });

  let consulta = supabaseAdmin
    .from('inventory_reservas_estado' as never)
    .select('id, lot_id, lot_number, ot_id, external_ot_number, ot_number, quantity, faltan, expires_at, created_at')
    .order('created_at');
  if (q.data.lot_id) consulta = consulta.eq('lot_id', q.data.lot_id);
  if (q.data.ot_id) consulta = consulta.eq('ot_id', q.data.ot_id);
  const { data, error } = await consulta;
  if (error) return NextResponse.json({ error: 'No se pudieron leer las reservas' }, { status: 500 });
  return NextResponse.json({ data });
}

const Reservar = z
  .object({
    lot_id: z.string().guid(),
    ot_id: z.string().guid().nullish(),
    external_ot_number: externalOt,
    quantity: z.coerce.number().positive(),
  })
  .refine(unaOT, { message: UNA_OT });

export async function POST(req: NextRequest) {
  const auth = await requireAuth(['admin', 'manager', 'supervisor', 'vendedor', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const parsed = Reservar.safeParse(await req.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json({ error: parsed.error.issues[0]?.message ?? 'Datos inválidos' }, { status: 400 });
  }

  const { data, error } = await supabaseAdmin.rpc('reservar_lote' as never, {
    p_lot_id: parsed.data.lot_id,
    p_ot_id: parsed.data.ot_id ?? null,
    p_quantity: parsed.data.quantity,
    p_by: auth.id,
    p_external_ot: parsed.data.external_ot_number ?? null,
  } as never);

  if (error) {
    // «El lote no tiene tanto» no es un fallo del sistema: es la respuesta. Se
    // muestra tal cual porque la función ya la escribe en el idioma del taller.
    return NextResponse.json({ error: error.message }, { status: 409 });
  }

  const aviso = overlapWarning(data as unknown as ReservationResult);
  return NextResponse.json({ reserva: data, ...(aviso ? { aviso } : {}) }, { status: 201 });
}

const Liberar = z.object({
  ot_id: z.string().guid().nullish(),
  external_ot_number: externalOt,
  lot_id: z.string().guid().nullish(),
  // Igual que anular una OC: una reserva que desaparece sin explicación es
  // indistinguible de un error.
  reason: z.string().min(5, 'Decí por qué se libera.').max(300),
}).refine(unaOT, { message: UNA_OT });

export async function DELETE(req: NextRequest) {
  const auth = await requireAuth(['admin', 'manager', 'supervisor', 'abastecimiento']);
  if (isAuthError(auth)) return auth;

  const parsed = Liberar.safeParse(await req.json().catch(() => null));
  if (!parsed.success) {
    return NextResponse.json(
      { error: parsed.error.issues[0]?.message ?? 'Datos inválidos' },
      { status: 400 }
    );
  }

  const { data, error } = await supabaseAdmin.rpc('liberar_reserva' as never, {
    p_ot_id: parsed.data.ot_id ?? null,
    p_lot_id: parsed.data.lot_id ?? null,
    p_motivo: parsed.data.reason,
    p_external_ot: parsed.data.external_ot_number ?? null,
  } as never);

  if (error) return NextResponse.json({ error: error.message }, { status: 400 });

  return NextResponse.json({ liberadas: data });
}
