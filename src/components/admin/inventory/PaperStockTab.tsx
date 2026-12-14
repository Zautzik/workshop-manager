'use client';

/**
 * Stock por papel, todos los proveedores (etapa 1).
 *
 * Un renglón por papel (material + gramaje + tamaño); al abrirlo, cuánto hay
 * de cada proveedor y a qué costo medio. Rojo si el total está bajo el mínimo
 * sumado de sus ítems. La agrupación la hace el servidor (src/lib/paper-stock.ts).
 */
import { useMemo, useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { ChevronRight } from 'lucide-react';
import { Input } from '@/components/ui/input';
import { Switch } from '@/components/ui/switch';
import { Label } from '@/components/ui/label';
import { cn } from '@/lib/utils';
import { formatCLP } from '@/lib/format';
import type { PaperStock } from '@/lib/paper-stock';

const fmt = (n: number) => n.toLocaleString('es-CL', { maximumFractionDigits: 3 });

export function PaperStockTab() {
  const { data = [], isLoading, isError } = useQuery<PaperStock[]>({
    queryKey: ['inventory', 'by-paper'],
    queryFn: async () => {
      const res = await fetch('/api/inventory/by-paper', { credentials: 'include' });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error ?? 'No se pudo cargar el stock por papel');
      return body.data;
    },
  });

  const [search, setSearch] = useState('');
  const [onlyLow, setOnlyLow] = useState(false);
  const [open, setOpen] = useState<Set<string>>(new Set());

  const rows = useMemo(() => {
    const q = search.trim().toLowerCase();
    return data.filter(
      (p) =>
        (!onlyLow || p.belowMin) &&
        (!q || p.label.toLowerCase().includes(q) || p.suppliers.some((s) => s.supplier.toLowerCase().includes(q))),
    );
  }, [data, search, onlyLow]);

  const lowCount = data.filter((p) => p.belowMin).length;

  const toggle = (key: string) =>
    setOpen((s) => {
      const n = new Set(s);
      if (n.has(key)) n.delete(key);
      else n.add(key);
      return n;
    });

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <Input value={search} onChange={(e) => setSearch(e.target.value)} className="w-72" placeholder="Buscar papel o proveedor…" />
        <div className="flex items-center gap-2">
          <Switch id="only-low" checked={onlyLow} onCheckedChange={setOnlyLow} />
          <Label htmlFor="only-low" className="text-sm">
            Sólo bajo mínimo{lowCount ? ` (${lowCount})` : ''}
          </Label>
        </div>
      </div>

      {isLoading && <p className="text-sm text-muted-foreground">Cargando…</p>}
      {isError && <p className="text-sm text-red-600">No se pudo cargar el stock por papel.</p>}
      {!isLoading && !isError && rows.length === 0 && (
        <p className="text-sm text-muted-foreground">{onlyLow ? 'Ningún papel está bajo el mínimo.' : 'No hay papeles que mostrar.'}</p>
      )}

      {rows.length > 0 && (
        <div className="divide-y rounded-md border">
          {rows.map((p) => {
            const isOpen = open.has(p.key);
            return (
              <div key={p.key}>
                <button
                  type="button"
                  onClick={() => toggle(p.key)}
                  className="tap flex w-full items-center gap-3 px-3 py-2 text-left text-sm hover:bg-muted/40"
                >
                  <ChevronRight className={cn('h-4 w-4 shrink-0 text-muted-foreground transition-transform', isOpen && 'rotate-90')} />
                  <span className="min-w-0 flex-1 truncate font-medium">{p.label}</span>
                  <span className="hidden text-xs text-muted-foreground sm:inline">
                    {p.suppliers.length} {p.suppliers.length === 1 ? 'proveedor' : 'proveedores'}
                  </span>
                  {p.minStock > 0 && (
                    <span className="hidden w-28 text-right text-xs text-muted-foreground tabular-nums md:inline">mín. {fmt(p.minStock)}</span>
                  )}
                  <span className={cn('w-32 text-right font-semibold tabular-nums', p.belowMin ? 'text-red-600' : p.total === 0 ? 'text-muted-foreground' : '')}>
                    {fmt(p.total)} <span className="text-xs font-normal text-muted-foreground">{p.unit}</span>
                  </span>
                </button>
                {isOpen && (
                  <div className="bg-muted/20 px-3 pb-2 pl-10">
                    {p.suppliers.length === 0 ? (
                      <p className="py-1 text-xs text-muted-foreground">Sin saldo en ningún lote.</p>
                    ) : (
                      <table className="w-full text-xs">
                        <tbody>
                          {p.suppliers.map((s) => (
                            <tr key={s.supplier}>
                              <td className="py-1">{s.supplier}</td>
                              <td className="py-1 text-right text-muted-foreground">
                                {s.lots} {s.lots === 1 ? 'lote' : 'lotes'}
                              </td>
                              <td className="w-28 py-1 text-right text-muted-foreground tabular-nums">
                                {s.avgUnitCost !== null ? `${formatCLP(s.avgUnitCost)} c/u` : ''}
                              </td>
                              <td className="w-32 py-1 text-right tabular-nums">
                                {fmt(s.quantity)}
                                {p.total > 0 && (
                                  <span className="ml-1 text-muted-foreground">({Math.round((s.quantity / p.total) * 100)}%)</span>
                                )}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    )}
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
