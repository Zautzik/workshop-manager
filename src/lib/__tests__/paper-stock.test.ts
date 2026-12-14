import { describe, expect, it } from 'vitest';
import { paperKey, stockByPaper } from '../paper-stock';

const couche = (id: string, supplier: string, extra: Record<string, unknown> = {}) => ({
  id,
  name: `Couché 150 g 72×102 – ${supplier}`,
  unit: 'pliego',
  grammage_gsm: 150,
  sheet_width_cm: 72,
  sheet_height_cm: 102,
  min_stock: 1000,
  ...extra,
});

describe('paperKey', () => {
  it('joins the same paper from two suppliers, regardless of size orientation and the "Papel" prefix', () => {
    const a = paperKey(couche('a', 'Prov A'));
    const b = paperKey({ ...couche('b', 'Prov B'), name: 'Papel Couche 150g 102×72 Prov B', sheet_width_cm: 102, sheet_height_cm: 72 });
    expect(a.key).toBe(b.key);
    expect(a.label).toBe('Couché 150 g 72×102');
  });

  it('keeps different grammage, units or finishes apart', () => {
    const base = paperKey(couche('a', 'A')).key;
    expect(paperKey(couche('b', 'A', { grammage_gsm: 130 })).key).not.toBe(base);
    expect(paperKey(couche('c', 'A', { unit: 'kg' })).key).not.toBe(base);
    expect(paperKey({ ...couche('d', 'A'), name: 'Couché mate 150 g 72×102' }).key).not.toBe(base);
  });

  it('never merges an item without grammage', () => {
    expect(paperKey({ id: 'x', name: 'Tinta Black', unit: 'kg' }).key).toBe('item:x');
  });
});

describe('stockByPaper', () => {
  const items = [couche('a', 'Prov A'), couche('b', 'Prov B')];

  it('adds every supplier into one total and splits it back by supplier', () => {
    const [p] = stockByPaper(items, [
      { item_id: 'a', supplier_name: 'Prov A', quantity_available: 600, unit_cost: 80 },
      { item_id: 'a', supplier_name: 'Prov A', quantity_available: 400, unit_cost: 90 },
      { item_id: 'b', supplier_name: 'Prov B', quantity_available: 300, unit_cost: 70 },
      { item_id: 'b', supplier_name: 'Prov B', quantity_available: 0, unit_cost: 1 },
    ]);
    expect(p.total).toBe(1300);
    expect(p.itemIds).toEqual(['a', 'b']);
    expect(p.minStock).toBe(2000);
    expect(p.belowMin).toBe(true);
    expect(p.suppliers).toEqual([
      { supplier: 'Prov A', quantity: 1000, lots: 2, avgUnitCost: 84 },
      { supplier: 'Prov B', quantity: 300, lots: 1, avgUnitCost: 70 },
    ]);
  });

  it('leaves cost empty when the role cannot see it, and names lots without a supplier', () => {
    const [p] = stockByPaper([couche('a', 'A')], [{ item_id: 'a', supplier_name: null, quantity_available: 10 }]);
    expect(p.suppliers).toEqual([{ supplier: 'Sin proveedor', quantity: 10, lots: 1, avgUnitCost: null }]);
  });

  it('lists a paper with no stock at all, so a stock-out is visible', () => {
    const [p] = stockByPaper([couche('a', 'A')], []);
    expect(p).toMatchObject({ total: 0, suppliers: [], belowMin: true });
  });
});
