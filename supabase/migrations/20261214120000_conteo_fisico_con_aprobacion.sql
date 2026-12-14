-- Conteo físico con aprobación (etapa 1 del go-live)
--
-- ── Por qué ─────────────────────────────────────────────────────────────────
--
-- La etapa 1 se aprueba cuando el stock de la app coincide con el estante
-- (±2% por papel, tres semanas seguidas). Para medir eso hace falta guardar el
-- conteo, no sólo el ajuste que resulta de él. Y el dueño decidió (Q&A
-- 2026-12-04) que quien compra y guarda el papel (Abastecimiento) no corrija
-- el stock solo: registra el conteo, y la diferencia pasa a ajuste cuando un
-- admin la aprueba.
--
-- ── Cómo ────────────────────────────────────────────────────────────────────
--
-- Un conteo es por LOTE (el ajuste tiene que salir de un lote: el trigger de
-- stock lo exige). Guarda el saldo que la app tenía en el momento del conteo
-- (`system_quantity`); la diferencia es contra ESE saldo, no contra el de la
-- aprobación. Así un retiro registrado entre el conteo y la aprobación no se
-- cuenta dos veces: ya está en el ledger y ya estaba fuera del estante.
--
-- Dos funciones, las dos con el lote bloqueado (FOR UPDATE) para que dos
-- personas no pisen el mismo conteo:
--   registrar_conteo_inventario  — guarda el conteo; uno pendiente anterior del
--                                  mismo lote queda 'superseded' (el último
--                                  conteo es el que vale).
--   resolver_conteo_inventario   — aprueba (crea el ajuste por el único camino
--                                  de stock, inventory_stock_transactions) o
--                                  rechaza. Sólo una vez: un conteo ya resuelto
--                                  no se vuelve a resolver.
--
-- Sólo service_role escribe y ejecuta (las rutas /api/inventory/counts); el
-- navegador no ve la tabla.

BEGIN;

CREATE TABLE IF NOT EXISTS public.inventory_counts (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lot_id           UUID NOT NULL REFERENCES public.inventory_lots(id) ON DELETE RESTRICT,
  item_id          UUID NOT NULL REFERENCES public.inventory_items(id) ON DELETE RESTRICT,
  counted_quantity NUMERIC(12,3) NOT NULL CHECK (counted_quantity >= 0),
  system_quantity  NUMERIC(12,3) NOT NULL,
  difference       NUMERIC(12,3) GENERATED ALWAYS AS (counted_quantity - system_quantity) STORED,
  notes            TEXT,
  counted_by       UUID,
  counted_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  status           TEXT NOT NULL DEFAULT 'pending'
                   CHECK (status IN ('pending', 'approved', 'rejected', 'superseded')),
  reviewed_by      UUID,
  reviewed_at      TIMESTAMPTZ,
  review_note      TEXT,
  adjustment_tx_id UUID REFERENCES public.inventory_stock_transactions(id) ON DELETE RESTRICT,
  CHECK ((status IN ('approved', 'rejected')) = (reviewed_at IS NOT NULL))
);

COMMENT ON TABLE public.inventory_counts IS
  'Conteo físico por lote. La diferencia (contado - saldo de la app al contar) pasa a ajuste sólo cuando un admin la aprueba (resolver_conteo_inventario). Mide la prueba de salida de la etapa 1: ±2% por papel.';

-- Un solo conteo pendiente por lote: el nuevo reemplaza al anterior.
CREATE UNIQUE INDEX IF NOT EXISTS inventory_counts_one_pending_per_lot
  ON public.inventory_counts (lot_id) WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS inventory_counts_item_counted_at
  ON public.inventory_counts (item_id, counted_at DESC);
CREATE INDEX IF NOT EXISTS inventory_counts_status
  ON public.inventory_counts (status, counted_at DESC);

ALTER TABLE public.inventory_counts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.inventory_counts FROM anon, authenticated;

-- ── Registrar ───────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.registrar_conteo_inventario(
  p_lot_id  uuid,
  p_counted numeric,
  p_by      uuid,
  p_notes   text DEFAULT NULL
) RETURNS public.inventory_counts
  LANGUAGE plpgsql
  SECURITY INVOKER
  SET search_path TO 'public', 'pg_temp'
AS $$
DECLARE
  v_lot   public.inventory_lots%ROWTYPE;
  v_count public.inventory_counts%ROWTYPE;
BEGIN
  IF p_counted IS NULL OR p_counted < 0 THEN
    RAISE EXCEPTION 'La cantidad contada no puede ser negativa.' USING ERRCODE = '22023';
  END IF;

  SELECT * INTO v_lot FROM public.inventory_lots WHERE id = p_lot_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'El lote % no existe.', p_lot_id USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.inventory_counts
     SET status = 'superseded'
   WHERE lot_id = p_lot_id AND status = 'pending';

  INSERT INTO public.inventory_counts (lot_id, item_id, counted_quantity, system_quantity, notes, counted_by)
  VALUES (p_lot_id, v_lot.item_id, p_counted, v_lot.quantity_available, NULLIF(btrim(p_notes), ''), p_by)
  RETURNING * INTO v_count;

  RETURN v_count;
END;
$$;

-- ── Aprobar o rechazar ──────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.resolver_conteo_inventario(
  p_count_id uuid,
  p_approve  boolean,
  p_by       uuid,
  p_note     text DEFAULT NULL
) RETURNS public.inventory_counts
  LANGUAGE plpgsql
  SECURITY INVOKER
  SET search_path TO 'public', 'pg_temp'
AS $$
DECLARE
  v_count public.inventory_counts%ROWTYPE;
  v_cost  numeric;
  v_tx_id uuid;
BEGIN
  SELECT * INTO v_count FROM public.inventory_counts WHERE id = p_count_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'El conteo % no existe.', p_count_id USING ERRCODE = 'P0002';
  END IF;

  -- Mismo orden de bloqueo que el trigger de stock: primero el lote.
  PERFORM 1 FROM public.inventory_lots WHERE id = v_count.lot_id FOR UPDATE;
  SELECT * INTO v_count FROM public.inventory_counts WHERE id = p_count_id FOR UPDATE;

  IF v_count.status <> 'pending' THEN
    RAISE EXCEPTION 'Este conteo ya no está pendiente (%).', v_count.status USING ERRCODE = '55000';
  END IF;

  IF p_approve AND v_count.difference <> 0 THEN
    SELECT unit_cost INTO v_cost FROM public.inventory_lots WHERE id = v_count.lot_id;

    INSERT INTO public.inventory_stock_transactions
      (item_id, lot_id, tx_type, quantity, unit_cost, reference_code, notes, created_by)
    VALUES (
      v_count.item_id,
      v_count.lot_id,
      CASE WHEN v_count.difference > 0 THEN 'adjustment_in' ELSE 'adjustment_out' END::public.inventory_tx_type,
      abs(v_count.difference),
      v_cost,
      'CONTEO',
      'Diferencia de conteo aprobada (conteo ' || v_count.id || ')'
        || COALESCE(': ' || NULLIF(btrim(p_note), ''), ''),
      p_by
    )
    RETURNING id INTO v_tx_id;
  END IF;

  UPDATE public.inventory_counts
     SET status           = CASE WHEN p_approve THEN 'approved' ELSE 'rejected' END,
         reviewed_by      = p_by,
         reviewed_at      = now(),
         review_note      = NULLIF(btrim(p_note), ''),
         adjustment_tx_id = v_tx_id
   WHERE id = p_count_id
  RETURNING * INTO v_count;

  RETURN v_count;
END;
$$;

REVOKE ALL ON FUNCTION public.registrar_conteo_inventario(uuid, numeric, uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.resolver_conteo_inventario(uuid, boolean, uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.registrar_conteo_inventario(uuid, numeric, uuid, text) TO service_role;
GRANT EXECUTE ON FUNCTION public.resolver_conteo_inventario(uuid, boolean, uuid, text) TO service_role;
GRANT ALL ON public.inventory_counts TO service_role;

COMMIT;
