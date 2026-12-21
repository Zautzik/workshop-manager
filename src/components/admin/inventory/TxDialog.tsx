'use client';

import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  Select, SelectContent, SelectItem, SelectTrigger, SelectValue,
} from '@/components/ui/select';

export interface TxFormState {
  item_id: string;
  lot_id: string;
  tx_type: string;
  quantity: number;
  unit_cost: number;
  work_order_id: string;
  reference_code: string;
  notes: string;
}

export function TxDialog({
  open,
  onOpenChange,
  items,
  ots,
  filteredLots,
  txOptions,
  txForm,
  setTxForm,
  onCancel,
  onCreate,
  t,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  items: any[];
  ots: any[];
  filteredLots: any[];
  txOptions: { value: string; label: string }[];
  txForm: TxFormState;
  setTxForm: (form: TxFormState) => void;
  onCancel: () => void;
  onCreate: () => void;
  t: (key: string) => string;
}) {
  // Etapa 1: la OT sigue en papel. El retiro no se liga a una OT de la app
  // sino al número de la OT de papel, que es obligatorio.
  const external = txForm.tx_type === 'issue_external_ot';
  const lot = filteredLots.find((l: any) => l.id === txForm.lot_id);
  const reserved = Number(lot?.reservado ?? 0);
  const out = external || txForm.tx_type === 'consumption' || txForm.tx_type === 'adjustment_out';
  const touchesReserved = out && reserved > 0 && txForm.quantity > Number(lot.quantity_available ?? 0) - reserved;
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Crear movimiento de stock</DialogTitle>
          <DialogDescription>
            Registra entradas y salidas de bodega. Cada salida indica de qué lote sale.
          </DialogDescription>
        </DialogHeader>

        <div className="space-y-3">
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label>Ítem</Label>
              <Select
                value={txForm.item_id}
                onValueChange={(value) => setTxForm({ ...txForm, item_id: value, lot_id: '' })}
              >
                <SelectTrigger><SelectValue placeholder="Seleccionar artículo" /></SelectTrigger>
                <SelectContent>
                  {items.map((item: any) => (
                    <SelectItem key={item.id} value={item.id}>{item.sku} - {item.name}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Tipo de movimiento</Label>
              <Select
                value={txForm.tx_type}
                // Al pasar a retiro externo se suelta la OT de la app: la API
                // rechaza un retiro externo que traiga una.
                onValueChange={(value) => setTxForm({ ...txForm, tx_type: value, work_order_id: value === 'issue_external_ot' ? '' : txForm.work_order_id })}
              >
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {txOptions.map((option) => (
                    <SelectItem key={option.value} value={option.value}>{option.label}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label>Lote</Label>
              <Select value={txForm.lot_id} onValueChange={(value) => setTxForm({ ...txForm, lot_id: value })}>
                <SelectTrigger><SelectValue placeholder="Seleccionar lote" /></SelectTrigger>
                <SelectContent>
                  {filteredLots.map((lot: any) => (
                    <SelectItem key={lot.id} value={lot.id}>
                      {lot.lot_number} (hay {Number(lot.quantity_available || 0).toLocaleString('es-CL')}{Number(lot.reservado) > 0 ? `, ${Number(lot.reservado).toLocaleString('es-CL')} reservados` : ''})
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Cantidad</Label>
              <Input type="number" step="0.001" value={txForm.quantity} onChange={(e) => setTxForm({ ...txForm, quantity: Number(e.target.value) })} />
            </div>
          </div>

          {touchesReserved && (
            <p className="rounded-md border border-amber-500/40 bg-amber-500/5 px-3 py-2 text-xs text-amber-800 dark:text-amber-300">
              Este lote tiene {reserved.toLocaleString('es-CL')} reservados. Si son de otra OT, quedará corta: puedes seguir, y se le avisa con tu nombre en el movimiento.
            </p>
          )}

          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label>Costo unitario (opcional)</Label>
              <Input type="number" step="0.0001" value={txForm.unit_cost} onChange={(e) => setTxForm({ ...txForm, unit_cost: Number(e.target.value) })} />
            </div>
            {external ? (
              <div className="space-y-2">
                <Label htmlFor="tx-paper-ot">N° de OT de papel (obligatorio)</Label>
                <Input
                  id="tx-paper-ot"
                  placeholder="Ej: 41230"
                  value={txForm.reference_code}
                  onChange={(e) => setTxForm({ ...txForm, reference_code: e.target.value })}
                />
              </div>
            ) : (
              <div className="space-y-2">
                <Label>Orden de trabajo (requerida para consumo)</Label>
                <Select value={txForm.work_order_id} onValueChange={(value) => setTxForm({ ...txForm, work_order_id: value })}>
                  <SelectTrigger><SelectValue placeholder="Seleccionar OT" /></SelectTrigger>
                  <SelectContent>
                    {ots.map((ot: any) => (
                      <SelectItem key={ot.id} value={ot.id}>{ot.ot_number} - {ot.client_name}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            )}
          </div>

          {!external && (
            <div className="space-y-2">
              <Label>Código de referencia</Label>
              <Input value={txForm.reference_code} onChange={(e) => setTxForm({ ...txForm, reference_code: e.target.value })} />
            </div>
          )}

          <div className="space-y-2">
            <Label>Notas</Label>
            <Textarea value={txForm.notes} onChange={(e) => setTxForm({ ...txForm, notes: e.target.value })} />
          </div>
        </div>

        <DialogFooter>
          <Button variant="outline" onClick={onCancel}>{t('cancel')}</Button>
          <Button onClick={onCreate}>Crear movimiento</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
