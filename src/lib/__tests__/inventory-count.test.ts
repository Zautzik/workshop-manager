import { describe, expect, it } from 'vitest';
import { summarizeCountsByItem, withinTolerance } from '../inventory-count';

describe('withinTolerance', () => {
  it('passes at exactly 2% and fails just over it', () => {
    expect(withinTolerance(1000, 980)).toBe(true);
    expect(withinTolerance(1000, 1020)).toBe(true);
    expect(withinTolerance(1000, 979)).toBe(false);
  });

  it('with app stock 0 only passes if nothing was found', () => {
    expect(withinTolerance(0, 0)).toBe(true);
    expect(withinTolerance(0, 5)).toBe(false);
  });
});

describe('summarizeCountsByItem', () => {
  it('measures per paper, so opposite errors in two papers do not cancel', () => {
    const s = summarizeCountsByItem([
      { item_id: 'A', lot_id: 'a1', system_quantity: 1000, counted_quantity: 500 },
      { item_id: 'B', lot_id: 'b1', system_quantity: 1000, counted_quantity: 1500 },
    ]);
    expect(s.find((x) => x.item_id === 'A')!.withinTolerance).toBe(false);
    expect(s.find((x) => x.item_id === 'B')!.withinTolerance).toBe(false);
  });

  it('adds the lots of one paper before judging it', () => {
    const [a] = summarizeCountsByItem([
      { item_id: 'A', lot_id: 'a1', system_quantity: 600, counted_quantity: 590 },
      { item_id: 'A', lot_id: 'a2', system_quantity: 400, counted_quantity: 400 },
    ]);
    expect(a).toMatchObject({ lots: 2, system: 1000, counted: 990, difference: -10, withinTolerance: true });
    expect(a.pct).toBeCloseTo(-0.01);
  });

  it('keeps only the last count of a lot', () => {
    const [a] = summarizeCountsByItem([
      { item_id: 'A', lot_id: 'a1', system_quantity: 100, counted_quantity: 50 },
      { item_id: 'A', lot_id: 'a1', system_quantity: 100, counted_quantity: 100 },
    ]);
    expect(a).toMatchObject({ lots: 1, counted: 100, withinTolerance: true });
  });
});
