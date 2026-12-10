-- El tipo de movimiento «Retiro para OT externa» (ver 20261210120000).
--
-- Sale stock (direction 'out') y no exige una OT de la app: la OT es de papel
-- y su número va en `reference_code` (lo exige la API). El trigger
-- `sync_inventory_lot_quantities` lee la dirección de esta tabla, así que
-- descuenta el lote y respeta las reservas igual que cualquier salida; y
-- `cost_ot_material_movement` no genera línea de costo porque no hay
-- `work_order_id` — en la etapa 1 no hay OT en la app donde cargarlo.

INSERT INTO public.movement_types (code, label, direction, requires_ot, active, sort_order)
VALUES ('issue_external_ot', 'Retiro para OT externa', 'out', false, true,
        (SELECT COALESCE(MAX(sort_order), 0) + 10 FROM public.movement_types))
ON CONFLICT (code) DO NOTHING;
