-- Etapa 1 (inventario): el rol Abastecimiento y el retiro para OT externa.
--
-- Decisiones del dueño (Q&A 2026-12-04, plan.md fase A):
--   · Bodega y compras son un solo rol, «Abastecimiento». Ve la plata de lo que
--     se compra (costo de lote, OC, facturas de proveedor) y nunca la de lo que
--     se vende (cotizaciones, costo y margen de OT).
--   · En la etapa 1 las OT siguen en papel. La bodega anota cada retiro con su
--     lote, cantidad y el número de la OT de papel. Un `adjustment_out` lo
--     mezclaría con las pérdidas reales; por eso un tipo propio.
--
-- Solo agrega valores a dos enums. Postgres no deja usar un valor recién
-- agregado dentro de la misma transacción, así que la fila de
-- `movement_types` que usa el nuevo valor va en la migración siguiente.

ALTER TYPE public.app_role ADD VALUE IF NOT EXISTS 'abastecimiento';
ALTER TYPE public.inventory_tx_type ADD VALUE IF NOT EXISTS 'issue_external_ot';
