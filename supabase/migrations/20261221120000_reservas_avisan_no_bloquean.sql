-- Reservas: avisan, no bloquean (dueño, 2026-12-21, plan.md §1b punto 2:
-- «Reservations are flags to be aware of not inmutable law»).
--
-- Antes, una salida que tocaba papel reservado para otra OT se rechazaba en
-- tres lugares (el trigger de stock, consumir_lote y reservar_lote). En planta
-- el papel sale igual, así que el rechazo sólo conseguía que la app no se
-- enterara. Ahora:
--
--   · la salida entra, y el movimiento guarda cuánto dejó corto a otras OTs
--     (`reserved_taken`) junto a quién lo hizo (`created_by`, ya existía);
--   · «quién está corto» se calcula en UN lugar, la vista
--     `inventory_reservas_estado`: el que reservó primero va primero. No se
--     guarda, así que se corrige solo cuando vuelve papel;
--   · se avisa a administración, planificación y Abastecimiento;
--   · se puede reservar para una OT que no está en la app, por su número;
--   · retirar para una OT descuenta su propia reserva, venga del canal que
--     venga. Antes sólo lo hacía consumir_lote: un consumo a mano dejaba la
--     reserva viva y el papel contaba dos veces.
--
-- Siguen siendo un NO: sacar más de lo que hay, un lote retenido y un
-- certificado vencido sin autorización.

-- ── 1. Reservar para una OT que no está en la app ──────────────────────────

ALTER TABLE public.inventory_reservations ALTER COLUMN ot_id DROP NOT NULL;
ALTER TABLE public.inventory_reservations ADD COLUMN external_ot_number text;
ALTER TABLE public.inventory_reservations
  ADD CONSTRAINT reservas_para_una_ot CHECK (
    (ot_id IS NOT NULL AND external_ot_number IS NULL)
    OR (ot_id IS NULL AND btrim(COALESCE(external_ot_number, '')) <> '')
  );
CREATE UNIQUE INDEX idx_reservas_una_por_ot_externa_y_lote
  ON public.inventory_reservations (lot_id, upper(btrim(external_ot_number)))
  WHERE status = 'activa' AND external_ot_number IS NOT NULL;

-- ── 2. Quién está corto ────────────────────────────────────────────────────

-- Una OT terminada o cancelada ya no espera papel: su reserva no deja corto a
-- nadie. Al reabrirla, vuelve a contar.
CREATE VIEW public.inventory_reservas_estado WITH (security_invoker = true) AS
SELECT r.id, r.lot_id, l.lot_number, l.item_id, l.quantity_available,
       r.ot_id, r.external_ot_number,
       COALESCE(o.ot_number, r.external_ot_number) AS ot_number,
       r.quantity, r.expires_at, r.created_by, r.created_at,
       GREATEST(0, LEAST(r.quantity,
         SUM(r.quantity) OVER (PARTITION BY r.lot_id ORDER BY r.created_at, r.id)
         - l.quantity_available)) AS faltan
  FROM public.inventory_reservations r
  JOIN public.inventory_lots l ON l.id = r.lot_id
  LEFT JOIN public.ots o ON o.id = r.ot_id
 WHERE r.status = 'activa' AND r.expires_at > now()
   AND (o.id IS NULL OR (o.status <> 'completed' AND o.cancelled_at IS NULL));

REVOKE ALL ON public.inventory_reservas_estado FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.inventory_reservas_estado TO service_role;

CREATE OR REPLACE VIEW public.inventory_lots_disponibilidad WITH (security_invoker = true) AS
SELECT l.id, l.lot_number, l.item_id, l.purchase_id, l.supplier_name, l.received_date,
       l.unit_cost, l.quantity_received, l.quantity_available,
       l.certification_code, l.certification_expires_on, l.blocked_reason,
       COALESCE(r.reservado, 0::numeric) AS reservado,
       GREATEST(l.quantity_available - COALESCE(r.reservado, 0::numeric), 0::numeric) AS libre,
       COALESCE(r.reservas, 0::bigint) AS reservas_activas
  FROM public.inventory_lots l
  LEFT JOIN LATERAL (
    SELECT sum(e.quantity) AS reservado, count(*) AS reservas
      FROM public.inventory_reservas_estado e
     WHERE e.lot_id = l.id
  ) r ON true;

-- ── 3. El movimiento guarda lo que tomó ────────────────────────────────────

ALTER TABLE public.inventory_stock_transactions
  ADD COLUMN reserved_taken numeric(12,3) NOT NULL DEFAULT 0;
COMMENT ON COLUMN public.inventory_stock_transactions.reserved_taken IS
  'Cuánto dejó corto a otras OTs con reserva sobre el lote. Lo escribe el trigger.';

CREATE OR REPLACE VIEW public.inventory_stock_transactions_v WITH (security_invoker = true) AS
SELECT t.id, t.created_at, t.tx_type, t.quantity, t.unit_cost,
       (COALESCE(t.unit_cost, l.unit_cost, i.estimated_unit_cost) * t.quantity)::numeric(12,4) AS estimated_total_cost,
       t.reference_code, t.notes, t.item_id, i.sku, i.name AS item_name, i.category, i.unit,
       t.lot_id, l.lot_number, l.certification_code, l.certification_expires_on,
       t.work_order_id, o.ot_number, o.client_name, t.created_by, t.reserved_taken
  FROM public.inventory_stock_transactions t
  JOIN public.inventory_items i ON i.id = t.item_id
  LEFT JOIN public.inventory_lots l ON l.id = t.lot_id
  LEFT JOIN public.ots o ON o.id = t.work_order_id;

CREATE OR REPLACE FUNCTION public.sync_inventory_lot_quantities()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_delta       NUMERIC(12,3);
  v_item_id     UUID;
  v_lot_item_id UUID;
  v_direction   TEXT;
  v_externa     TEXT;
  v_antes       NUMERIC := 0;
  v_despues     NUMERIC := 0;
BEGIN
  IF NEW.lot_id IS NULL THEN
    RAISE EXCEPTION 'Inventory transaction requires lot_id for traceability.';
  END IF;

  -- Bloquea la fila del lote ANTES de mirar reservas o saldo: es lo que hace
  -- que lo de abajo vea el estado real, no uno que otro movimiento
  -- concurrente todavía no terminó de escribir.
  SELECT item_id INTO v_lot_item_id
  FROM public.inventory_lots
  WHERE id = NEW.lot_id
  FOR UPDATE;

  IF v_lot_item_id IS NULL THEN
    RAISE EXCEPTION 'Lot % not found.', NEW.lot_id;
  END IF;

  v_item_id := COALESCE(NEW.item_id, v_lot_item_id);

  IF v_item_id <> v_lot_item_id THEN
    RAISE EXCEPTION 'Lot % does not belong to item %.', NEW.lot_id, v_item_id;
  END IF;

  NEW.item_id := v_item_id;

  SELECT direction INTO v_direction
  FROM public.movement_types
  WHERE code = NEW.tx_type AND active;

  IF v_direction IS NULL THEN
    RAISE EXCEPTION 'Unsupported or inactive inventory transaction type %', NEW.tx_type;
  END IF;

  -- La OT de papel para la que sale, si es un retiro externo.
  IF NEW.tx_type::text = 'issue_external_ot' THEN
    v_externa := upper(btrim(NEW.reference_code));
  END IF;

  IF v_direction = 'out' THEN
    SELECT COALESCE(SUM(faltan), 0) INTO v_antes
      FROM public.inventory_reservas_estado
     WHERE lot_id = NEW.lot_id
       AND NOT COALESCE(ot_id = NEW.work_order_id, false)
       AND NOT COALESCE(upper(btrim(external_ot_number)) = v_externa, false);
  END IF;

  v_delta := CASE WHEN v_direction = 'in' THEN NEW.quantity ELSE -NEW.quantity END;

  UPDATE public.inventory_lots
  SET quantity_available = quantity_available + v_delta
  WHERE id = NEW.lot_id
    AND quantity_available + v_delta >= 0;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Insufficient stock in lot % for quantity %.', NEW.lot_id, NEW.quantity;
  END IF;

  -- ── La reserva propia se gasta con la salida ─────────────────────────────
  -- Redondeado a 2 decimales, que es lo que guarda la reserva: un resto de
  -- 0,001 no puede quedar como una reserva de cero.
  IF NEW.tx_type::text IN ('consumption', 'issue_external_ot') THEN
    UPDATE public.inventory_reservations
       SET status      = CASE WHEN round(quantity - NEW.quantity, 2) <= 0 THEN 'consumida' ELSE status END,
           released_at = CASE WHEN round(quantity - NEW.quantity, 2) <= 0 THEN now() ELSE released_at END,
           quantity    = CASE WHEN round(quantity - NEW.quantity, 2) <= 0 THEN quantity ELSE round(quantity - NEW.quantity, 2) END
     WHERE lot_id = NEW.lot_id
       AND status = 'activa'
       AND (ot_id = NEW.work_order_id OR upper(btrim(external_ot_number)) = v_externa);
  END IF;

  -- ── Lo ajeno que quedó corto POR esta salida ─────────────────────────────
  -- Se compara antes y después: quien reservó primero y saca lo suyo no le
  -- quita nada a quien reservó después y ya estaba corto.
  NEW.reserved_taken := 0;
  IF v_direction = 'out' THEN
    SELECT COALESCE(SUM(faltan), 0) INTO v_despues
      FROM public.inventory_reservas_estado
     WHERE lot_id = NEW.lot_id
       AND NOT COALESCE(ot_id = NEW.work_order_id, false)
       AND NOT COALESCE(upper(btrim(external_ot_number)) = v_externa, false);
    NEW.reserved_taken := GREATEST(0, v_despues - v_antes);
  END IF;

  IF NEW.created_by IS NULL THEN
    NEW.created_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$function$;

-- ── 4. Avisar ──────────────────────────────────────────────────────────────

-- En la base y no en una ruta: el papel sale por un QR, un WhatsApp, el
-- Tablero, un movimiento a mano o un conteo aprobado, y ninguno puede
-- olvidarse de avisar.
CREATE FUNCTION public.avisar_reserva_corta()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_lote   TEXT;
  v_unidad TEXT;
  v_cortas TEXT;
BEGIN
  SELECT l.lot_number, COALESCE(NULLIF(i.unit, ''), 'unidades') INTO v_lote, v_unidad
    FROM inventory_lots l JOIN inventory_items i ON i.id = l.item_id
   WHERE l.id = NEW.lot_id;

  SELECT string_agg(format('OT %s (faltan %s %s)', ot_number, trim_scale(faltan), v_unidad), ', ' ORDER BY created_at)
    INTO v_cortas
    FROM inventory_reservas_estado
   WHERE lot_id = NEW.lot_id AND faltan > 0
     AND NOT COALESCE(ot_id = NEW.work_order_id, false)
     AND NOT (NEW.tx_type::text = 'issue_external_ot'
              AND COALESCE(upper(btrim(external_ot_number)) = upper(btrim(NEW.reference_code)), false));

  INSERT INTO notifications (user_id, type, title, message, resource_type, resource_id, metadata)
  SELECT DISTINCT ur.user_id, 'system_alert'::notification_type,
         format('Papel reservado usado: lote %s', v_lote),
         format('Salieron %s %s y quedó corta: %s.', trim_scale(NEW.quantity), v_unidad, v_cortas),
         'inventory_lot', NEW.lot_id,
         jsonb_build_object('tx_id', NEW.id, 'reserved_taken', NEW.reserved_taken)
    FROM user_roles ur
   WHERE ur.role::text IN ('admin', 'manager', 'supervisor', 'abastecimiento')
     AND ur.user_id IS DISTINCT FROM NEW.created_by;
  RETURN NULL;
END;
$function$;
REVOKE ALL ON FUNCTION public.avisar_reserva_corta() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trg_avisar_reserva_corta
  AFTER INSERT ON public.inventory_stock_transactions
  FOR EACH ROW WHEN (NEW.reserved_taken > 0)
  EXECUTE FUNCTION public.avisar_reserva_corta();

-- ── 5. consumir_lote: sin el rechazo, y dice lo que tomó ───────────────────

CREATE OR REPLACE FUNCTION public.consumir_lote(p_lot_id uuid, p_ot_id uuid, p_quantity numeric, p_by uuid DEFAULT NULL::uuid, p_stage text DEFAULT NULL::text, p_override_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_lot     public.inventory_lots%ROWTYPE;
  v_item    public.inventory_items%ROWTYPE;
  v_ot      public.ots%ROWTYPE;
  v_req     public.certification_requirements%ROWTYPE;
  v_vence   DATE;
  v_dias    INTEGER;
  v_desvio  BOOLEAN := false;
  v_propia  NUMERIC := 0;
  v_tomado  NUMERIC := 0;
  v_unidad  TEXT;
  v_tx_id   UUID;
BEGIN
  SELECT * INTO v_lot FROM inventory_lots WHERE id = p_lot_id FOR UPDATE;
  IF v_lot.id IS NULL THEN
    RAISE EXCEPTION 'No existe ese lote. El código puede estar borroso.';
  END IF;

  SELECT * INTO v_ot FROM ots WHERE id = p_ot_id;
  IF v_ot.id IS NULL THEN
    RAISE EXCEPTION 'No existe esa OT.';
  END IF;

  SELECT * INTO v_item FROM inventory_items WHERE id = v_lot.item_id;
  v_unidad := COALESCE(NULLIF(v_item.unit, ''), 'unidades');

  IF p_quantity IS NULL OR p_quantity <= 0 THEN
    RAISE EXCEPTION 'Cantidad inválida.';
  END IF;

  IF v_lot.blocked_reason IS NOT NULL THEN
    RAISE EXCEPTION 'El lote % está retenido: %', v_lot.lot_number, v_lot.blocked_reason;
  END IF;

  IF COALESCE(v_lot.quantity_available, 0) < p_quantity THEN
    RAISE EXCEPTION 'El lote % tiene % % y estás sacando %.',
      v_lot.lot_number, trim_scale(round(COALESCE(v_lot.quantity_available, 0), 2)), v_unidad,
      trim_scale(round(p_quantity, 2));
  END IF;

  SELECT COALESCE(SUM(quantity), 0) INTO v_propia
    FROM inventory_reservations
   WHERE lot_id = p_lot_id AND ot_id = p_ot_id AND status = 'activa' AND expires_at > now();

  SELECT * INTO v_req FROM certification_requirements
   WHERE material_category = lower(COALESCE(v_item.category::text, ''));
  IF v_req.id IS NULL THEN
    SELECT * INTO v_req FROM certification_requirements WHERE material_category IS NULL;
  END IF;

  IF COALESCE(v_item.is_certification_required, false) THEN
    v_vence := v_lot.certification_expires_on;
    IF v_vence IS NULL THEN
      IF COALESCE(btrim(p_override_reason), '') = '' THEN
        RAISE EXCEPTION
          'El lote % no tiene certificado y % lo exige. Hace falta autorización de %.',
          v_lot.lot_number, COALESCE(v_item.name, 'este material'),
          COALESCE(v_req.override_role, 'Calidad');
      END IF;
      v_desvio := true;
    ELSE
      v_dias := v_vence - CURRENT_DATE;
      IF v_dias < COALESCE(v_req.min_days_valid_at_use, 0) THEN
        IF COALESCE(btrim(p_override_reason), '') = '' THEN
          RAISE EXCEPTION
            'El certificado del lote % venció el %. No puede ir a producción sin autorización de %.',
            v_lot.lot_number, to_char(v_vence, 'DD-MM-YYYY'),
            COALESCE(v_req.override_role, 'Calidad');
        END IF;
        v_desvio := true;
      END IF;
    END IF;
  END IF;

  -- Este INSERT es el que cuesta la OT (trg_cost_ot_material_movement), gasta
  -- su reserva y mide lo que tomó de otras (sync_inventory_lot_quantities).
  INSERT INTO inventory_stock_transactions (
    item_id, lot_id, tx_type, quantity, unit_cost,
    work_order_id, reference_code, notes, created_by,
    authorized_deviation, deviation_reason
  ) VALUES (
    v_lot.item_id, p_lot_id, 'consumption', p_quantity, COALESCE(v_lot.unit_cost, 0),
    p_ot_id, v_lot.lot_number, COALESCE(p_stage, 'consumo'), p_by,
    v_desvio, CASE WHEN v_desvio THEN btrim(p_override_reason) END
  )
  RETURNING id, reserved_taken INTO v_tx_id, v_tomado;

  RETURN jsonb_build_object(
    'tx_id', v_tx_id,
    'lot_number', v_lot.lot_number, 'material', v_item.name, 'ot_number', v_ot.ot_number,
    'quantity', p_quantity, 'unit', v_unidad, 'unit_cost', COALESCE(v_lot.unit_cost, 0),
    'remaining', COALESCE(v_lot.quantity_available, 0) - p_quantity,
    'reserved_before', v_propia, 'reserved_taken', v_tomado, 'cert_expires', v_lot.certification_expires_on, 'override', v_desvio
  );
END;
$function$;

-- ── 6. Reservar y liberar, también para una OT de papel ────────────────────

-- Cambia la firma: se borra la anterior para no dejar dos versiones. El
-- parámetro nuevo tiene valor por defecto, así que quien llama con los de
-- antes sigue funcionando.
DROP FUNCTION public.reservar_lote(uuid, uuid, numeric, uuid);
CREATE FUNCTION public.reservar_lote(p_lot_id uuid, p_ot_id uuid, p_quantity numeric, p_by uuid DEFAULT NULL::uuid, p_external_ot text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_lot      public.inventory_lots%ROWTYPE;
  v_ot       public.ots%ROWTYPE;
  v_externa  TEXT := NULLIF(btrim(COALESCE(p_external_ot, '')), '');
  v_unidad   TEXT;
  v_vence    TIMESTAMPTZ;
  v_id       UUID;
  v_total    NUMERIC;
BEGIN
  SELECT * INTO v_lot FROM inventory_lots WHERE id = p_lot_id FOR UPDATE;
  IF v_lot.id IS NULL THEN
    RAISE EXCEPTION 'No existe ese lote.';
  END IF;
  IF v_lot.blocked_reason IS NOT NULL THEN
    RAISE EXCEPTION 'El lote % está retenido: %', v_lot.lot_number, v_lot.blocked_reason;
  END IF;

  IF (p_ot_id IS NULL) = (v_externa IS NULL) THEN
    RAISE EXCEPTION 'Indica una OT de la app o el número de una OT de papel, no las dos.';
  END IF;
  IF p_ot_id IS NOT NULL THEN
    SELECT * INTO v_ot FROM ots WHERE id = p_ot_id;
    IF v_ot.id IS NULL THEN
      RAISE EXCEPTION 'No existe esa OT.';
    END IF;
  ELSIF EXISTS (SELECT 1 FROM ots WHERE upper(btrim(ot_number)) = upper(v_externa)) THEN
    RAISE EXCEPTION 'La OT % ya está en la app: elígela de la lista.', v_externa;
  END IF;

  IF p_quantity IS NULL OR p_quantity <= 0 THEN
    RAISE EXCEPTION 'Cantidad inválida.';
  END IF;

  SELECT COALESCE(NULLIF(unit, ''), 'unidades') INTO v_unidad FROM inventory_items WHERE id = v_lot.item_id;
  -- Reservar encima de otra OT se avisa; reservar papel que no existe, no se puede.
  IF p_quantity > COALESCE(v_lot.quantity_available, 0) THEN
    RAISE EXCEPTION 'El lote % tiene % %: no se pueden reservar %.',
      v_lot.lot_number, trim_scale(round(COALESCE(v_lot.quantity_available, 0), 2)), v_unidad,
      trim_scale(round(p_quantity, 2));
  END IF;

  v_vence := GREATEST(
    COALESCE(v_ot.deadline::timestamptz, now()) + INTERVAL '7 days',
    -- Una OT de papel no tiene fecha en la app: 30 días, y vence sola.
    now() + CASE WHEN p_ot_id IS NULL THEN INTERVAL '30 days' ELSE INTERVAL '7 days' END
  );

  IF p_ot_id IS NOT NULL THEN
    INSERT INTO inventory_reservations (lot_id, ot_id, quantity, expires_at, created_by)
    VALUES (p_lot_id, p_ot_id, p_quantity, v_vence, p_by)
    ON CONFLICT (ot_id, lot_id) WHERE status = 'activa'
    DO UPDATE SET quantity = EXCLUDED.quantity, expires_at = EXCLUDED.expires_at
    RETURNING id INTO v_id;
  ELSE
    INSERT INTO inventory_reservations (lot_id, external_ot_number, quantity, expires_at, created_by)
    VALUES (p_lot_id, v_externa, p_quantity, v_vence, p_by)
    ON CONFLICT (lot_id, upper(btrim(external_ot_number))) WHERE status = 'activa' AND external_ot_number IS NOT NULL
    DO UPDATE SET quantity = EXCLUDED.quantity, expires_at = EXCLUDED.expires_at
    RETURNING id INTO v_id;
  END IF;

  SELECT COALESCE(SUM(quantity), 0) INTO v_total
    FROM inventory_reservas_estado WHERE lot_id = p_lot_id;

  RETURN jsonb_build_object(
    'id', v_id, 'lot_number', v_lot.lot_number,
    'ot_number', COALESCE(v_ot.ot_number, v_externa),
    'quantity', p_quantity, 'expires_at', v_vence, 'unit', v_unidad,
    'reservado_total', v_total, 'disponible', v_lot.quantity_available,
    'faltan', GREATEST(0, v_total - v_lot.quantity_available)
  );
END;
$function$;
REVOKE ALL ON FUNCTION public.reservar_lote(uuid, uuid, numeric, uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reservar_lote(uuid, uuid, numeric, uuid, text) TO service_role;

DROP FUNCTION public.liberar_reserva(uuid, uuid, text);
CREATE FUNCTION public.liberar_reserva(p_ot_id uuid, p_lot_id uuid, p_motivo text, p_external_ot text DEFAULT NULL::text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_n INTEGER;
BEGIN
  IF COALESCE(btrim(p_motivo), '') = '' THEN
    RAISE EXCEPTION 'Liberar una reserva exige decir por qué.';
  END IF;

  UPDATE inventory_reservations
     SET status = 'liberada', released_at = now(), released_reason = btrim(p_motivo)
   WHERE (ot_id = p_ot_id
          OR (p_ot_id IS NULL AND upper(btrim(external_ot_number)) = upper(btrim(p_external_ot))))
     AND (p_lot_id IS NULL OR lot_id = p_lot_id)
     AND status = 'activa';

  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$function$;
REVOKE ALL ON FUNCTION public.liberar_reserva(uuid, uuid, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.liberar_reserva(uuid, uuid, text, text) TO service_role;
