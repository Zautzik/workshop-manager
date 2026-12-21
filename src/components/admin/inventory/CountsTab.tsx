'use client';

/**
 * Conteo físico (etapa 1 del go-live).
 *
 * Tres bloques, en el orden en que se usan:
 *   1. Hoja de conteo — un renglón por lote con saldo; se imprime en blanco para
 *      contar en bodega, o se llena acá. Guardar NO mueve el stock.
 *   2. Diferencias por aprobar — sólo un admin las aprueba (pasan a ajuste) o
 *      las rechaza con motivo.
 *   3. Prueba ±2% por papel — la prueba de salida de la etapa 1.
 */
import { useMemo, useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Check, Printer, X } from 'lucide-react';
import { toast } from 'sonner';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { cn } from '@/lib/utils';
import { COUNT_TOLERANCE } from '@/lib/inventory-count';

type J = Record<string, any>;

interface Props {
  loading?: boolean;
  failed?: boolean;
  lots: J[];
  role: string | null;
}

const fmt = (n: number) => n.toLocaleString('es-CL', { maximumFractionDigits: 3 });
const pct = (p: number | null) => (p === null ? '—' : `${p > 0 ? '+' : ''}${(p * 100).toFixed(1)}%`);

export function CountsTab({ lots, loading, failed, role }: Props) {
  const qc = useQueryClient();
  const isAdmin = role === 'admin';
  const canCount = role === 'admin' || role === 'supervisor' || role === 'abastecimiento';

  const { data, isLoading, isError } = useQuery<{ counts: J[]; summary: J[] }>({
    queryKey: ['inventory', 'counts'],
    queryFn: async () => {
      const res = await fetch('/api/inventory/counts', { credentials: 'include' });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se pudieron cargar los conteos');
      return body;
    },
  });

  const [search, setSearch] = useState('');
  const [entered, setEntered] = useState<Record<string, string>>({});
  const [saving, setSaving] = useState(false);
  const [rejecting, setRejecting] = useState<string | null>(null);
  const [rejectNote, setRejectNote] = useState('');
  const [busy, setBusy] = useState<string | null>(null);

  // La hoja: lotes con saldo, agrupados por papel.
  const sheet = useMemo(() => {
    const q = search.trim().toLowerCase();
    return lots
      .filter((l) => Number(l.quantity_available) > 0 || entered[l.id] !== undefined)
      .filter((l) => {
        if (!q) return true;
        return [l.lot_number, l.inventory_items?.name, l.supplier_name]
          .some((v) => String(v ?? '').toLowerCase().includes(q));
      })
      .sort((a, b) =>
        String(a.inventory_items?.name ?? '').localeCompare(String(b.inventory_items?.name ?? ''), 'es') ||
        String(a.lot_number ?? '').localeCompare(String(b.lot_number ?? ''), 'es'),
      );
  }, [lots, search, entered]);

  const filled = Object.entries(entered).filter(([, v]) => v.trim() !== '');
  const invalid = filled.some(([, v]) => !(Number(v.replace(',', '.')) >= 0));

  const refresh = () => qc.invalidateQueries({ queryKey: ['inventory'] });

  async function saveSheet() {
    setSaving(true);
    try {
      const res = await fetch('/api/inventory/counts', {
        method: 'POST',
        credentials: 'include',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({
          counts: filled.map(([lot_id, v]) => ({ lot_id, counted_quantity: Number(v.replace(',', '.')) })),
        }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se guardó el conteo');
      const failed = (body?.failed ?? []) as J[];
      toast.success(`Conteo guardado: ${body.saved.length} ${body.saved.length === 1 ? 'lote' : 'lotes'}. Falta la aprobación de un admin.`);
      if (failed.length) toast.error(`${failed.length} no se guardaron: ${failed[0].error}`);
      setEntered(Object.fromEntries(failed.map((f) => [f.lot_id, entered[f.lot_id] ?? ''])));
      refresh();
    } catch (e) {
      toast.error(e instanceof Error ? e.message : 'No se guardó el conteo');
    } finally {
      setSaving(false);
    }
  }

  async function resolveCount(id: string, action: 'approve' | 'reject', note?: string) {
    setBusy(id);
    try {
      const res = await fetch(`/api/inventory/counts/${id}`, {
        method: 'PATCH',
        credentials: 'include',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ action, note }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se pudo resolver el conteo');
      toast.success(action === 'approve' ? 'Diferencia aprobada: el stock quedó en lo contado.' : 'Conteo rechazado.');
      setRejecting(null);
      setRejectNote('');
      refresh();
    } catch (e) {
      toast.error(e instanceof Error ? e.message : 'No se pudo resolver el conteo');
    } finally {
      setBusy(null);
    }
  }

  const pending = (data?.counts ?? []).filter((c) => c.status === 'pending');
  const summary = [...(data?.summary ?? [])].sort(
    (a, b) => Number(a.withinTolerance) - Number(b.withinTolerance) || String(a.item_name).localeCompare(String(b.item_name), 'es'),
  );
  const failing = summary.filter((s) => !s.withinTolerance).length;

  return (
    <div className="space-y-6">
      {/* ── 1. Hoja de conteo ─────────────────────────────────────────── */}
      <section className="space-y-2">
        <div className="flex flex-wrap items-center justify-between gap-2 print:hidden">
          <h3 className="text-sm font-semibold">Hoja de conteo</h3>
          <div className="flex flex-wrap gap-2">
            <Input value={search} onChange={(e) => setSearch(e.target.value)} className="w-64" placeholder="Buscar papel, lote o proveedor…" />
            <Button variant="outline" onClick={() => window.print()}>
              <Printer className="mr-2 h-4 w-4" />
              Imprimir hoja
            </Button>
            {canCount && (
              <Button onClick={saveSheet} disabled={saving || filled.length === 0 || invalid}>
                Guardar conteo{filled.length ? ` (${filled.length})` : ''}
              </Button>
            )}
          </div>
        </div>
        <h2 className="hidden text-lg font-semibold print:block">Hoja de conteo — {new Date().toLocaleDateString('es-CL')}</h2>
        <div className="overflow-x-auto rounded-md border">
          <table className="w-full text-sm">
            <thead className="bg-muted/50 text-left text-xs uppercase text-muted-foreground">
              <tr>
                <th className="px-3 py-2">Papel</th>
                <th className="px-3 py-2">Lote</th>
                <th className="px-3 py-2">Proveedor</th>
                <th className="px-3 py-2">Unidad</th>
                <th className="px-3 py-2 text-right print:hidden">Saldo app</th>
                <th className="px-3 py-2 text-right">Contado</th>
              </tr>
            </thead>
            <tbody>
              {sheet.map((l) => {
                const v = entered[l.id] ?? '';
                const n = Number(v.replace(',', '.'));
                const diff = v.trim() !== '' && n >= 0 ? n - Number(l.quantity_available) : null;
                return (
                  <tr key={l.id} className="border-t">
                    <td className="px-3 py-1.5">{l.inventory_items?.name ?? '—'}</td>
                    <td className="px-3 py-1.5 font-mono text-xs">{l.lot_number}</td>
                    <td className="px-3 py-1.5 text-muted-foreground">{l.supplier_name ?? '—'}</td>
                    <td className="px-3 py-1.5">{l.inventory_items?.unit ?? '—'}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums print:hidden">{fmt(Number(l.quantity_available))}</td>
                    <td className="px-3 py-1.5 text-right">
                      <div className="flex items-center justify-end gap-2 print:hidden">
                        {diff !== null && diff !== 0 && (
                          <span className={cn('text-xs tabular-nums', diff < 0 ? 'text-red-600' : 'text-amber-600')}>
                            {diff > 0 ? '+' : ''}{fmt(diff)}
                          </span>
                        )}
                        <Input
                          inputMode="decimal"
                          disabled={!canCount}
                          value={v}
                          onChange={(e) => setEntered((s) => ({ ...s, [l.id]: e.target.value }))}
                          className={cn('h-8 w-28 text-right', v.trim() !== '' && !(n >= 0) && 'border-red-500')}
                        />
                      </div>
                      <span className="hidden print:inline-block print:h-6 print:w-28 print:border-b print:border-black" />
                    </td>
                  </tr>
                );
              })}
              {sheet.length === 0 && (
                <tr>
                  <td colSpan={6} className="px-3 py-6 text-center text-muted-foreground">{loading ? 'Cargando lotes…' : failed ? 'No se pudieron cargar los lotes. Recarga la página antes de contar.' : 'No hay lotes con saldo.'}</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
        <p className="text-xs text-muted-foreground print:hidden">
          Guardar no cambia el stock: cada diferencia espera la aprobación de un admin.
        </p>
      </section>

      {/* ── 2. Diferencias por aprobar ────────────────────────────────── */}
      <section className="space-y-2 print:hidden">
        <h3 className="text-sm font-semibold">
          Diferencias por aprobar {pending.length > 0 && <Badge variant="secondary">{pending.length}</Badge>}
        </h3>
        {isLoading && <p className="text-sm text-muted-foreground">Cargando…</p>}
        {isError && <p className="text-sm text-red-600">No se pudieron cargar los conteos.</p>}
        {!isLoading && pending.length === 0 && <p className="text-sm text-muted-foreground">No hay conteos pendientes.</p>}
        {pending.length > 0 && (
          <div className="divide-y rounded-md border">
            {pending.map((c) => (
              <div key={c.id} className="flex flex-wrap items-center gap-x-4 gap-y-2 px-3 py-2 text-sm">
                <div className="min-w-48 flex-1">
                  <div className="font-medium">{c.item_name}</div>
                  <div className="text-xs text-muted-foreground">
                    Lote {c.lot_number} · {new Date(c.counted_at).toLocaleString('es-CL', { dateStyle: 'short', timeStyle: 'short' })}
                    {c.notes ? ` · ${c.notes}` : ''}
                  </div>
                </div>
                <div className="tabular-nums text-muted-foreground">
                  app {fmt(c.system_quantity)} → contado {fmt(c.counted_quantity)}
                </div>
                <div
                  className={cn(
                    'w-20 text-right font-semibold tabular-nums',
                    c.difference < 0 ? 'text-red-600' : c.difference > 0 ? 'text-amber-600' : 'text-emerald-600',
                  )}
                >
                  {c.difference > 0 ? '+' : ''}{fmt(c.difference)}
                </div>
                {isAdmin && rejecting !== c.id && (
                  <div className="flex gap-2">
                    <Button size="sm" disabled={busy === c.id} onClick={() => resolveCount(c.id, 'approve')}>
                      <Check className="mr-1 h-4 w-4" />
                      Aprobar
                    </Button>
                    <Button size="sm" variant="outline" disabled={busy === c.id} onClick={() => setRejecting(c.id)}>
                      <X className="mr-1 h-4 w-4" />
                      Rechazar
                    </Button>
                  </div>
                )}
                {isAdmin && rejecting === c.id && (
                  <div className="flex w-full gap-2 sm:w-auto">
                    <Input
                      autoFocus
                      value={rejectNote}
                      onChange={(e) => setRejectNote(e.target.value)}
                      placeholder="Motivo (ej. contaron otro lote)"
                      className="h-8 w-64"
                    />
                    <Button size="sm" variant="destructive" disabled={!rejectNote.trim() || busy === c.id} onClick={() => resolveCount(c.id, 'reject', rejectNote)}>
                      Rechazar
                    </Button>
                    <Button size="sm" variant="ghost" onClick={() => { setRejecting(null); setRejectNote(''); }}>
                      Cancelar
                    </Button>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </section>

      {/* ── 3. Prueba ±2% por papel ───────────────────────────────────── */}
      <section className="space-y-2 print:hidden">
        <h3 className="text-sm font-semibold">
          Prueba ±{COUNT_TOLERANCE * 100}% por papel · últimos 30 días
          {summary.length > 0 && (
            <span className={cn('ml-2 text-xs font-normal', failing ? 'text-red-600' : 'text-emerald-600')}>
              {failing ? `${failing} de ${summary.length} fuera de rango` : `los ${summary.length} dentro de rango`}
            </span>
          )}
        </h3>
        {summary.length === 0 ? (
          <p className="text-sm text-muted-foreground">Todavía no hay conteos.</p>
        ) : (
          <div className="overflow-x-auto rounded-md border">
            <table className="w-full text-sm">
              <thead className="bg-muted/50 text-left text-xs uppercase text-muted-foreground">
                <tr>
                  <th className="px-3 py-2">Papel</th>
                  <th className="px-3 py-2 text-right">Lotes</th>
                  <th className="px-3 py-2 text-right">App</th>
                  <th className="px-3 py-2 text-right">Contado</th>
                  <th className="px-3 py-2 text-right">Diferencia</th>
                  <th className="px-3 py-2 text-right">Resultado</th>
                </tr>
              </thead>
              <tbody>
                {summary.map((s) => (
                  <tr key={s.item_id} className="border-t">
                    <td className="px-3 py-1.5">{s.item_name}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{s.lots}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{fmt(s.system)}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{fmt(s.counted)}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{fmt(s.difference)} ({pct(s.pct)})</td>
                    <td className="px-3 py-1.5 text-right">
                      <span className={cn('font-semibold', s.withinTolerance ? 'text-emerald-600' : 'text-red-600')}>
                        {s.withinTolerance ? 'Cuadra' : 'Fuera de rango'}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        <p className="text-xs text-muted-foreground">
          La etapa 1 se da por aprobada con tres semanas seguidas en que todos los papeles cuadran.
        </p>
      </section>
    </div>
  );
}
