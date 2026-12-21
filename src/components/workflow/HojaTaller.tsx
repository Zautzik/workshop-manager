'use client';

/**
 * Hoja del taller manual: por estación y por día de entrega, para imprimir.
 * Mismo programa que la hoja por máquina; el orden vive en
 * src/lib/workshop-sheet.ts.
 */
import { useMemo, useState } from 'react';
import { Printer, RefreshCw } from 'lucide-react';
import { useProductionSchedule } from '@/hooks/use-production-schedule';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { cn } from '@/lib/utils';
import { plantDate } from '@/lib/ajuste';
import { OT_STATUS_LABELS } from '@/lib/status-labels';
import { buildWorkshopSheet } from '@/lib/workshop-sheet';

const RANGES = [
  { days: 0, label: 'Hoy' },
  { days: 7, label: '7 días' },
  { days: 14, label: '14 días' },
] as const;

function addDays(day: string, n: number): string {
  const d = new Date(`${day}T12:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}

function dayLabel(day: string | null): string {
  if (!day) return 'Sin fecha de entrega';
  return new Date(`${day}T12:00:00Z`).toLocaleDateString('es-CL', { weekday: 'long', day: '2-digit', month: '2-digit', timeZone: 'UTC' });
}

export function HojaTaller() {
  const { schedule, plan, planNow, data, isLoading, isError, error, refetch, isFetching } = useProductionSchedule();
  const [range, setRange] = useState(7);
  const [onlyHere, setOnlyHere] = useState(false);
  const today = plantDate(new Date(planNow).toISOString());

  const stations = useMemo(() => {
    if (!schedule || !plan) return [];
    const all = buildWorkshopSheet(schedule.blocks, plan.ots, { today, until: addDays(today, range) });
    if (!onlyHere) return all;
    return all
      .map((s) => {
        const days = s.days.map((d) => ({ ...d, tasks: d.tasks.filter((t) => t.here) })).filter((d) => d.tasks.length > 0);
        return { ...s, days, total: days.reduce((n, d) => n + d.tasks.length, 0) };
      })
      .filter((s) => s.total > 0);
  }, [schedule, plan, today, range, onlyHere]);

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-3 print:hidden">
        <span className="text-sm text-muted-foreground">Entregas hasta</span>
        <div className="flex rounded-md border p-0.5 text-sm">
          {RANGES.map((r) => (
            <button
              key={r.days}
              type="button"
              aria-pressed={range === r.days}
              onClick={() => setRange(r.days)}
              className={cn('tap rounded px-3 py-1', range === r.days ? 'bg-primary text-primary-foreground' : 'text-muted-foreground')}
            >
              {r.label}
            </button>
          ))}
        </div>
        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={onlyHere} onChange={(e) => setOnlyHere(e.target.checked)} />
          Sólo lo que ya está en el taller
        </label>
        <div className="ml-auto flex gap-2">
          <Button variant="outline" size="sm" onClick={() => refetch()} disabled={isFetching} className="gap-1.5">
            <RefreshCw className={cn('h-4 w-4', isFetching && 'animate-spin')} /> Actualizar
          </Button>
          <Button variant="outline" size="sm" onClick={() => window.print()} disabled={stations.length === 0} className="gap-1.5">
            <Printer className="h-4 w-4" /> Imprimir
          </Button>
        </div>
      </div>

      <div className="hidden text-center print:block">
        <h1 className="text-xl font-bold uppercase tracking-wide">Hoja del Taller</h1>
        <p className="text-sm capitalize">{dayLabel(today)}</p>
      </div>

      {data?.truncated && (
        <p className="text-sm text-amber-700">El programa llegó a su tope de datos: puede faltar trabajo en esta hoja.</p>
      )}

      {isLoading ? (
        <p className="py-12 text-center text-sm text-muted-foreground">Cargando el programa…</p>
      ) : isError ? (
        <p className="py-12 text-center text-sm text-destructive">{(error as Error)?.message ?? 'No se pudo cargar el programa.'}</p>
      ) : stations.length === 0 ? (
        <p className="py-12 text-center text-sm text-muted-foreground">No hay trabajo de taller para este rango.</p>
      ) : (
        stations.map((s) => (
          <Card key={s.key} className="overflow-hidden">
            <h2 className="border-b bg-muted/30 px-3 py-2 text-sm font-bold uppercase tracking-wide">
              {s.label} <span className="font-normal text-muted-foreground">({s.total})</span>
            </h2>
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="text-xs text-muted-foreground">
                  <tr className="border-b">
                    <th className="w-16 px-3 py-1.5 text-left font-medium">OT</th>
                    <th className="px-3 py-1.5 text-left font-medium">Cliente</th>
                    <th className="px-3 py-1.5 text-left font-medium">Trabajo</th>
                    <th className="px-3 py-1.5 text-left font-medium">Tarea</th>
                    <th className="w-24 px-3 py-1.5 text-right font-medium">Cantidad</th>
                    <th className="w-36 px-3 py-1.5 text-left font-medium">Está en</th>
                    <th className="w-14 px-3 py-1.5 text-center font-medium">Listo</th>
                  </tr>
                </thead>
                {s.days.map((d) => (
                  <tbody key={d.delivery ?? 'sin-fecha'} className="break-inside-avoid divide-y">
                    <tr className="bg-muted/20">
                      <th
                        colSpan={7}
                        scope="colgroup"
                        className={cn('px-3 py-1 text-left text-xs font-semibold first-letter:uppercase', d.tasks[0].overdue && 'text-red-600')}
                      >
                        {d.delivery ? `Entrega ${dayLabel(d.delivery)}` : dayLabel(null)}
                        {d.tasks[0].overdue && ' · atrasada'}
                      </th>
                    </tr>
                    {d.tasks.map((t) => (
                      <tr key={t.id}>
                        <td className="px-3 py-1.5 font-mono font-semibold">{t.otNumber}</td>
                        <td className="px-3 py-1.5">{t.client ?? '—'}</td>
                        <td className="px-3 py-1.5">{t.product ?? '—'}</td>
                        <td className="px-3 py-1.5">{t.task}</td>
                        <td className="px-3 py-1.5 text-right tabular-nums">{t.quantity?.toLocaleString('es-CL') ?? '—'}</td>
                        <td className={cn('px-3 py-1.5', t.here ? 'font-medium text-emerald-700' : 'text-muted-foreground')}>
                          {OT_STATUS_LABELS[t.status] ?? t.status}
                        </td>
                        <td className="px-3 py-1.5 text-center">
                          <span className="inline-block h-4 w-4 border border-foreground/60" aria-label="Casilla para marcar a mano" />
                        </td>
                      </tr>
                    ))}
                  </tbody>
                ))}
              </table>
            </div>
          </Card>
        ))
      )}

      <p className="text-xs text-muted-foreground print:hidden">
        Lo atrasado y lo que no tiene fecha aparece siempre. El UV no se lista porque se hace afuera.
      </p>

      <style>{`
        @media print {
          nav, header, aside { display: none !important; }
          table { font-size: 11px !important; }
          th, td { padding: 3px 5px !important; }
        }
      `}</style>
    </div>
  );
}
