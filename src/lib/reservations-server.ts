import { supabaseAdmin } from '@/integrations/supabase/server';
import { shortageWarning, type ShortReservation } from '@/lib/reservations';

/** El aviso para quien acaba de sacar papel. La salida ya está hecha: si no se
 *  puede leer a quién dejó corta, se avisa igual, sin el detalle. */
export async function takenWarning(args: {
	lotId: string;
	taken: number;
	otId?: string | null;
	externalOt?: string | null;
}): Promise<string | null> {
	if (!(args.taken > 0)) return null;
	const { data, error } = await supabaseAdmin
		.from('inventory_reservas_estado' as never)
		.select('ot_id, external_ot_number, ot_number, faltan')
		.eq('lot_id', args.lotId)
		.gt('faltan', 0)
		.order('created_at');
	if (error) console.error('No se pudo leer a quién dejó corta la salida:', error.message);
	return shortageWarning(args.taken, (data ?? []) as unknown as ShortReservation[], args);
}
