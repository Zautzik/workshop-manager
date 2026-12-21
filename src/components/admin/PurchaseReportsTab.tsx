'use client';

/**
 * Compras → Reportes (etapa 1).
 *
 * Comprado vs usado en el período, stock de hoy, uso promedio por semana,
 * semanas de cobertura y cuánto pedir. Rojo cuando el stock no alcanza para
 * esperar la entrega. Todo el cálculo vive en src/lib/purchase-reports.ts; la
 * planilla Excel lleva las mismas filas y la base del cálculo.
 */
import { Fragment, useMemo, useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { ChevronRight, Download } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { cn } from '@/lib/utils';
import { formatCLP } from '@/lib/format';
import { MIN_HISTORY_WEEKS, reportSheetRows, supplierSheetRows, type GroupBy, type PurchaseReport } from '@/lib/purchase-reports';

const fmt = (n: number, d = 0) => n.toLocaleString('es-CL', { maximumFractionDigits: d });

function isoDaysAgo(days: number): string {
  return new Date(Date.now() - days * 86_400_000).toISOString().slice(0, 10);
}

export function PurchaseReportsTab() {
  const [from, setFrom] = useState(isoDaysAgo(26 * 7));
  const [to, setTo] = useState(isoDaysAgo(0));
  const [groupBy, setGroupBy] = useState<GroupBy>('paper');
  const [lead, setLead] = useState(2);
  const [search, setSearch] = useState('');
  const [onlyOrder, setOnlyOrder] = useState(false);
  const [open, setOpen] = useState<Set<string>>(new Set());

  const toggle = (key: string) =>
    setOpen((s) => {
      const n = new Set(s);
      if (n.has(key)) n.delete(key);
      else n.add(key);
      return n;
    });

  const { data, isLoading, isError, error } = useQuery<{ data: PurchaseReport; warning: string | null }>({
    queryKey: ['purchases', 'reports', from, to, groupBy, lead],
    queryFn: async () => {
      const qs = new URLSearchParams({ from, to, groupBy, leadTimeWeeks: String(lead) });
      const res = await fetch(`/api/purchases/reports?${qs}`, { credentials: 'include' });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se pudo cargar el reporte');
      return body;
    },
    enabled: Boolean(from && to && from <= to),
  });

  const report = data?.data;
  const rows = useMemo(() => {
    const q = search.trim().toLowerCase();
    return (report?.rows ?? []).filter(
      (r) => (!onlyOrder || r.reorder.suggestedOrder > 0) && (!q || r.label.toLowerCase().includes(q)),
    );
  }, [report, search, onlyOrder]);

  const toOrder = (report?.rows ?? []).filter((r) => r.reorder.suggestedOrder > 0).length;
  const totals = useMemo(
    () => (report?.rows ?? []).reduce((s, r) => ({ cost: s.cost + r.boughtCost, noCost: s.noCost + (r.boughtWithoutCost > 0 ? 1 : 0) }), { cost: 0, noCost: 0 }),
    [report],
  );

  const download = async () => {
    if (!report) return;
    const XLSX = await import('xlsx');
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(reportSheetRows(report)), 'Compras');
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(supplierSheetRows(report)), 'Por proveedor');
    XLSX.writeFile(wb, `compras_${report.from}_${report.to}.xlsx`);
  };

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-end gap-3">
        <div className="space-y-1">
          <Label htmlFor="rep-from" className="text-xs">Desde</Label>
          <Input id="rep-from" type="date" value={from} max={to} onChange={(e) => setFrom(e.target.value)} className="w-40" />
        </div>
        <div className="space-y-1">
          <Label htmlFor="rep-to" className="text-xs">Hasta</Label>
          <Input id="rep-to" type="date" value={to} min={from} onChange={(e) => setTo(e.target.value)} className="w-40" />
        </div>
        <div className="space-y-1">
          <Label htmlFor="rep-lead" className="text-xs">Entrega (semanas)</Label>
          <Input id="rep-lead" type="number" min={0} max={26} value={lead} onChange={(e) => setLead(Math.max(0, Math.min(26, Number(e.target.value) || 0)))} className="w-24" />
        </div>
        <div className="flex rounded-md border p-0.5 text-sm">
          {(['paper', 'item'] as const).map((g) => (
            <button
              key={g}
              type="button"
              onClick={() => setGroupBy(g)}
              className={cn('tap rounded px-3 py-1', groupBy === g ? 'bg-primary text-primary-foreground' : 'text-muted-foreground')}
            >
              {g === 'paper' ? 'Por papel' : 'Por ítem'}
            </button>
          ))}
        </div>
        <Button variant="outline" size="sm" onClick={download} disabled={!report} className="ml-auto gap-2">
          <Download className="h-4 w-4" /> Excel
        </Button>
      </div>

      <div className="flex flex-wrap items-center gap-3">
        <Input value={search} onChange={(e) => setSearch(e.target.value)} className="w-72" placeholder="Buscar papel…" />
        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={onlyOrder} onChange={(e) => setOnlyOrder(e.target.checked)} />
          Sólo lo que hay que pedir{toOrder ? ` (${toOrder})` : ''}
        </label>
      </div>

      {report && (
        <p className="text-xs text-muted-foreground">
          {report.weeks.length} semanas completas · entrega {report.leadTimeWeeks} + revisión {report.reviewWeeks} semanas · comprado en el período {formatCLP(totals.cost)}
          {totals.noCost > 0 && ` (${totals.noCost} sin costo registrado)`}. Sin sugerencia con menos de {MIN_HISTORY_WEEKS} semanas de historia.
        </p>
      )}
      {data?.warning && <p className="text-sm text-amber-700">{data.warning}</p>}
      {from > to && <p className="text-sm text-red-600">«Desde» es posterior a «Hasta».</p>}
      {isLoading && <p className="text-sm text-muted-foreground">Cargando…</p>}
      {isError && <p className="text-sm text-red-600">{(error as Error).message}</p>}
      {report && rows.length === 0 && <p className="text-sm text-muted-foreground">No hay papeles que mostrar.</p>}

      {rows.length > 0 && (
        <div className="overflow-x-auto rounded-md border">
          <table className="w-full text-sm">
            <thead className="bg-muted/40 text-xs text-muted-foreground">
              <tr>
                <th className="px-3 py-2 text-left font-medium">Papel</th>
                <th className="px-3 py-2 text-right font-medium">Comprado</th>
                <th className="px-3 py-2 text-right font-medium">Usado</th>
                <th className="px-3 py-2 text-right font-medium">Stock hoy</th>
                <th className="px-3 py-2 text-right font-medium">Uso / semana</th>
                <th className="px-3 py-2 text-right font-medium">Cobertura</th>
                <th className="px-3 py-2 text-right font-medium">Pedir</th>
              </tr>
            </thead>
            <tbody className="divide-y">
              {rows.map((r) => {
                const short = r.reorder.coverageWeeks !== null && r.reorder.coverageWeeks < report!.leadTimeWeeks;
                const isOpen = open.has(r.key);
                return (
                  <Fragment key={r.key}>
                  <tr className="hover:bg-muted/30">
                    <td className="max-w-xs truncate px-3 py-1.5 font-medium" title={r.label}>
                      <button type="button" onClick={() => toggle(r.key)} aria-expanded={isOpen} className="tap inline-flex items-center gap-1 text-left">
                        <ChevronRight className={cn('h-4 w-4 shrink-0 text-muted-foreground transition-transform', isOpen && 'rotate-90')} />
                        <span>{r.label} <span className="text-xs font-normal text-muted-foreground">{r.unit}</span></span>
                      </button>
                    </td>
                    <td className="px-3 py-1.5 text-right tabular-nums">
                      {fmt(r.bought)}
                      {r.boughtCost > 0 && <div className="text-xs text-muted-foreground">{formatCLP(r.boughtCost)}</div>}
                      {r.opening > 0 && <div className="text-xs text-muted-foreground">+ {fmt(r.opening)} saldo inicial</div>}
                    </td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{fmt(r.used)}</td>
                    <td className={cn('px-3 py-1.5 text-right tabular-nums', r.minStock > 0 && r.stock < r.minStock && 'text-red-600')}>{fmt(r.stock)}</td>
                    <td className="px-3 py-1.5 text-right tabular-nums">{fmt(r.reorder.avgWeekly, 1)}</td>
                    <td className={cn('px-3 py-1.5 text-right tabular-nums', short && 'font-semibold text-red-600')}>
                      {r.reorder.coverageWeeks === null ? '—' : `${fmt(r.reorder.coverageWeeks, 1)} sem`}
                    </td>
                    <td className="px-3 py-1.5 text-right tabular-nums">
                      {r.reorder.insufficientHistory ? (
                        <span className="text-xs text-muted-foreground">poca historia</span>
                      ) : r.reorder.suggestedOrder > 0 ? (
                        <span className="font-semibold">{fmt(r.reorder.suggestedOrder)}</span>
                      ) : (
                        <span className="text-muted-foreground">—</span>
                      )}
                    </td>
                  </tr>
                  {isOpen &&
                    r.suppliers.map((s) => (
                      <tr key={s.supplier} className="bg-muted/20 text-xs">
                        <td className="px-3 py-1 pl-10">{s.supplier}</td>
                        <td className="px-3 py-1 text-right tabular-nums">
                          {fmt(s.bought)}
                          {s.boughtCost > 0 && <span className="ml-1 text-muted-foreground">({formatCLP(s.boughtCost)})</span>}
                          {s.opening > 0 && <span className="ml-1 text-muted-foreground">+ {fmt(s.opening)} saldo inicial</span>}
                        </td>
                        <td className="px-3 py-1 text-right tabular-nums">{fmt(s.used)}</td>
                        <td className="px-3 py-1 text-right tabular-nums">{fmt(s.stock)}</td>
                        <td colSpan={3} />
                      </tr>
                    ))}
                  </Fragment>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
