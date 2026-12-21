'use client';

import { useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from '@/components/ui/dialog';

interface Reserva {
  id: string;
  lot_id: string;
  ot_id: string | null;
  external_ot_number: string | null;
  ot_number: string;
  quantity: number;
  faltan: number;
  expires_at: string;
}

const fmt = (n: number) => Number(n).toLocaleString('es-CL', { maximumFractionDigits: 2 });

/** Las reservas de un lote: quién lo espera, a quién le falta, reservar y liberar. */
export function ReservasDialog({ lot, ots, onClose, onChanged }: {
  lot: any | null;
  ots: any[];
  onClose: () => void;
  onChanged: () => void;
}) {
  const queryClient = useQueryClient();
  const [ot, setOt] = useState('');
  const [quantity, setQuantity] = useState('');
  const [releasing, setReleasing] = useState<string | null>(null);
  const [reason, setReason] = useState('');
  const [busy, setBusy] = useState(false);
  const unit = lot?.inventory_items?.unit ?? '';

  const { data: reservas = [], isLoading, isError } = useQuery({
    queryKey: ['inventory', 'reservations', lot?.id],
    enabled: !!lot,
    queryFn: async (): Promise<Reserva[]> => {
      const res = await fetch(`/api/lots/reserve?lot_id=${lot.id}`);
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se pudieron leer las reservas');
      return body.data ?? [];
    },
  });

  const send = async (method: 'POST' | 'DELETE', payload: Record<string, unknown>) => {
    setBusy(true);
    try {
      const res = await fetch('/api/lots/reserve', {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ lot_id: lot.id, ...payload }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) {
        toast.error(body?.error ?? 'No se pudo guardar');
        return false;
      }
      if (body?.aviso) toast.warning(body.aviso, { duration: 9000 });
      else toast.success(method === 'POST' ? 'Papel reservado' : 'Reserva liberada');
      queryClient.invalidateQueries({ queryKey: ['inventory', 'reservations'] });
      onChanged();
      return true;
    } catch {
      toast.error('No se pudo conectar con el servidor');
      return false;
    } finally {
      setBusy(false);
    }
  };

  const reserve = async () => {
    // El número escrito es de una OT de la app si calza con una; si no, es de papel.
    const number = ot.trim();
    const match = ots.find((o: any) => String(o.ot_number).trim().toUpperCase() === number.toUpperCase());
    const ok = await send('POST', {
      quantity: Number(quantity),
      ...(match ? { ot_id: match.id } : { external_ot_number: number }),
    });
    if (ok) {
      setOt('');
      setQuantity('');
    }
  };

  const release = async (r: Reserva) => {
    const ok = await send('DELETE', {
      reason: reason.trim(),
      ...(r.ot_id ? { ot_id: r.ot_id } : { external_ot_number: r.external_ot_number }),
    });
    if (ok) {
      setReleasing(null);
      setReason('');
    }
  };

  return (
    <Dialog open={!!lot} onOpenChange={(o) => { if (!o) { setReleasing(null); setReason(''); setOt(''); setQuantity(''); onClose(); } }}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Reservas del lote {lot?.lot_number}</DialogTitle>
          <DialogDescription>
            {lot?.inventory_items?.name} · hay {fmt(lot?.quantity_available ?? 0)} {unit}. Una reserva avisa, no bloquea: quien reservó primero va primero.
          </DialogDescription>
        </DialogHeader>

        <div className="divide-y rounded-md border">
          {isLoading && <p className="p-3 text-sm text-muted-foreground">Cargando…</p>}
          {isError && <p className="p-3 text-sm text-red-600">No se pudieron leer las reservas.</p>}
          {!isLoading && !isError && reservas.length === 0 && <p className="p-3 text-sm text-muted-foreground">Nadie tiene reservado este lote.</p>}
          {reservas.map((r) => (
            <div key={r.id} className="space-y-2 p-3 text-sm">
              <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
                <span className="font-medium">OT {r.ot_number}</span>
                {!r.ot_id && <span className="rounded-full bg-muted px-1.5 py-0.5 text-[10px] text-muted-foreground">OT de papel</span>}
                <span className="tabular-nums">{fmt(r.quantity)} {unit}</span>
                {Number(r.faltan) > 0 && (
                  <span className="rounded-full bg-red-500/15 px-1.5 py-0.5 text-xs font-medium tabular-nums text-red-700 dark:text-red-400">faltan {fmt(r.faltan)}</span>
                )}
                <span className="text-xs text-muted-foreground">vence {new Date(r.expires_at).toLocaleDateString('es-CL')}</span>
                <Button variant="ghost" size="sm" className="ml-auto h-7 text-xs" onClick={() => { setReleasing(releasing === r.id ? null : r.id); setReason(''); }}>
                  Liberar
                </Button>
              </div>
              {releasing === r.id && (
                <div className="flex gap-2">
                  <Input value={reason} onChange={(e) => setReason(e.target.value)} placeholder="¿Por qué se libera?" aria-label="Motivo para liberar" className="h-8 text-sm" />
                  <Button size="sm" className="h-8" disabled={busy || reason.trim().length < 5} onClick={() => release(r)}>Confirmar</Button>
                </div>
              )}
            </div>
          ))}
        </div>

        <div className="grid grid-cols-[1fr_8rem_auto] items-end gap-2">
          <div className="space-y-1">
            <Label htmlFor="reserva-ot">N° de OT (de la app o de papel)</Label>
            <Input id="reserva-ot" list="reserva-ots" value={ot} onChange={(e) => setOt(e.target.value)} placeholder="Ej: 41230" />
            <datalist id="reserva-ots">
              {ots.map((o: any) => <option key={o.id} value={o.ot_number}>{o.client_name}</option>)}
            </datalist>
          </div>
          <div className="space-y-1">
            <Label htmlFor="reserva-cantidad">Cantidad</Label>
            <Input id="reserva-cantidad" type="number" min={0} value={quantity} onChange={(e) => setQuantity(e.target.value)} />
          </div>
          <Button disabled={busy || !ot.trim() || !(Number(quantity) > 0)} onClick={reserve}>Reservar</Button>
        </div>
      </DialogContent>
    </Dialog>
  );
}
