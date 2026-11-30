-- Generado por scripts/build-baseline.mjs el 2026-11-30 desde el dump de staging.
-- Staging en la versión 20261128120000 (220 migraciones). No editar a mano: regenerar.




SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "pg_catalog";






COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "btree_gist" WITH SCHEMA "public";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pg_trgm" WITH SCHEMA "public";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE TYPE "public"."app_role" AS ENUM (
    'supervisor',
    'manager',
    'admin',
    'technician',
    'hr_manager',
    'vendedor'
);


ALTER TYPE "public"."app_role" OWNER TO "postgres";


CREATE TYPE "public"."bulk_job_status" AS ENUM (
    'queued',
    'running',
    'completed',
    'failed'
);


ALTER TYPE "public"."bulk_job_status" OWNER TO "postgres";


CREATE TYPE "public"."capture_channel" AS ENUM (
    'whatsapp',
    'qr',
    'manual',
    'photo',
    'system'
);


ALTER TYPE "public"."capture_channel" OWNER TO "postgres";


CREATE TYPE "public"."capture_domain" AS ENUM (
    'production',
    'warehouse',
    'dispatch',
    'receipt',
    'other'
);


ALTER TYPE "public"."capture_domain" OWNER TO "postgres";


CREATE TYPE "public"."capture_status" AS ENUM (
    'pending',
    'approved',
    'auto_approved',
    'rejected',
    'needs_revision'
);


ALTER TYPE "public"."capture_status" OWNER TO "postgres";


CREATE TYPE "public"."cost_line_category" AS ENUM (
    'material',
    'labor',
    'machine',
    'finishing',
    'outsourced',
    'overhead',
    'other'
);


ALTER TYPE "public"."cost_line_category" OWNER TO "postgres";


CREATE TYPE "public"."cost_line_kind" AS ENUM (
    'estimate',
    'committed',
    'actual'
);


ALTER TYPE "public"."cost_line_kind" OWNER TO "postgres";


CREATE TYPE "public"."dispatch_status" AS ENUM (
    'draft',
    'dispatched',
    'delivered',
    'cancelled'
);


ALTER TYPE "public"."dispatch_status" OWNER TO "postgres";


CREATE TYPE "public"."dte_status" AS ENUM (
    'not_sent',
    'pending',
    'accepted',
    'rejected',
    'error'
);


ALTER TYPE "public"."dte_status" OWNER TO "postgres";


CREATE TYPE "public"."employee_status" AS ENUM (
    'active',
    'inactive',
    'on_leave',
    'terminated'
);


ALTER TYPE "public"."employee_status" OWNER TO "postgres";


CREATE TYPE "public"."employment_contract_type" AS ENUM (
    'full_time',
    'part_time',
    'temporary',
    'contractor',
    'intern'
);


ALTER TYPE "public"."employment_contract_type" OWNER TO "postgres";


CREATE TYPE "public"."factura_compra_status" AS ENUM (
    'received',
    'matched',
    'disputed',
    'paid'
);


ALTER TYPE "public"."factura_compra_status" OWNER TO "postgres";


CREATE TYPE "public"."hr_document_status" AS ENUM (
    'active',
    'expired',
    'archived'
);


ALTER TYPE "public"."hr_document_status" OWNER TO "postgres";


CREATE TYPE "public"."hr_document_type" AS ENUM (
    'contract',
    'certification',
    'policy',
    'training',
    'other'
);


ALTER TYPE "public"."hr_document_type" OWNER TO "postgres";


CREATE TYPE "public"."hr_leave_type" AS ENUM (
    'vacation',
    'sick',
    'personal',
    'maternity',
    'paternity',
    'unpaid',
    'other'
);


ALTER TYPE "public"."hr_leave_type" OWNER TO "postgres";


CREATE TYPE "public"."incentive_award_status" AS ENUM (
    'pending',
    'approved',
    'paid',
    'cancelled'
);


ALTER TYPE "public"."incentive_award_status" OWNER TO "postgres";


CREATE TYPE "public"."incentive_rule_type" AS ENUM (
    'fixed_amount',
    'percentage',
    'free_trial',
    'fixed_bonus',
    'performance_bonus',
    'attendance_bonus',
    'overtime_bonus',
    'penalty_adjustment'
);


ALTER TYPE "public"."incentive_rule_type" OWNER TO "postgres";


CREATE TYPE "public"."integration_status" AS ENUM (
    'inactive',
    'active',
    'error'
);


ALTER TYPE "public"."integration_status" OWNER TO "postgres";


CREATE TYPE "public"."inventory_item_category" AS ENUM (
    'tool',
    'supply',
    'product_input',
    'spare_part'
);


ALTER TYPE "public"."inventory_item_category" OWNER TO "postgres";


CREATE TYPE "public"."inventory_tx_type" AS ENUM (
    'purchase',
    'consumption',
    'adjustment_in',
    'adjustment_out',
    'return_to_stock'
);


ALTER TYPE "public"."inventory_tx_type" OWNER TO "postgres";


CREATE TYPE "public"."job_status" AS ENUM (
    'pending',
    'in_progress',
    'completed',
    'delivered'
);


ALTER TYPE "public"."job_status" OWNER TO "postgres";


CREATE TYPE "public"."leave_request_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'cancelled'
);


ALTER TYPE "public"."leave_request_status" OWNER TO "postgres";


CREATE TYPE "public"."machine_status" AS ENUM (
    'idle',
    'running',
    'maintenance',
    'offline',
    'setup',
    'breakdown'
);


ALTER TYPE "public"."machine_status" OWNER TO "postgres";


CREATE TYPE "public"."machine_type" AS ENUM (
    'offset_printer',
    'die_cutter',
    'guillotine',
    'digital_printer',
    'pre_press',
    'manual_workshop',
    'delivery',
    'folder',
    'collator',
    'stitcher',
    'perfect_binder',
    'laminator'
);


ALTER TYPE "public"."machine_type" OWNER TO "postgres";


CREATE TYPE "public"."machine_usage_unit" AS ENUM (
    'impressions',
    'hours',
    'kilometers',
    'cycles'
);


ALTER TYPE "public"."machine_usage_unit" OWNER TO "postgres";


CREATE TYPE "public"."maintenance_status" AS ENUM (
    'scheduled',
    'in_progress',
    'completed',
    'cancelled',
    'overdue'
);


ALTER TYPE "public"."maintenance_status" OWNER TO "postgres";


CREATE TYPE "public"."maintenance_type" AS ENUM (
    'preventive',
    'corrective',
    'emergency',
    'inspection',
    'cleaning'
);


ALTER TYPE "public"."maintenance_type" OWNER TO "postgres";


CREATE TYPE "public"."notification_type" AS ENUM (
    'ot_status_changed',
    'ot_approval_required',
    'ot_approved',
    'ot_rejected',
    'report_ready',
    'system_alert',
    'maintenance_schedule_due'
);


ALTER TYPE "public"."notification_type" OWNER TO "postgres";


CREATE TYPE "public"."oc_status" AS ENUM (
    'draft',
    'sent',
    'received',
    'invoiced',
    'closed',
    'cancelled'
);


ALTER TYPE "public"."oc_status" OWNER TO "postgres";


CREATE TYPE "public"."ot_approval_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'revision_requested'
);


ALTER TYPE "public"."ot_approval_status" OWNER TO "postgres";


CREATE TYPE "public"."ot_color_mode" AS ENUM (
    'cmyk',
    '1_color',
    '2_color',
    '3_color',
    'cmyk_pantone',
    'sin_impresion'
);


ALTER TYPE "public"."ot_color_mode" OWNER TO "postgres";


CREATE TYPE "public"."ot_operation_category" AS ENUM (
    'materiales',
    'impresion',
    'terminaciones',
    'tercerizado',
    'otros'
);


ALTER TYPE "public"."ot_operation_category" OWNER TO "postgres";


CREATE TYPE "public"."ot_priority_level" AS ENUM (
    'baja',
    'normal',
    'alta',
    'urgente'
);


ALTER TYPE "public"."ot_priority_level" OWNER TO "postgres";


CREATE TYPE "public"."ot_product_type" AS ENUM (
    'etiqueta',
    'caja_display',
    'caja_plegadiza',
    'volante',
    'afiche',
    'brochure',
    'carpeta',
    'sobre',
    'bolsa',
    'otro'
);


ALTER TYPE "public"."ot_product_type" OWNER TO "postgres";


CREATE TYPE "public"."ot_status" AS ENUM (
    'pre_press',
    'visto_bueno',
    'paper_purchase',
    'in_storage',
    'guillotine_first_cut',
    'offset_printing',
    'digital_printing',
    'die_cutting',
    'guillotine_final_cut',
    'workshop',
    'outsourced',
    'workshop_revision',
    'ready_for_delivery',
    'in_delivery',
    'completed'
);


ALTER TYPE "public"."ot_status" OWNER TO "postgres";


CREATE TYPE "public"."ot_substrate_type" AS ENUM (
    'cauche',
    'bond',
    'couche',
    'cartulina',
    'kraft',
    'adhesivo',
    'vinilo',
    'otro'
);


ALTER TYPE "public"."ot_substrate_type" OWNER TO "postgres";


CREATE TYPE "public"."report_export_status" AS ENUM (
    'queued',
    'processing',
    'ready',
    'failed'
);


ALTER TYPE "public"."report_export_status" OWNER TO "postgres";


CREATE TYPE "public"."sales_invoice_status" AS ENUM (
    'issued',
    'sent',
    'paid',
    'cancelled'
);


ALTER TYPE "public"."sales_invoice_status" OWNER TO "postgres";


CREATE TYPE "public"."skill_tree_type" AS ENUM (
    'foundational',
    'technical',
    'operational',
    'supervisory',
    'specialized'
);


ALTER TYPE "public"."skill_tree_type" OWNER TO "postgres";


CREATE TYPE "public"."task_action" AS ENUM (
    'clean',
    'lubricate',
    'check',
    'replace',
    'adjust',
    'inspect',
    'service',
    'fill',
    'other'
);


ALTER TYPE "public"."task_action" OWNER TO "postgres";


CREATE TYPE "public"."task_frequency" AS ENUM (
    'daily',
    'weekly',
    'biweekly',
    'monthly',
    'quarterly',
    'semiannual',
    'annual'
);


ALTER TYPE "public"."task_frequency" OWNER TO "postgres";


CREATE TYPE "public"."task_type" AS ENUM (
    'detachment',
    'revision',
    'packaging',
    'printing',
    'cutting',
    'delivery'
);


ALTER TYPE "public"."task_type" OWNER TO "postgres";


CREATE TYPE "public"."vb_status" AS ENUM (
    'draft',
    'sent',
    'signed',
    'converted',
    'rejected',
    'expired'
);


ALTER TYPE "public"."vb_status" OWNER TO "postgres";


CREATE TYPE "public"."warehouse_action_type" AS ENUM (
    'receive',
    'use',
    'return',
    'check',
    'unknown'
);


ALTER TYPE "public"."warehouse_action_type" OWNER TO "postgres";


CREATE TYPE "public"."warehouse_review_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'needs_revision',
    'auto_approved'
);


ALTER TYPE "public"."warehouse_review_status" OWNER TO "postgres";


CREATE TYPE "public"."whatsapp_message_type" AS ENUM (
    'start',
    'end',
    'update',
    'unknown'
);


ALTER TYPE "public"."whatsapp_message_type" OWNER TO "postgres";


CREATE TYPE "public"."whatsapp_review_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'needs_revision',
    'auto_approved'
);


ALTER TYPE "public"."whatsapp_review_status" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."accrue_leave_balances"("target_date" "date" DEFAULT CURRENT_DATE) RETURNS integer
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_updated INTEGER := 0;
BEGIN
  WITH eligible AS (
    SELECT
      id,
      accrual_rate_per_month,
      max_balance_hours,
      balance_hours,
      accrued_hours,
      COALESCE(last_accrued_on, target_date) AS last_accrued_on,
      (
        (EXTRACT(YEAR FROM age(target_date, COALESCE(last_accrued_on, target_date)))::INTEGER * 12)
        + EXTRACT(MONTH FROM age(target_date, COALESCE(last_accrued_on, target_date)))::INTEGER
      ) AS months_to_accrue
    FROM public.leave_balances
    WHERE accrual_rate_per_month > 0
  )
  UPDATE public.leave_balances lb
  SET
    accrued_hours = lb.accrued_hours + (eligible.months_to_accrue * lb.accrual_rate_per_month),
    balance_hours = CASE
      WHEN lb.max_balance_hours > 0 THEN
        LEAST(
          lb.balance_hours + (eligible.months_to_accrue * lb.accrual_rate_per_month),
          lb.max_balance_hours
        )
      ELSE
        lb.balance_hours + (eligible.months_to_accrue * lb.accrual_rate_per_month)
    END,
    last_accrued_on = (lb.last_accrued_on + (eligible.months_to_accrue || ' months')::INTERVAL)::DATE,
    as_of = target_date
  FROM eligible
  WHERE lb.id = eligible.id
    AND eligible.months_to_accrue > 0;

  GET DIAGNOSTICS v_updated = ROW_COUNT;
  RETURN v_updated;
END;
$$;


ALTER FUNCTION "public"."accrue_leave_balances"("target_date" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."actual_cost_only_when_consumed"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.kind <> 'actual' OR NEW.source = 'seed' THEN RETURN NEW; END IF;

  IF NEW.category = 'material' AND COALESCE(NEW.ref_type, '') NOT IN ('inventory_tx', 'maqueta') THEN
    RAISE EXCEPTION 'El material se carga a la OT cuando se consume desde bodega, al costo real de su lote. «%» no puede escribirlo directo.', NEW.source
      USING ERRCODE = 'check_violation';
  END IF;

  IF NEW.category = 'machine' AND COALESCE(NEW.ref_type, '') <> 'stage_pass' THEN
    RAISE EXCEPTION 'El tiempo de máquina se carga a la OT cuando se cierra la pasada que lo usó (horas, o clics en digital). «%» no puede escribirlo directo.', NEW.source
      USING ERRCODE = 'check_violation';
  END IF;

  IF NEW.category = 'labor' AND COALESCE(NEW.ref_type, '') NOT IN ('stage_pass', 'maqueta') THEN
    RAISE EXCEPTION 'La mano de obra se carga a la OT al cerrar la pasada: la gente que Planta asignó a la máquina, por las horas que la OT estuvo en su turno. «%» no puede escribirla directo.', NEW.source
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."actual_cost_only_when_consumed"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."actual_cost_only_when_consumed"() IS 'Material real sólo desde un movimiento de inventario; máquina y mano de obra reales sólo desde una pasada cerrada. Migraciones 20261110120000 y 20261111120000.';



CREATE OR REPLACE FUNCTION "public"."apply_capture_event"("p_event_id" "uuid", "p_actor" "uuid" DEFAULT NULL::"uuid") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_e        public.capture_events%ROWTYPE;
  v_by       UUID;
  v_user     UUID;
  v_legacy   BOOLEAN := false;
  v_costs    JSONB;
  v_line     JSONB;
  v_ref      TEXT;
  v_origin   TEXT;
  v_tx_type  public.inventory_tx_type;
  v_lot_id   UUID;
  v_tx_id    UUID;
  v_supplier TEXT;
  v_consumo  JSONB;
BEGIN
  SELECT * INTO v_e FROM public.capture_events WHERE id = p_event_id FOR UPDATE;
  IF v_e.id IS NULL THEN RAISE EXCEPTION 'Captura no encontrada: %', p_event_id; END IF;
  IF v_e.status NOT IN ('approved', 'auto_approved') THEN
    RAISE EXCEPTION 'La captura debe estar aprobada antes de aplicarse (estado: %)', v_e.status;
  END IF;

  IF v_e.legacy_table = 'whatsapp_production_logs' THEN
    SELECT fed_to_system INTO v_legacy FROM public.whatsapp_production_logs WHERE id = v_e.legacy_id FOR UPDATE;
  ELSIF v_e.legacy_table = 'whatsapp_warehouse_logs' THEN
    SELECT fed_to_inventory, supplier_name INTO v_legacy, v_supplier
      FROM public.whatsapp_warehouse_logs WHERE id = v_e.legacy_id FOR UPDATE;
  END IF;
  IF v_e.applied OR COALESCE(v_legacy, false) THEN
    RAISE EXCEPTION 'La captura ya fue aplicada';
  END IF;

  v_by := COALESCE(p_actor, v_e.reviewed_by);
  SELECT id INTO v_user FROM auth.users WHERE id = v_by;

  v_ref    := LEFT(COALESCE(v_e.legacy_id, v_e.id)::TEXT, 8);
  v_origin := CASE v_e.channel::TEXT WHEN 'whatsapp' THEN 'WhatsApp' ELSE 'captura' END;

  IF v_e.domain = 'production' THEN
    IF v_e.ot_id IS NULL THEN RAISE EXCEPTION 'La captura no tiene OT: no hay a dónde cargar el costo'; END IF;
    v_costs := COALESCE(v_e.corrected_costs, v_e.inferred_costs, '{}'::jsonb);

    -- Ni material ni máquina. El papel y la tinta entran cuando salen de
    -- bodega, al costo de su lote; la máquina, cuando se cierra la pasada
    -- (horas, o clics en digital) — y el parte ya alimenta esa pasada con sus
    -- horas y pliegos. Una línea acá los contaría otra vez y a otro precio. Las
    -- capturas viejas que todavía traen esas líneas se aplican sin ellas.
    -- Un parte sin líneas es válido: su valor es la cantidad y el avance.
    -- Material, máquina y mano de obra salen del consumo y de la pasada, no del parte.
    IF jsonb_typeof(v_costs->'cost_lines') = 'array' THEN
      FOR v_line IN SELECT * FROM jsonb_array_elements(v_costs->'cost_lines') LOOP
        CONTINUE WHEN public.map_real_cost_category(COALESCE(v_line->>'category', 'otros')) IN ('material', 'machine', 'labor');
        -- Directo al libro (2026-11-27): antes iba a ot_real_costs y un
        -- disparador lo copiaba acá. ref_id = la captura que lo trajo.
        INSERT INTO public.ot_cost_lines
          (ot_id, kind, category, description, quantity, unit, unit_cost,
           occurred_at, recorded_by, source, ref_type, ref_id, notes)
        VALUES (
          v_e.ot_id, 'actual', public.map_real_cost_category(COALESCE(v_line->>'category', 'otros')),
          v_line->>'description',
          COALESCE((v_line->>'quantity')::NUMERIC, 0), COALESCE(v_line->>'unit', 'unit'),
          COALESCE((v_line->>'unit_cost')::NUMERIC, 0),
          now(), v_user, 'whatsapp_report', 'capture', v_e.id,
          'WA-' || v_ref || ' — registrado vía ' || v_origin || ' por ' || COALESCE(v_e.operator_name, v_e.operator_phone, 'operario')
        );
      END LOOP;
    END IF;

    IF v_e.legacy_table = 'whatsapp_production_logs' THEN
      UPDATE public.whatsapp_production_logs SET fed_to_system = true, updated_at = now() WHERE id = v_e.legacy_id;
    END IF;
    UPDATE public.capture_events
       SET applied = true, applied_ref_type = 'real_cost', updated_at = now()
     WHERE id = p_event_id;
    RETURN p_event_id;

  ELSIF v_e.domain = 'warehouse' THEN
    IF v_e.item_id IS NULL AND v_e.lot_id IS NULL THEN RAISE EXCEPTION 'Captura sin material vinculado'; END IF;
    CASE v_e.event_type
      WHEN 'receive' THEN v_tx_type := 'purchase';
      WHEN 'use'     THEN v_tx_type := 'consumption';
      WHEN 'return'  THEN v_tx_type := 'return_to_stock';
      ELSE
        -- El escaneo QR de un lote siempre es un consumo.
        IF v_e.channel::TEXT = 'qr' THEN v_tx_type := 'consumption';
        ELSE RAISE EXCEPTION 'Acción % no se puede aplicar a inventario', v_e.event_type; END IF;
    END CASE;
    IF v_e.quantity IS NULL OR v_e.quantity <= 0 THEN RAISE EXCEPTION 'Cantidad inválida — corregila antes de aprobar.'; END IF;
    IF v_e.channel::TEXT = 'qr' AND v_e.ot_id IS NULL THEN
      RAISE EXCEPTION 'Falta la OT — corregila antes de aprobar.';
    END IF;

    -- Consumo contra una OT: SIEMPRE por consumir_lote, venga de un QR, una
    -- foto o un WhatsApp. Antes la rama sin QR insertaba el consumo directo,
    -- sin retención, saldo, reserva ni certificado, y tomaba el lote MÁS
    -- NUEVO; el backflush toma el más viejo. Ahora: el lote que se nombró, o
    -- el reservado para esta OT, o el más viejo con saldo — la misma regla
    -- que backflush.
    IF v_tx_type = 'consumption' AND v_e.ot_id IS NOT NULL THEN
      v_lot_id := v_e.lot_id;
      IF v_lot_id IS NULL THEN
        SELECT l.id INTO v_lot_id
          FROM public.inventory_lots l
          LEFT JOIN public.inventory_reservations r
            ON r.lot_id = l.id AND r.ot_id = v_e.ot_id AND r.status = 'activa' AND r.expires_at > now()
         WHERE l.item_id = v_e.item_id AND l.quantity_available > 0 AND l.blocked_reason IS NULL
         ORDER BY (r.id IS NULL), l.received_date ASC, l.created_at ASC
         LIMIT 1;
      END IF;
      IF v_lot_id IS NULL THEN RAISE EXCEPTION 'No hay un lote con saldo de ese material. Recibilo en bodega primero.'; END IF;

      v_consumo := public.consumir_lote(v_lot_id, v_e.ot_id, v_e.quantity, v_user,
                     CASE WHEN v_e.channel::TEXT = 'qr' THEN 'foto_bodega' ELSE 'captura_' || v_e.channel::TEXT END, NULL);
      v_tx_id := (v_consumo->>'tx_id')::UUID;
    ELSE
      v_lot_id := v_e.lot_id;
      IF v_lot_id IS NULL THEN
        SELECT id INTO v_lot_id FROM public.inventory_lots
         WHERE item_id = v_e.item_id AND quantity_available > 0
         ORDER BY received_date ASC, created_at ASC LIMIT 1;
      END IF;
      IF v_lot_id IS NULL AND v_tx_type = 'purchase' THEN
        INSERT INTO public.inventory_lots
          (item_id, lot_number, purchase_id, supplier_name, received_date, unit_cost, oc_unit_cost, quantity_received, quantity_available)
        VALUES (v_e.item_id, 'WA-' || to_char(now(), 'YYYYMMDD-HH24MI'), v_e.purchase_id, v_supplier, CURRENT_DATE,
                COALESCE(v_e.unit_cost, 0), COALESCE(v_e.unit_cost, 0), v_e.quantity, v_e.quantity)
        RETURNING id INTO v_lot_id;
      END IF;
      IF v_lot_id IS NULL THEN RAISE EXCEPTION 'No hay lote para el material %. Creá un lote primero.', v_e.item_id; END IF;

      -- Una devolución con OT acredita a esa OT al costo de su lote (trigger);
      -- un consumo sin OT es gasto general de bodega y no toca ninguna OT.
      INSERT INTO public.inventory_stock_transactions
        (item_id, lot_id, work_order_id, tx_type, quantity, unit_cost, reference_code, notes, created_by)
      SELECT l.item_id, l.id, v_e.ot_id, v_tx_type, v_e.quantity,
             CASE WHEN v_tx_type = 'purchase' THEN COALESCE(v_e.unit_cost, l.unit_cost) ELSE l.unit_cost END,
             CASE WHEN v_e.legacy_id IS NOT NULL THEN 'WA-WH-' || v_e.legacy_id::TEXT ELSE 'CAP-' || v_e.id::TEXT END,
             COALESCE(v_e.review_comments, 'Vía ' || v_origin || ' bodega'), v_user
        FROM public.inventory_lots l WHERE l.id = v_lot_id
      RETURNING id INTO v_tx_id;
    END IF;

    IF v_e.legacy_table = 'whatsapp_warehouse_logs' THEN
      UPDATE public.whatsapp_warehouse_logs
         SET fed_to_inventory = true, inventory_tx_id = v_tx_id, lot_id = v_lot_id, updated_at = now()
       WHERE id = v_e.legacy_id;
    END IF;
    UPDATE public.capture_events
       SET applied = true, applied_ref_type = 'inventory_tx', applied_ref_id = v_tx_id, lot_id = v_lot_id, updated_at = now()
     WHERE id = p_event_id;
    RETURN v_tx_id;

  ELSE
    RAISE EXCEPTION 'Dominio % no soportado', v_e.domain;
  END IF;
END;
$$;


ALTER FUNCTION "public"."apply_capture_event"("p_event_id" "uuid", "p_actor" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."apply_capture_event"("p_event_id" "uuid", "p_actor" "uuid") IS 'Único camino de un parte aprobado al sistema (costos reales o inventario), para todas las pantallas. Mira y marca los dos guardias: capture_events.applied y el fed_* del log de origen.';



CREATE OR REPLACE FUNCTION "public"."apply_leave_request_balance"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_balance RECORD;
  v_year INTEGER;
  v_delta NUMERIC(8,2);
BEGIN
  v_year := EXTRACT(YEAR FROM NEW.start_date)::INTEGER;

  IF TG_OP = 'INSERT' THEN
    IF NEW.status = 'approved' THEN
      SELECT id, balance_hours, used_hours
      INTO v_balance
      FROM public.leave_balances
      WHERE employee_id = NEW.employee_id
        AND leave_type = NEW.leave_type
        AND balance_year = v_year
      FOR UPDATE;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'Leave balance missing for employee %, type %, year %', NEW.employee_id, NEW.leave_type, v_year;
      END IF;

      IF v_balance.balance_hours < NEW.hours_requested THEN
        RAISE EXCEPTION 'Insufficient leave balance for employee %, type %', NEW.employee_id, NEW.leave_type;
      END IF;

      UPDATE public.leave_balances
      SET
        balance_hours = balance_hours - NEW.hours_requested,
        used_hours = used_hours + NEW.hours_requested,
        as_of = CURRENT_DATE
      WHERE id = v_balance.id;
    END IF;

    RETURN NEW;
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF OLD.status <> 'approved' AND NEW.status = 'approved' THEN
      SELECT id, balance_hours, used_hours
      INTO v_balance
      FROM public.leave_balances
      WHERE employee_id = NEW.employee_id
        AND leave_type = NEW.leave_type
        AND balance_year = v_year
      FOR UPDATE;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'Leave balance missing for employee %, type %, year %', NEW.employee_id, NEW.leave_type, v_year;
      END IF;

      IF v_balance.balance_hours < NEW.hours_requested THEN
        RAISE EXCEPTION 'Insufficient leave balance for employee %, type %', NEW.employee_id, NEW.leave_type;
      END IF;

      UPDATE public.leave_balances
      SET
        balance_hours = balance_hours - NEW.hours_requested,
        used_hours = used_hours + NEW.hours_requested,
        as_of = CURRENT_DATE
      WHERE id = v_balance.id;

    ELSIF OLD.status = 'approved' AND NEW.status <> 'approved' THEN
      SELECT id, balance_hours, used_hours
      INTO v_balance
      FROM public.leave_balances
      WHERE employee_id = OLD.employee_id
        AND leave_type = OLD.leave_type
        AND balance_year = EXTRACT(YEAR FROM OLD.start_date)::INTEGER
      FOR UPDATE;

      IF FOUND THEN
        UPDATE public.leave_balances
        SET
          balance_hours = balance_hours + OLD.hours_requested,
          used_hours = GREATEST(0, used_hours - OLD.hours_requested),
          as_of = CURRENT_DATE
        WHERE id = v_balance.id;
      END IF;

    ELSIF OLD.status = 'approved' AND NEW.status = 'approved' AND NEW.hours_requested <> OLD.hours_requested THEN
      v_delta := NEW.hours_requested - OLD.hours_requested;

      SELECT id, balance_hours, used_hours
      INTO v_balance
      FROM public.leave_balances
      WHERE employee_id = NEW.employee_id
        AND leave_type = NEW.leave_type
        AND balance_year = v_year
      FOR UPDATE;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'Leave balance missing for employee %, type %, year %', NEW.employee_id, NEW.leave_type, v_year;
      END IF;

      IF v_delta > 0 THEN
        IF v_balance.balance_hours < v_delta THEN
          RAISE EXCEPTION 'Insufficient leave balance for employee %, type %', NEW.employee_id, NEW.leave_type;
        END IF;
        UPDATE public.leave_balances
        SET
          balance_hours = balance_hours - v_delta,
          used_hours = used_hours + v_delta,
          as_of = CURRENT_DATE
        WHERE id = v_balance.id;
      ELSE
        UPDATE public.leave_balances
        SET
          balance_hours = balance_hours + ABS(v_delta),
          used_hours = GREATEST(0, used_hours - ABS(v_delta)),
          as_of = CURRENT_DATE
        WHERE id = v_balance.id;
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."apply_leave_request_balance"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_monthly_payroll"("p_year" integer DEFAULT (EXTRACT(year FROM CURRENT_DATE))::integer, "p_month" integer DEFAULT (EXTRACT(month FROM CURRENT_DATE))::integer, "p_employee_id" "uuid" DEFAULT NULL::"uuid") RETURNS TABLE("employee_id" "uuid", "employee_name" "text", "regular_hours" numeric, "overtime_hours" numeric, "base_pay" numeric, "overtime_pay" numeric, "night_differential" numeric, "weekend_differential" numeric, "incentives" numeric, "gross_pay" numeric, "currency_code" "text", "assignments_count" integer)
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
  v_start_date DATE;
  v_end_date DATE;
BEGIN
  IF p_month < 1 OR p_month > 12 THEN
    RAISE EXCEPTION 'Invalid month: %. Expected 1-12.', p_month;
  END IF;

  v_start_date := make_date(p_year, p_month, 1);
  v_end_date := (v_start_date + INTERVAL '1 month - 1 day')::DATE;

  RETURN QUERY
  WITH assignment_hours AS (
    SELECT
      wa.employee_id AS employee_id,
      wa.date,
      wa.role,
      CASE WHEN wa.role ILIKE '%overtime%' THEN true ELSE false END AS is_overtime,
      public.shift_paid_hours(s.start_time, s.end_time, s.break_minutes)::NUMERIC AS hours,
      CASE WHEN EXTRACT(DOW FROM wa.date) IN (0, 6) THEN true ELSE false END AS is_weekend,
      CASE
        WHEN s.start_time >= TIME '20:00'
          OR s.start_time < TIME '06:00'
          OR s.end_time >= TIME '20:00'
          OR s.end_time < TIME '06:00'
        THEN true
        ELSE false
      END AS is_night
    FROM public.worker_assignments wa
    INNER JOIN public.shifts s ON s.id = wa.shift_id
    WHERE wa.date BETWEEN v_start_date AND v_end_date
      AND wa.employee_id IS NOT NULL
      AND (p_employee_id IS NULL OR wa.employee_id = p_employee_id)
  ),
  assignment_pay AS (
    SELECT
      ah.employee_id,
      ah.hours,
      ah.is_overtime,
      ROUND(
        (CASE WHEN ah.is_overtime THEN 0 ELSE ah.hours END)
        * COALESCE(cr.hourly_rate, 0),
        2
      )::NUMERIC AS base_pay,
      ROUND(
        (CASE WHEN ah.is_overtime THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * (
          CASE
            WHEN ah.is_overtime AND (ah.role ILIKE '%100%') THEN COALESCE(cr.overtime_multiplier_100, 2)
            ELSE COALESCE(cr.overtime_multiplier_50, 1.5)
          END
        ),
        2
      )::NUMERIC AS overtime_pay,
      ROUND(
        (CASE WHEN ah.is_night THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * GREATEST(COALESCE(cr.night_shift_multiplier, 1) - 1, 0),
        2
      )::NUMERIC AS night_differential,
      ROUND(
        (CASE WHEN ah.is_weekend THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * GREATEST(COALESCE(cr.weekend_multiplier, 1) - 1, 0),
        2
      )::NUMERIC AS weekend_differential,
      COALESCE(cr.currency_code, 'USD')::TEXT AS currency_code
    FROM assignment_hours ah
    LEFT JOIN LATERAL public.get_compensation_at_date(ah.employee_id, ah.date) cr ON true
  ),
  payroll_agg AS (
    SELECT
      employee_id,
      COALESCE(SUM(CASE WHEN is_overtime THEN 0 ELSE hours END), 0)::NUMERIC AS regular_hours,
      COALESCE(SUM(CASE WHEN is_overtime THEN hours ELSE 0 END), 0)::NUMERIC AS overtime_hours,
      COALESCE(SUM(base_pay), 0)::NUMERIC AS base_pay,
      COALESCE(SUM(overtime_pay), 0)::NUMERIC AS overtime_pay,
      COALESCE(SUM(night_differential), 0)::NUMERIC AS night_differential,
      COALESCE(SUM(weekend_differential), 0)::NUMERIC AS weekend_differential,
      COALESCE(SUM(base_pay + overtime_pay + night_differential + weekend_differential), 0)::NUMERIC AS assignment_pay,
      MAX(currency_code) AS currency_code,
      COUNT(*)::INTEGER AS assignments_count
    FROM assignment_pay
    GROUP BY employee_id
  ),
  incentive_agg AS (
    SELECT
      ei.employee_id,
      COALESCE(SUM(ei.amount), 0)::NUMERIC AS incentives,
      MAX(ei.currency_code) AS currency_code
    FROM public.employee_incentives ei
    WHERE ei.awarded_date BETWEEN v_start_date AND v_end_date
      AND ei.status IN ('approved', 'paid')
      AND (p_employee_id IS NULL OR ei.employee_id = p_employee_id)
    GROUP BY ei.employee_id
  ),
  combined AS (
    SELECT
      COALESCE(pa.employee_id, ia.employee_id) AS employee_id,
      COALESCE(pa.regular_hours, 0)::NUMERIC AS regular_hours,
      COALESCE(pa.overtime_hours, 0)::NUMERIC AS overtime_hours,
      COALESCE(pa.base_pay, 0)::NUMERIC AS base_pay,
      COALESCE(pa.overtime_pay, 0)::NUMERIC AS overtime_pay,
      COALESCE(pa.night_differential, 0)::NUMERIC AS night_differential,
      COALESCE(pa.weekend_differential, 0)::NUMERIC AS weekend_differential,
      COALESCE(ia.incentives, 0)::NUMERIC AS incentives,
      (COALESCE(pa.assignment_pay, 0) + COALESCE(ia.incentives, 0))::NUMERIC AS gross_pay,
      COALESCE(pa.currency_code, ia.currency_code, 'USD')::TEXT AS currency_code,
      COALESCE(pa.assignments_count, 0)::INTEGER AS assignments_count
    FROM payroll_agg pa
    FULL OUTER JOIN incentive_agg ia ON ia.employee_id = pa.employee_id
  )
  SELECT
    c.employee_id,
    e.full_name AS employee_name,
    c.regular_hours,
    c.overtime_hours,
    c.base_pay,
    c.overtime_pay,
    c.night_differential,
    c.weekend_differential,
    c.incentives,
    c.gross_pay,
    c.currency_code,
    c.assignments_count
  FROM combined c
  INNER JOIN public.employees e ON e.id = c.employee_id
  ORDER BY e.full_name;
END;
$$;


ALTER FUNCTION "public"."calculate_monthly_payroll"("p_year" integer, "p_month" integer, "p_employee_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_payroll_for_assignment"("p_employee_id" "uuid", "p_assignment_date" "date", "p_regular_hours" numeric DEFAULT 8, "p_overtime_50_hours" numeric DEFAULT 0, "p_overtime_100_hours" numeric DEFAULT 0, "p_night_hours" numeric DEFAULT 0, "p_weekend_hours" numeric DEFAULT 0) RETURNS TABLE("base_pay" numeric, "overtime_50_pay" numeric, "overtime_100_pay" numeric, "night_differential" numeric, "weekend_differential" numeric, "total_pay" numeric, "hourly_rate" numeric, "currency_code" "text")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_comp_rate public.compensation_rates;
  v_base_pay NUMERIC;
  v_ot50_pay NUMERIC;
  v_ot100_pay NUMERIC;
  v_night_diff NUMERIC;
  v_weekend_diff NUMERIC;
  v_total NUMERIC;
BEGIN
  -- Get compensation rate at assignment date
  SELECT * INTO v_comp_rate
  FROM public.get_compensation_at_date(p_employee_id, p_assignment_date);
  
  IF v_comp_rate IS NULL THEN
    RAISE EXCEPTION 'No compensation rate found for employee % at date %', 
      p_employee_id, p_assignment_date;
  END IF;
  
  -- Calculate each component
  v_base_pay := ROUND(p_regular_hours * v_comp_rate.hourly_rate, 2);
  v_ot50_pay := ROUND(p_overtime_50_hours * v_comp_rate.hourly_rate * v_comp_rate.overtime_multiplier_50, 2);
  v_ot100_pay := ROUND(p_overtime_100_hours * v_comp_rate.hourly_rate * v_comp_rate.overtime_multiplier_100, 2);
  v_night_diff := ROUND(p_night_hours * v_comp_rate.hourly_rate * (v_comp_rate.night_shift_multiplier - 1), 2);
  v_weekend_diff := ROUND(p_weekend_hours * v_comp_rate.hourly_rate * (v_comp_rate.weekend_multiplier - 1), 2);
  v_total := v_base_pay + v_ot50_pay + v_ot100_pay + v_night_diff + v_weekend_diff;
  
  RETURN QUERY SELECT 
    v_base_pay,
    v_ot50_pay,
    v_ot100_pay,
    v_night_diff,
    v_weekend_diff,
    v_total,
    v_comp_rate.hourly_rate,
    v_comp_rate.currency_code;
END;
$$;


ALTER FUNCTION "public"."calculate_payroll_for_assignment"("p_employee_id" "uuid", "p_assignment_date" "date", "p_regular_hours" numeric, "p_overtime_50_hours" numeric, "p_overtime_100_hours" numeric, "p_night_hours" numeric, "p_weekend_hours" numeric) OWNER TO "postgres";


COMMENT ON FUNCTION "public"."calculate_payroll_for_assignment"("p_employee_id" "uuid", "p_assignment_date" "date", "p_regular_hours" numeric, "p_overtime_50_hours" numeric, "p_overtime_100_hours" numeric, "p_night_hours" numeric, "p_weekend_hours" numeric) IS 'Calculates detailed payroll breakdown using historical compensation rates. Handles regular, OT50%, OT100%, night differential, and weekend premium.';



CREATE OR REPLACE FUNCTION "public"."calculate_payroll_for_period"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date") RETURNS TABLE("total_regular_hours" numeric, "total_overtime_hours" numeric, "total_pay" numeric, "assignments_count" integer, "date_range" "daterange", "breakdown" "jsonb")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_regular_hours NUMERIC := 0;
  v_ot_hours NUMERIC := 0;
  v_total_pay NUMERIC := 0;
  v_count INTEGER := 0;
  v_breakdown JSONB := '[]'::jsonb;
  v_assignment RECORD;
  v_payroll RECORD;
BEGIN
  -- Iterate through all assignments in period
  FOR v_assignment IN
    SELECT 
      wa.date,
      wa.shift_id,
      s.start_time,
      s.end_time,
      wa.role,
      CASE 
        WHEN wa.role ILIKE '%overtime%' THEN 8.0
        ELSE 8.0
      END as hours,
      CASE 
        WHEN wa.role ILIKE '%overtime%' THEN true
        ELSE false
      END as is_overtime
    FROM public.worker_assignments wa
    LEFT JOIN public.shifts s ON wa.shift_id = s.id
    WHERE wa.employee_id = p_employee_id
      AND wa.date BETWEEN p_start_date AND p_end_date
    ORDER BY wa.date
  LOOP
    v_count := v_count + 1;
    
    -- Calculate pay for this day
    IF v_assignment.is_overtime THEN
      v_ot_hours := v_ot_hours + v_assignment.hours;
      
      SELECT * INTO v_payroll
      FROM public.calculate_payroll_for_assignment(
        p_employee_id,
        v_assignment.date,
        0, -- no regular hours on OT shift
        v_assignment.hours, -- OT hours at 50%
        0, 0, 0
      );
    ELSE
      v_regular_hours := v_regular_hours + v_assignment.hours;
      
      SELECT * INTO v_payroll
      FROM public.calculate_payroll_for_assignment(
        p_employee_id,
        v_assignment.date,
        v_assignment.hours,
        0, 0, 0, 0
      );
    END IF;
    
    v_total_pay := v_total_pay + v_payroll.total_pay;
    
    -- Add to breakdown
    v_breakdown := v_breakdown || jsonb_build_object(
      'date', v_assignment.date,
      'hours', v_assignment.hours,
      'is_overtime', v_assignment.is_overtime,
      'pay', v_payroll.total_pay,
      'hourly_rate', v_payroll.hourly_rate
    );
  END LOOP;
  
  RETURN QUERY SELECT 
    v_regular_hours,
    v_ot_hours,
    v_total_pay,
    v_count,
    daterange(p_start_date, p_end_date, '[]'),
    v_breakdown;
END;
$$;


ALTER FUNCTION "public"."calculate_payroll_for_period"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."calculate_payroll_for_period"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date") IS 'Calculates aggregated payroll for a date range with detailed breakdown. Uses historical rates for each day.';



CREATE OR REPLACE FUNCTION "public"."can_supervisor_view_employee"("p_user_id" "uuid", "p_employee_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT
    public.has_role_name(p_user_id, 'supervisor')
    AND EXISTS (
      SELECT 1
      FROM public.employees target
      JOIN public.employees self_emp ON self_emp.user_id = p_user_id
      WHERE target.id = p_employee_id
        AND self_emp.department IS NOT NULL
        AND target.department = self_emp.department
    );
$$;


ALTER FUNCTION "public"."can_supervisor_view_employee"("p_user_id" "uuid", "p_employee_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."catalogo_para_auditoria"() RETURNS "jsonb"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_catalog', 'pg_temp'
    AS $$
  SELECT jsonb_build_object(
    'columns', (
      SELECT jsonb_object_agg(t.table_name, t.cols)
      FROM (
        SELECT c.table_name, jsonb_agg(c.column_name ORDER BY c.ordinal_position) AS cols
        FROM information_schema.columns c
        WHERE c.table_schema = 'public'
        GROUP BY c.table_name
      ) t
    ),

    'functions', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object('name', f.proname, 'def', f.def)), '[]'::jsonb)
      FROM (
        SELECT p.proname, pg_get_functiondef(p.oid) AS def
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        LEFT JOIN pg_depend d
          ON d.objid = p.oid AND d.deptype = 'e'
        WHERE n.nspname = 'public'
          AND p.prokind = 'f'
          AND d.objid IS NULL
      ) f
    ),

    -- TODAS las tablas de cada disparador, no una. Un campo de `NEW` se acepta
    -- si existe en cualquiera de ellas; sólo el que no existe en ninguna se
    -- puede afirmar roto.
    'triggers', (
      SELECT COALESCE(jsonb_object_agg(t.proname, t.tablas), '{}'::jsonb)
      FROM (
        SELECT p.proname, jsonb_agg(DISTINCT cl.relname) AS tablas
        FROM pg_trigger tg
        JOIN pg_proc p  ON p.oid = tg.tgfoid
        JOIN pg_class cl ON cl.oid = tg.tgrelid
        JOIN pg_namespace n ON n.oid = cl.relnamespace
        WHERE NOT tg.tgisinternal AND n.nspname = 'public'
        GROUP BY p.proname
      ) t
    ),

    -- Estado real de RLS por tabla. `relrowsecurity` es la respuesta a «¿está
    -- activo?» que ningún grep sobre las migraciones puede dar.
    'seguridad', (
      SELECT COALESCE(jsonb_object_agg(s.relname, jsonb_build_object(
        'rls',      s.relrowsecurity,
        'forzado',  s.relforcerowsecurity,
        'policies', s.policies
      )), '{}'::jsonb)
      FROM (
        SELECT c.relname, c.relrowsecurity, c.relforcerowsecurity,
               (SELECT count(*) FROM pg_policy p WHERE p.polrelid = c.oid) AS policies
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relkind = 'r'
      ) s
    ),

    -- `security_invoker` por vista. Una vista sin esa opción corre con los
    -- permisos de quien la creó y pasa por encima de RLS.
    'vistas', (
      SELECT COALESCE(jsonb_object_agg(v.relname, jsonb_build_object(
        'security_invoker', v.invoker
      )), '{}'::jsonb)
      FROM (
        SELECT c.relname,
               COALESCE(
                 (SELECT o.option_value = 'true'
                  FROM pg_options_to_table(c.reloptions) AS o(option_name, option_value)
                  WHERE o.option_name = 'security_invoker'),
                 false
               ) AS invoker
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relkind = 'v'
      ) v
    )
  );
$$;


ALTER FUNCTION "public"."catalogo_para_auditoria"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."catalogo_para_auditoria"() IS 'Catalogo para auditoria: columns, functions (sin las de extensiones), triggers, seguridad (RLS por tabla) y vistas (security_invoker). Lo leen check-dead-function-refs.cjs y check-rls-drift.mjs. Leer las migraciones no es leer la base.';


SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."cost_variance_snapshots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "period_start" "date" NOT NULL,
    "period_end" "date" NOT NULL,
    "ot_count" integer DEFAULT 0 NOT NULL,
    "total_revenue" numeric(16,2) DEFAULT 0 NOT NULL,
    "total_estimated" numeric(16,2) DEFAULT 0 NOT NULL,
    "total_actual" numeric(16,2) DEFAULT 0 NOT NULL,
    "variance_pct" numeric(6,2),
    "computed_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."cost_variance_snapshots" OWNER TO "postgres";


COMMENT ON TABLE "public"."cost_variance_snapshots" IS 'Una fila por período (mes calendario): cuánto costo estimaron las OT completadas en ese
   mes contra cuánto costaron de verdad, sumado desde ot_cost_summary. Alimenta el panel de
   "desvío real" en /analitica/calibracion, al lado del banco de pruebas manual.';



CREATE OR REPLACE FUNCTION "public"."compute_cost_variance_snapshot"("p_start" "date", "p_end" "date") RETURNS "public"."cost_variance_snapshots"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_row public.cost_variance_snapshots;
BEGIN
  WITH periodo AS (
    SELECT cs.*
    FROM public.ot_cost_summary cs
    JOIN public.ots o ON o.id = cs.ot_id
    WHERE o.status = 'completed'
      AND o.completed_at::date BETWEEN p_start AND p_end
  )
  INSERT INTO public.cost_variance_snapshots
    (period_start, period_end, ot_count, total_revenue, total_estimated, total_actual, variance_pct, computed_at)
  SELECT
    p_start, p_end,
    COUNT(*),
    COALESCE(SUM(revenue), 0),
    COALESCE(SUM(estimated_cost), 0),
    COALESCE(SUM(actual_cost), 0),
    CASE WHEN COALESCE(SUM(estimated_cost), 0) > 0
      THEN ROUND(((SUM(actual_cost) - SUM(estimated_cost)) / SUM(estimated_cost)) * 100, 2)
      ELSE NULL
    END,
    now()
  FROM periodo
  ON CONFLICT (period_start, period_end) DO UPDATE SET
    ot_count = EXCLUDED.ot_count,
    total_revenue = EXCLUDED.total_revenue,
    total_estimated = EXCLUDED.total_estimated,
    total_actual = EXCLUDED.total_actual,
    variance_pct = EXCLUDED.variance_pct,
    computed_at = EXCLUDED.computed_at
  RETURNING * INTO v_row;

  RETURN v_row;
END;
$$;


ALTER FUNCTION "public"."compute_cost_variance_snapshot"("p_start" "date", "p_end" "date") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."consumir_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid" DEFAULT NULL::"uuid", "p_stage" "text" DEFAULT NULL::"text", "p_override_reason" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_lot     public.inventory_lots%ROWTYPE;
  v_item    public.inventory_items%ROWTYPE;
  v_ot      public.ots%ROWTYPE;
  v_req     public.certification_requirements%ROWTYPE;
  v_vence   DATE;
  v_dias    INTEGER;
  v_desvio  BOOLEAN := false;
  v_propia  NUMERIC := 0;
  v_ajena   NUMERIC := 0;
  v_libre   NUMERIC;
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

  SELECT COALESCE(SUM(quantity) FILTER (WHERE ot_id = p_ot_id), 0),
         COALESCE(SUM(quantity) FILTER (WHERE ot_id <> p_ot_id), 0)
    INTO v_propia, v_ajena
    FROM inventory_reservations
   WHERE lot_id = p_lot_id AND status = 'activa' AND expires_at > now();

  v_libre := COALESCE(v_lot.quantity_available, 0) - v_ajena;
  IF p_quantity > v_libre THEN
    RAISE EXCEPTION
      'Del lote % hay % % sin comprometer: el resto está reservado para otra orden.',
      v_lot.lot_number, trim_scale(round(GREATEST(v_libre, 0), 2)), v_unidad;
  END IF;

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

  -- Este INSERT es el que cuesta la OT (trg_cost_ot_material_movement).
  INSERT INTO inventory_stock_transactions (
    item_id, lot_id, tx_type, quantity, unit_cost,
    work_order_id, reference_code, notes, created_by,
    authorized_deviation, deviation_reason
  ) VALUES (
    v_lot.item_id, p_lot_id, 'consumption', p_quantity, COALESCE(v_lot.unit_cost, 0),
    p_ot_id, v_lot.lot_number, COALESCE(p_stage, 'consumo'), p_by,
    v_desvio, CASE WHEN v_desvio THEN btrim(p_override_reason) END
  )
  RETURNING id INTO v_tx_id;

  IF v_propia > 0 THEN
    IF p_quantity >= v_propia THEN
      UPDATE inventory_reservations
         SET status = 'consumida', released_at = now()
       WHERE ot_id = p_ot_id AND lot_id = p_lot_id AND status = 'activa';
    ELSE
      UPDATE inventory_reservations
         SET quantity = quantity - p_quantity
       WHERE ot_id = p_ot_id AND lot_id = p_lot_id AND status = 'activa';
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'tx_id', v_tx_id,
    'lot_number', v_lot.lot_number, 'material', v_item.name, 'ot_number', v_ot.ot_number,
    'quantity', p_quantity, 'unit', v_unidad, 'unit_cost', COALESCE(v_lot.unit_cost, 0),
    'remaining', COALESCE(v_lot.quantity_available, 0) - p_quantity,
    'reserved_before', v_propia, 'cert_expires', v_lot.certification_expires_on, 'override', v_desvio
  );
END;
$$;


ALTER FUNCTION "public"."consumir_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid", "p_stage" "text", "p_override_reason" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."consumir_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid", "p_stage" "text", "p_override_reason" "text") IS 'Consume un lote contra una OT: verifica retención, saldo y certificado vigente, y deja la traza. Las tres juntas a propósito — separarlas permitiría un consumo sin verificar.';



CREATE OR REPLACE FUNCTION "public"."convert_vb_to_ot"("p_vb_id" "uuid") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $_$
DECLARE
  v_vb        public.vistos_buenos%ROWTYPE;
  v_ot_id     UUID;
  v_ot_number TEXT;
  v_line      JSONB;
  v_sort      INTEGER := 0;
  v_product   public.ot_product_type;
  v_substrate public.ot_substrate_type;
  v_c_front   public.ot_color_mode;
  v_c_back    public.ot_color_mode;
  v_ink       TEXT;
  v_priority  INTEGER;
BEGIN
  SELECT * INTO v_vb FROM public.vistos_buenos WHERE id = p_vb_id;
  IF v_vb.id IS NULL THEN
    RAISE EXCEPTION 'Visto Bueno no encontrado: %', p_vb_id;
  END IF;

  IF v_vb.status = 'converted' AND v_vb.ot_id IS NOT NULL THEN
    RETURN v_vb.ot_id;
  END IF;

  IF v_vb.status IN ('rejected', 'expired') THEN
    RAISE EXCEPTION 'La cotización está % y no puede generar una orden.', v_vb.status;
  END IF;

  BEGIN
    v_product   := v_vb.product_type::public.ot_product_type;
    v_substrate := v_vb.substrate_type::public.ot_substrate_type;
    v_c_front := CASE COALESCE(TRIM(v_vb.color_front), '')
      WHEN ''  THEN NULL
      WHEN '0' THEN 'sin_impresion'
      WHEN '1' THEN '1_color'
      WHEN '2' THEN '2_color'
      WHEN '3' THEN '3_color'
      WHEN '4' THEN 'cmyk'
      WHEN '5' THEN 'cmyk_pantone'
      ELSE v_vb.color_front::public.ot_color_mode
    END;
    v_c_back := CASE COALESCE(TRIM(v_vb.color_back), '')
      WHEN ''  THEN NULL
      WHEN '0' THEN 'sin_impresion'
      WHEN '1' THEN '1_color'
      WHEN '2' THEN '2_color'
      WHEN '3' THEN '3_color'
      WHEN '4' THEN 'cmyk'
      WHEN '5' THEN 'cmyk_pantone'
      ELSE v_vb.color_back::public.ot_color_mode
    END;
  EXCEPTION WHEN invalid_text_representation THEN
    RAISE EXCEPTION
      'El Visto Bueno tiene un valor no reconocido (producto: %, sustrato: %, colores: %/%). Corrígelo antes de convertir.',
      v_vb.product_type, v_vb.substrate_type, v_vb.color_front, v_vb.color_back;
  END;

  v_ink := CASE
    WHEN v_vb.ink_coverage IS NULL THEN NULL
    WHEN lower(trim(v_vb.ink_coverage)) IN ('light','medium','heavy') THEN lower(trim(v_vb.ink_coverage))
    WHEN v_vb.ink_coverage ~ '^[0-9]+' THEN
      CASE
        WHEN (regexp_replace(v_vb.ink_coverage, '[^0-9].*$', ''))::int <= 30 THEN 'light'
        WHEN (regexp_replace(v_vb.ink_coverage, '[^0-9].*$', ''))::int >= 70 THEN 'heavy'
        ELSE 'medium'
      END
    ELSE NULL
  END;

  v_priority := CASE COALESCE(v_vb.priority_level, 'normal')
    WHEN 'baja'    THEN 2
    WHEN 'normal'  THEN 5
    WHEN 'alta'    THEN 8
    WHEN 'urgente' THEN 10
    ELSE 5
  END;

  v_ot_number := public.generate_ot_number();

  INSERT INTO public.ots (
    ot_number, client_id, client_name, salesman_id, vb_id,
    product_name, product_type, priority, priority_level, quantity, description,
    width_cm, height_cm, substrate_type, grammage_gsm, color_front, color_back,
    ink_coverage,
    subtotal, margin_pct, total_price, unit_price, status, notes,
    deadline, assigned_machine_id,
    calc_sheets, calc_substrate_kg, calc_ink_kg, calc_plates, calc_print_hours, calc_finish_hours,
    finish_troquelado, finish_plegado, finish_pegado, finish_laminado, finish_barniz,
    finish_relieve, finish_perforado, finish_hot_stamping, finish_uv_localizado, finish_numeracion,
    flag_ord, flag_vbp
  ) VALUES (
    v_ot_number, v_vb.client_id, v_vb.client_name, v_vb.salesman_id, v_vb.id,
    v_vb.product_name, v_product, v_priority, COALESCE(v_vb.priority_level, 'normal')::public.ot_priority_level, v_vb.quantity,
    COALESCE(v_vb.notes, v_vb.product_name),
    v_vb.width_cm, v_vb.height_cm, v_substrate, v_vb.grammage_gsm,
    v_c_front, v_c_back,
    v_ink,
    v_vb.subtotal_cost, v_vb.margin_pct, v_vb.total_price, v_vb.unit_price,
    'pre_press', v_vb.notes,
    v_vb.deadline,
    v_vb.press_id,
    v_vb.calc_sheets, v_vb.calc_substrate_kg, v_vb.calc_ink_kg, v_vb.calc_plates, v_vb.calc_print_hours, v_vb.calc_finish_hours,
    COALESCE((v_vb.finishes->>'finish_troquelado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_plegado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_pegado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_laminado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_barniz')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_relieve')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_perforado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_hot_stamping')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_uv_localizado')::boolean, FALSE),
    COALESCE((v_vb.finishes->>'finish_numeracion')::boolean, FALSE),
    TRUE, FALSE
  )
  RETURNING id INTO v_ot_id;

  -- Las líneas cotizadas, en las DOS tablas que las necesitan: ot_cost_lines
  -- (el ledger que ya alimentaba Analítica) Y ot_operations (la que de
  -- verdad lee la compuerta "operaciones revisadas" y de la que depende
  -- replace_ot_operations() para recalcular el precio si Pre-Prensa las
  -- ajusta). Antes sólo se llenaba la primera -- la OT llegaba a Pre-Prensa
  -- con cero operaciones reales pase lo que pase.
  IF v_vb.estimate_lines IS NOT NULL THEN
    FOR v_line IN SELECT * FROM jsonb_array_elements(v_vb.estimate_lines) LOOP
      INSERT INTO public.ot_cost_lines (ot_id, kind, category, source, description, quantity, unit, unit_cost)
      VALUES (
        v_ot_id, 'estimate',
        (CASE WHEN v_line->>'category' IN ('material','labor','machine','finishing','outsourced','overhead','other')
              THEN v_line->>'category' ELSE 'other' END)::public.cost_line_category,
        'vb',
        COALESCE(v_line->>'description', 'Línea de costo'),
        COALESCE((v_line->>'quantity')::numeric, 0),
        COALESCE(v_line->>'unit', 'unit'),
        COALESCE((v_line->>'unit_cost')::numeric, 0)
      );

      INSERT INTO public.ot_operations (ot_id, category, name, unit, quantity, unit_cost, sort_order)
      VALUES (
        v_ot_id,
        (CASE WHEN v_line->>'category' IN ('materiales','impresion','terminaciones','tercerizado','otros')
              THEN v_line->>'category' ELSE 'otros' END)::public.ot_operation_category,
        COALESCE(v_line->>'description', 'Línea de costo'),
        COALESCE(v_line->>'unit', 'unit'),
        COALESCE((v_line->>'quantity')::numeric, 0),
        COALESCE((v_line->>'unit_cost')::numeric, 0),
        v_sort
      );
      v_sort := v_sort + 1;
    END LOOP;
  END IF;

  UPDATE public.vistos_buenos
     SET status = 'converted', ot_id = v_ot_id, updated_at = now()
   WHERE id = p_vb_id;

  RETURN v_ot_id;
END;
$_$;


ALTER FUNCTION "public"."convert_vb_to_ot"("p_vb_id" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."convert_vb_to_ot"("p_vb_id" "uuid") IS 'Convierte un VB firmado en OT. La OT nace en pre_press con flag_ord, priority (numérica) y
   los seis calc_* ya resueltos -- ya no depende de que alguien abra el asistente y apriete
   Recalcular para que existan. Las líneas cotizadas se copian a ot_cost_lines (ledger) Y a
   ot_operations (de la que dependen la compuerta de Pre-Prensa y el precio de la OT).';



CREATE OR REPLACE FUNCTION "public"."cost_ot_material_movement"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_item   public.inventory_items%ROWTYPE;
  v_lot    public.inventory_lots%ROWTYPE;
  v_cost   NUMERIC;
  v_return BOOLEAN;
BEGIN
  -- Re-derivar, no parchar: la línea es función del movimiento.
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    DELETE FROM public.ot_cost_lines WHERE ref_type = 'inventory_tx' AND ref_id = OLD.id;
  END IF;
  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;

  IF NEW.work_order_id IS NULL OR NEW.tx_type NOT IN ('consumption', 'return_to_stock') THEN
    RETURN NEW;
  END IF;

  SELECT * INTO v_item FROM public.inventory_items WHERE id = NEW.item_id;
  SELECT * INTO v_lot  FROM public.inventory_lots  WHERE id = NEW.lot_id;
  -- El lote manda: es lo que efectivamente se pagó por ESE material.
  v_cost   := COALESCE(NULLIF(v_lot.unit_cost, 0), NULLIF(NEW.unit_cost, 0), 0);
  v_return := NEW.tx_type = 'return_to_stock';

  INSERT INTO public.ot_cost_lines (
    ot_id, kind, category, source, description, quantity, unit, unit_cost,
    ref_type, ref_id, occurred_at, recorded_by, notes
  ) VALUES (
    NEW.work_order_id, 'actual', 'material',
    CASE WHEN v_return THEN 'devolucion' ELSE 'consumo' END,
    CASE WHEN v_return THEN 'Devolución a bodega — ' ELSE '' END
      || COALESCE(v_item.name, 'Material') || COALESCE(' · lote ' || v_lot.lot_number, ''),
    CASE WHEN v_return THEN -NEW.quantity ELSE NEW.quantity END,
    COALESCE(v_item.unit, 'unit'), v_cost,
    'inventory_tx', NEW.id, NEW.created_at, NEW.created_by,
    CASE WHEN v_cost = 0
      THEN 'Sin costo: el lote no tiene precio. Se corrige al conciliar la factura de su OC.'
      ELSE NULLIF(NEW.notes, '') END
  );
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."cost_ot_material_movement"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."cost_ot_material_movement"() IS 'Único escritor de material real en ot_cost_lines: cada consumo (o devolución) contra una OT, al costo de su lote. Migración 20261110120000.';



CREATE OR REPLACE FUNCTION "public"."cron_status"() RETURNS TABLE("job_name" "text", "extension_installed" boolean, "job_scheduled" boolean, "schedule" "text")
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_ext BOOLEAN;
BEGIN
  v_ext := EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron');

  RETURN QUERY
  SELECT
    j.name,
    v_ext,
    v_ext AND EXISTS (SELECT 1 FROM cron.job c WHERE c.jobname = j.name),
    CASE WHEN v_ext THEN (SELECT c.schedule FROM cron.job c WHERE c.jobname = j.name) END
  FROM (VALUES ('cost_variance_monthly_close'), ('inventory_reconciliation_daily')) AS j(name);
END;
$$;


ALTER FUNCTION "public"."cron_status"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."cron_status"() IS 'Diagnóstico manual: por cada trabajo agendado, si pg_cron está instalado y si el agendado realmente prendió. Ver docs/spec — pg_cron no está garantizado en todos los planes de Supabase.';



CREATE OR REPLACE FUNCTION "public"."devolver_salida_papel"("p_tx_ids" "uuid"[], "p_by" "uuid" DEFAULT NULL::"uuid") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_n INTEGER;
BEGIN
  INSERT INTO inventory_stock_transactions
    (item_id, lot_id, tx_type, quantity, unit_cost, work_order_id, reference_code, notes, created_by)
  SELECT item_id, lot_id, 'return_to_stock', quantity, unit_cost, work_order_id, reference_code,
         'La OT no avanzó: el papel vuelve a bodega', p_by
    FROM inventory_stock_transactions
   WHERE id = ANY(p_tx_ids) AND tx_type = 'consumption';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$$;


ALTER FUNCTION "public"."devolver_salida_papel"("p_tx_ids" "uuid"[], "p_by" "uuid") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."purchases" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "supplier" character varying(255) NOT NULL,
    "purchase_date" "date" NOT NULL,
    "certification_details" "text",
    "total_cost" numeric(10,2) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    "updated_at" timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    "supplier_rut" "text",
    "supplier_giro" "text",
    "oc_number" "text",
    "ot_id" "uuid",
    "status" "public"."oc_status" DEFAULT 'draft'::"public"."oc_status" NOT NULL,
    "expected_date" "date",
    "notes" "text",
    "issued_by" "uuid",
    "issued_at" timestamp with time zone,
    "voided_by" "uuid",
    "voided_at" timestamp with time zone,
    "voided_reason" "text",
    "supplier_override_by" "uuid",
    "supplier_override_reason" "text"
);


ALTER TABLE "public"."purchases" OWNER TO "postgres";


COMMENT ON COLUMN "public"."purchases"."supplier_rut" IS 'Supplier RUT — FSSC supplier identification / Chilean factura (DTE).';



COMMENT ON COLUMN "public"."purchases"."ot_id" IS 'OT this OC buys materials for (NULL = stock purchase, not charged to an OT).';



COMMENT ON COLUMN "public"."purchases"."supplier_override_reason" IS 'Si esta OC se emitió pese a un proveedor bloqueado, por qué se autorizó. NULL en el caso normal.';



CREATE OR REPLACE FUNCTION "public"."emitir_oc"("p_purchase_id" "uuid", "p_issued_by" "uuid", "p_supplier_override_reason" "text" DEFAULT NULL::"text") RETURNS "public"."purchases"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_oc              public.purchases%ROWTYPE;
  v_lineas          INTEGER;
  v_supplier_status TEXT;
  v_supplier_reason TEXT;
BEGIN
  SELECT * INTO v_oc FROM purchases WHERE id = p_purchase_id FOR UPDATE;
  IF v_oc.id IS NULL THEN
    RAISE EXCEPTION 'OC no encontrada.';
  END IF;
  IF v_oc.status <> 'draft' THEN
    RAISE EXCEPTION 'La OC % ya fue emitida y no se puede emitir de nuevo.',
      COALESCE(v_oc.oc_number, v_oc.id::text);
  END IF;

  -- Una OC sin líneas no compromete nada y no debería gastar un correlativo.
  SELECT count(*) INTO v_lineas FROM purchase_items WHERE purchase_id = p_purchase_id;
  IF v_lineas = 0 THEN
    RAISE EXCEPTION 'La OC no tiene líneas: no hay nada que pedir.';
  END IF;

  -- El proveedor bloqueado no impide el borrador, impide comprometer plata:
  -- se verifica acá, en el único punto donde eso pasa.
  SELECT status, status_reason INTO v_supplier_status, v_supplier_reason
    FROM public.supplier_profiles
   WHERE supplier_name = v_oc.supplier;

  IF v_supplier_status = 'blocked'
     AND COALESCE(btrim(p_supplier_override_reason), '') = '' THEN
    RAISE EXCEPTION
      'El proveedor % está bloqueado%: no se puede emitir sin autorización.',
      v_oc.supplier,
      CASE WHEN COALESCE(btrim(v_supplier_reason), '') <> ''
           THEN ' (' || v_supplier_reason || ')' ELSE '' END;
  END IF;

  -- El número lo asigna la base dentro de la transacción. Si lo calculara la
  -- aplicación, dos pestañas abiertas emitirían el mismo.
  UPDATE purchases
     SET oc_number  = 'OC-' || lpad(nextval('public.oc_number_seq')::text, 5, '0'),
         status     = 'sent',
         issued_by  = p_issued_by,
         issued_at  = now(),
         supplier_override_by     = CASE WHEN v_supplier_status = 'blocked' THEN p_issued_by END,
         supplier_override_reason = CASE WHEN v_supplier_status = 'blocked'
                                          THEN btrim(p_supplier_override_reason) END,
         updated_at = now()
   WHERE id = p_purchase_id
   RETURNING * INTO v_oc;

  RETURN v_oc;
END;
$$;


ALTER FUNCTION "public"."emitir_oc"("p_purchase_id" "uuid", "p_issued_by" "uuid", "p_supplier_override_reason" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."emitir_oc"("p_purchase_id" "uuid", "p_issued_by" "uuid", "p_supplier_override_reason" "text") IS 'Emite una OC: le asigna el correlativo, la firma y la cierra a edición. Bloquea si el proveedor está bloqueado, salvo autorización nominal. Un borrador no gasta número.';



CREATE OR REPLACE FUNCTION "public"."emitir_papel"("p_ot_id" "uuid", "p_lines" "jsonb", "p_by" "uuid" DEFAULT NULL::"uuid", "p_stage" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_line JSONB;
  v_out  JSONB := '[]'::jsonb;
BEGIN
  IF jsonb_typeof(p_lines) <> 'array' OR jsonb_array_length(p_lines) = 0 THEN
    RAISE EXCEPTION 'Falta el papel que sale: al menos un lote.';
  END IF;
  FOR v_line IN SELECT * FROM jsonb_array_elements(p_lines) LOOP
    v_out := v_out || jsonb_build_array(public.consumir_lote(
      (v_line->>'lot_id')::uuid,
      p_ot_id,
      (v_line->>'quantity')::numeric,
      p_by,
      COALESCE(p_stage, 'salida de papel'),
      NULLIF(btrim(COALESCE(v_line->>'override_reason', '')), '')
    ));
  END LOOP;
  RETURN v_out;
END;
$$;


ALTER FUNCTION "public"."emitir_papel"("p_ot_id" "uuid", "p_lines" "jsonb", "p_by" "uuid", "p_stage" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."enforce_hr_data_retention"("p_dry_run" boolean DEFAULT true, "p_reference_time" timestamp with time zone DEFAULT "now"()) RETURNS TABLE("table_name" "text", "action" "text", "affected_rows" bigint)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_policy RECORD;
  v_affected BIGINT;
BEGIN
  FOR v_policy IN
    SELECT table_name, retention_days, enforcement_action
    FROM public.hr_data_retention_policies
    WHERE is_active = true
    ORDER BY table_name
  LOOP
    v_affected := 0;

    IF v_policy.table_name = 'hr_compliance_access_logs' AND v_policy.enforcement_action = 'delete' THEN
      IF p_dry_run THEN
        SELECT COUNT(*)
        INTO v_affected
        FROM public.hr_compliance_access_logs
        WHERE accessed_at < (p_reference_time - make_interval(days => v_policy.retention_days));
      ELSE
        DELETE FROM public.hr_compliance_access_logs
        WHERE accessed_at < (p_reference_time - make_interval(days => v_policy.retention_days));
        GET DIAGNOSTICS v_affected = ROW_COUNT;
      END IF;

    ELSIF v_policy.table_name = 'hr_sensitive_audit_log' AND v_policy.enforcement_action = 'redact' THEN
      IF p_dry_run THEN
        SELECT COUNT(*)
        INTO v_affected
        FROM public.hr_sensitive_audit_log
        WHERE changed_at < (p_reference_time - make_interval(days => v_policy.retention_days))
          AND (old_data IS NOT NULL OR new_data IS NOT NULL);
      ELSE
        UPDATE public.hr_sensitive_audit_log
        SET old_data = NULL,
            new_data = NULL,
            changed_fields = ARRAY[]::TEXT[]
        WHERE changed_at < (p_reference_time - make_interval(days => v_policy.retention_days))
          AND (old_data IS NOT NULL OR new_data IS NOT NULL);
        GET DIAGNOSTICS v_affected = ROW_COUNT;
      END IF;

    ELSIF v_policy.table_name = 'hr_documents' AND v_policy.enforcement_action = 'archive' THEN
      IF p_dry_run THEN
        SELECT COUNT(*)
        INTO v_affected
        FROM public.hr_documents
        WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days))
          AND status <> 'archived'::public.hr_document_status;
      ELSE
        UPDATE public.hr_documents
        SET status = 'archived'::public.hr_document_status,
            updated_at = now()
        WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days))
          AND status <> 'archived'::public.hr_document_status;
        GET DIAGNOSTICS v_affected = ROW_COUNT;
      END IF;

    ELSIF v_policy.table_name = 'employment_contracts' THEN
      SELECT COUNT(*)
      INTO v_affected
      FROM public.employment_contracts
      WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days));

    ELSIF v_policy.table_name = 'compensation_rates' THEN
      SELECT COUNT(*)
      INTO v_affected
      FROM public.compensation_rates
      WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days));

    ELSIF v_policy.table_name = 'leave_requests' THEN
      SELECT COUNT(*)
      INTO v_affected
      FROM public.leave_requests
      WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days));

    ELSIF v_policy.table_name = 'employee_incentives' THEN
      SELECT COUNT(*)
      INTO v_affected
      FROM public.employee_incentives
      WHERE created_at < (p_reference_time - make_interval(days => v_policy.retention_days));

    ELSE
      v_affected := 0;
    END IF;

    RETURN QUERY SELECT v_policy.table_name, v_policy.enforcement_action, v_affected;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."enforce_hr_data_retention"("p_dry_run" boolean, "p_reference_time" timestamp with time zone) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."ensure_leave_balances_for_employee"("p_employee_id" "uuid", "p_year" integer DEFAULT (EXTRACT(year FROM CURRENT_DATE))::integer) RETURNS integer
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_inserted INTEGER := 0;
BEGIN
  INSERT INTO public.leave_balances (
    employee_id,
    leave_type,
    balance_year,
    balance_hours,
    accrual_rate_per_month,
    max_balance_hours,
    as_of,
    notes
  )
  SELECT
    p_employee_id,
    policy.leave_type,
    p_year,
    policy.initial_balance_hours,
    policy.accrual_rate_per_month,
    policy.max_balance_hours,
    make_date(p_year, 1, 1),
    'Initialized from leave policy'
  FROM public.leave_policies policy
  WHERE policy.is_active
    AND NOT EXISTS (
      SELECT 1
      FROM public.leave_balances lb
      WHERE lb.employee_id = p_employee_id
        AND lb.leave_type = policy.leave_type
        AND lb.balance_year = p_year
    );

  GET DIAGNOSTICS v_inserted = ROW_COUNT;
  RETURN v_inserted;
END;
$$;


ALTER FUNCTION "public"."ensure_leave_balances_for_employee"("p_employee_id" "uuid", "p_year" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."estimate_ot_hours"("p_ot_id" "uuid", "p_machine_type" "text" DEFAULT NULL::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_ot              RECORD;
  v_machine_type    TEXT;
  v_steps           TEXT[];

  -- Tier-1 constants
  v_base_sph        NUMERIC := 3000;   -- sheets per hour for offset (default)
  v_setup_h         NUMERIC := 0.5;
  v_color_mult      NUMERIC := 1.0;
  v_finish_h        NUMERIC := 0.0;
  v_tier1           NUMERIC;

  -- Tier-2 historical
  v_hist_avg        NUMERIC;
  v_hist_count      INTEGER;
  v_tier2           NUMERIC;
  v_confidence      TEXT;
  v_final           NUMERIC;
BEGIN
  -- Fetch OT spec
  SELECT quantity, color_front, color_back, calc_sheets, calc_print_hours, calc_finish_hours,
         finish_troquelado, finish_plegado, finish_pegado, finish_laminado,
         finish_barniz, finish_relieve, finish_perforado, finish_hot_stamping,
         finish_uv_localizado, finish_numeracion
    INTO v_ot
    FROM public.ots
   WHERE id = p_ot_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', 'OT not found');
  END IF;

  -- Determine machine type
  v_machine_type := COALESCE(p_machine_type, 'offset_printer');

  -- ── Tier-1: rule-based ───────────────────────────────────
  -- Machine speed constants (sheets/hour)
  v_base_sph := CASE v_machine_type
    WHEN 'offset_printer'  THEN 5000
    WHEN 'digital_printer' THEN 1200
    WHEN 'die_cutter'      THEN 3000
    WHEN 'guillotine'      THEN 4000
    WHEN 'manual_workshop' THEN 500
    ELSE 2000
  END;

  -- Color complexity multiplier
  v_color_mult := CASE
    WHEN v_ot.color_front = 'cmyk_pantone' THEN 1.4
    WHEN v_ot.color_front = 'cmyk'         THEN 1.0
    WHEN v_ot.color_front = '3_color'      THEN 0.85
    WHEN v_ot.color_front = '2_color'      THEN 0.70
    WHEN v_ot.color_front = '1_color'      THEN 0.55
    ELSE 0.4
  END;

  -- Setup time (add extra for pantone inks)
  v_setup_h := 0.5 + CASE WHEN v_ot.color_front = 'cmyk_pantone' THEN 0.25 ELSE 0 END;

  -- Finishing hours
  v_finish_h :=
    CASE WHEN v_ot.finish_troquelado    THEN 0.5 ELSE 0 END +
    CASE WHEN v_ot.finish_plegado       THEN 0.3 ELSE 0 END +
    CASE WHEN v_ot.finish_pegado        THEN 0.4 ELSE 0 END +
    CASE WHEN v_ot.finish_laminado      THEN 0.3 ELSE 0 END +
    CASE WHEN v_ot.finish_barniz        THEN 0.2 ELSE 0 END +
    CASE WHEN v_ot.finish_relieve       THEN 0.4 ELSE 0 END +
    CASE WHEN v_ot.finish_perforado     THEN 0.3 ELSE 0 END +
    CASE WHEN v_ot.finish_hot_stamping  THEN 0.5 ELSE 0 END +
    CASE WHEN v_ot.finish_uv_localizado THEN 0.3 ELSE 0 END +
    CASE WHEN v_ot.finish_numeracion    THEN 0.4 ELSE 0 END;

  -- Use existing calc_print_hours if set, else derive from sheets
  v_tier1 := COALESCE(
    v_ot.calc_print_hours,
    ROUND(
      v_setup_h
      + (COALESCE(v_ot.calc_sheets, CEIL(v_ot.quantity::NUMERIC / 8)) / v_base_sph) * v_color_mult
      + COALESCE(v_ot.calc_finish_hours, v_finish_h),
      2
    )
  );

  -- ── Tier-2: historical calibration ──────────────────────
  -- Las etapas del tablero que hace este tipo de máquina (production-route.ts,
  -- PLAN_STEPS). Un tipo sin etapa propia no tiene historial: queda en Tier 1.
  v_steps := CASE v_machine_type
    WHEN 'offset_printer'  THEN ARRAY['offset_printing']
    WHEN 'digital_printer' THEN ARRAY['digital_printing']
    WHEN 'guillotine'      THEN ARRAY['guillotine_first_cut', 'guillotine_final_cut']
    WHEN 'die_cutter'      THEN ARRAY['die_cutting']
    WHEN 'laminator'       THEN ARRAY['die_cutting']
    WHEN 'manual_workshop' THEN ARRAY['workshop', 'workshop_revision']
    WHEN 'folder'          THEN ARRAY['workshop']
    ELSE ARRAY[]::TEXT[]
  END;

  -- Past jobs with the same stage + color mode + similar quantity, from the
  -- hours the shop actually declared when closing the stage.
  SELECT
    ROUND(AVG(h.hours), 2),
    COUNT(*)
  INTO v_hist_avg, v_hist_count
  FROM (
    SELECT r.ot_id, r.workflow_step, SUM(r.hours) AS hours
    FROM public.ot_stage_reports r
    JOIN public.ots o ON o.id = r.ot_id
    WHERE r.hours > 0
      AND r.workflow_step::TEXT = ANY (v_steps)
      AND r.ot_id <> p_ot_id
      AND o.color_front  = v_ot.color_front
      AND o.quantity BETWEEN v_ot.quantity * 0.7 AND v_ot.quantity * 1.3
    GROUP BY r.ot_id, r.workflow_step
  ) h;

  v_confidence := CASE
    WHEN v_hist_count >= 20 THEN 'high'
    WHEN v_hist_count >=  5 THEN 'medium'
    ELSE 'low'
  END;

  -- Blend Tier-1 + Tier-2 based on confidence
  v_tier2 := v_hist_avg;
  v_final := CASE
    WHEN v_hist_count >= 20 THEN ROUND(v_tier1 * 0.3 + v_hist_avg * 0.7, 2)
    WHEN v_hist_count >=  5 THEN ROUND(v_tier1 * 0.6 + v_hist_avg * 0.4, 2)
    ELSE v_tier1
  END;

  RETURN jsonb_build_object(
    'estimated_hours', v_final,
    'tier1_hours',     v_tier1,
    'tier2_hours',     v_tier2,
    'sample_count',    v_hist_count,
    'confidence',      v_confidence
  );
END;
$$;


ALTER FUNCTION "public"."estimate_ot_hours"("p_ot_id" "uuid", "p_machine_type" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."estimate_ot_hours"("p_ot_id" "uuid", "p_machine_type" "text") IS 'Tier-1 rule-based + Tier-2 historical estimate for production hours.
   Returns estimated_hours, tier1_hours, tier2_hours, confidence (low/medium/high).';



CREATE OR REPLACE FUNCTION "public"."fragment_inherits_route"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
BEGIN
  IF NEW.route_steps IS NULL AND NEW.ot_number LIKE '%-%' THEN
    SELECT route_steps INTO NEW.route_steps
      FROM public.ots
     WHERE ot_number = split_part(NEW.ot_number, '-', 1)
     LIMIT 1;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."fragment_inherits_route"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."generar_numero_lote"() RETURNS "text"
    LANGUAGE "sql"
    AS $$
  -- L-2608-0001 · legible en una etiqueta, ordenable, y sin colisión posible
  -- porque el correlativo lo da la secuencia y no el reloj.
  SELECT 'L-' || to_char(now(), 'YYMM') || '-' ||
         lpad(nextval('public.lote_seq')::text, 4, '0');
$$;


ALTER FUNCTION "public"."generar_numero_lote"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."generar_numero_lote"() IS 'El número que va impreso en la etiqueta del pallet. Uno solo para todo el taller.';



CREATE OR REPLACE FUNCTION "public"."generate_ot_number"() RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $_$
DECLARE
  v_next BIGINT;
BEGIN
  SELECT COALESCE(MAX(
    CASE
      WHEN ot_number ~ '^[0-9]+$'    THEN ot_number::bigint
      WHEN ot_number ~ '^OT-[0-9]+$' THEN substring(ot_number from 4)::bigint
    END
  ), 40500) + 1
    INTO v_next
  FROM public.ots;
  RETURN v_next::text;
END;
$_$;


ALTER FUNCTION "public"."generate_ot_number"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."generate_ot_number"() IS 'Next plant correlative OT number, bare digits (e.g. 40502). Single source — wizard endpoint and convert_vb_to_ot().';



CREATE TABLE IF NOT EXISTS "public"."compensation_rates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "effective_from" "date" NOT NULL,
    "effective_to" "date",
    "hourly_rate" numeric(12,2) DEFAULT 0 NOT NULL,
    "currency_code" "text" DEFAULT 'CLP'::"text" NOT NULL,
    "overtime_multiplier_50" numeric(5,2) DEFAULT 1.50 NOT NULL,
    "overtime_multiplier_100" numeric(5,2) DEFAULT 2.00 NOT NULL,
    "night_shift_multiplier" numeric(5,2) DEFAULT 1.00 NOT NULL,
    "weekend_multiplier" numeric(5,2) DEFAULT 1.00 NOT NULL,
    "incentive_eligibility" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "compensation_effective_dates_valid" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from"))),
    CONSTRAINT "compensation_multipliers_valid" CHECK ((("overtime_multiplier_50" >= (1)::numeric) AND ("overtime_multiplier_100" >= (1)::numeric) AND ("night_shift_multiplier" >= (0)::numeric) AND ("weekend_multiplier" >= (0)::numeric)))
);


ALTER TABLE "public"."compensation_rates" OWNER TO "postgres";


COMMENT ON COLUMN "public"."compensation_rates"."hourly_rate" IS 'Pesos chilenos por hora, entero. Los decimales se conservan en los cálculos, no en el almacenamiento.';



COMMENT ON COLUMN "public"."compensation_rates"."currency_code" IS 'Siempre CLP. La app opera en una sola moneda: mezclar unidades aquí desalinea el costeo real de OT contra el catálogo (auditoría 2026-07).';



CREATE OR REPLACE FUNCTION "public"."get_compensation_at_date"("p_employee_id" "uuid", "p_date" "date" DEFAULT CURRENT_DATE) RETURNS "public"."compensation_rates"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT *
  FROM public.compensation_rates
  WHERE employee_id = p_employee_id
    AND effective_from <= p_date
    AND (effective_to IS NULL OR effective_to >= p_date)
  ORDER BY effective_from DESC
  LIMIT 1;
$$;


ALTER FUNCTION "public"."get_compensation_at_date"("p_employee_id" "uuid", "p_date" "date") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_compensation_at_date"("p_employee_id" "uuid", "p_date" "date") IS 'Returns the active compensation rate for an employee at a specific date. Returns NULL if no rate exists.';



CREATE OR REPLACE FUNCTION "public"."get_compensation_history"("p_employee_id" "uuid") RETURNS TABLE("effective_from" "date", "effective_to" "date", "hourly_rate" numeric, "overtime_multiplier_50" numeric, "overtime_multiplier_100" numeric, "currency_code" "text", "rate_change_amount" numeric, "rate_change_percent" numeric, "days_active" integer, "notes" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT 
    cr.effective_from,
    cr.effective_to,
    cr.hourly_rate,
    cr.overtime_multiplier_50,
    cr.overtime_multiplier_100,
    cr.currency_code,
    cr.hourly_rate - LAG(cr.hourly_rate) OVER (ORDER BY cr.effective_from) as rate_change_amount,
    CASE 
      WHEN LAG(cr.hourly_rate) OVER (ORDER BY cr.effective_from) > 0
      THEN ROUND(
        ((cr.hourly_rate - LAG(cr.hourly_rate) OVER (ORDER BY cr.effective_from)) 
         / LAG(cr.hourly_rate) OVER (ORDER BY cr.effective_from) * 100)::numeric, 
        2
      )
      ELSE NULL
    END as rate_change_percent,
    CASE 
      WHEN cr.effective_to IS NOT NULL 
      THEN (cr.effective_to - cr.effective_from)
      ELSE (CURRENT_DATE - cr.effective_from)
    END as days_active,
    NULL::text as notes
  FROM public.compensation_rates cr
  WHERE cr.employee_id = p_employee_id
  ORDER BY cr.effective_from DESC;
$$;


ALTER FUNCTION "public"."get_compensation_history"("p_employee_id" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_compensation_history"("p_employee_id" "uuid") IS 'Returns full compensation history with rate changes and duration. Useful for audit trails and salary reviews.';



CREATE TABLE IF NOT EXISTS "public"."employment_contracts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "contract_type" "public"."employment_contract_type" DEFAULT 'full_time'::"public"."employment_contract_type" NOT NULL,
    "start_date" "date" NOT NULL,
    "end_date" "date",
    "base_hours_per_week" numeric(5,2) DEFAULT 40 NOT NULL,
    "max_hours_per_day" numeric(4,2) DEFAULT 8 NOT NULL,
    "max_hours_per_week" numeric(5,2) DEFAULT 48 NOT NULL,
    "overtime_allowed" boolean DEFAULT true NOT NULL,
    "overtime_cap_hours_per_week" numeric(5,2) DEFAULT 12 NOT NULL,
    "minimum_rest_hours" numeric(4,2) DEFAULT 12 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "employment_contract_dates_valid" CHECK ((("end_date" IS NULL) OR ("end_date" >= "start_date")))
);


ALTER TABLE "public"."employment_contracts" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_contract_at_date"("p_employee_id" "uuid", "p_date" "date" DEFAULT CURRENT_DATE) RETURNS "public"."employment_contracts"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT *
  FROM public.employment_contracts
  WHERE employee_id = p_employee_id
    AND start_date <= p_date
    AND (end_date IS NULL OR end_date >= p_date)
  ORDER BY start_date DESC
  LIMIT 1;
$$;


ALTER FUNCTION "public"."get_contract_at_date"("p_employee_id" "uuid", "p_date" "date") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_contract_at_date"("p_employee_id" "uuid", "p_date" "date") IS 'Returns the active employment contract for an employee at a specific date. Returns NULL if no contract exists.';



CREATE OR REPLACE FUNCTION "public"."get_contract_history"("p_employee_id" "uuid") RETURNS TABLE("start_date" "date", "end_date" "date", "contract_type" "public"."employment_contract_type", "base_hours_per_week" numeric, "max_hours_per_week" numeric, "overtime_allowed" boolean, "days_active" integer, "is_current" boolean)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT 
    ec.start_date,
    ec.end_date,
    ec.contract_type,
    ec.base_hours_per_week,
    ec.max_hours_per_week,
    ec.overtime_allowed,
    CASE 
      WHEN ec.end_date IS NOT NULL 
      THEN (ec.end_date - ec.start_date)
      ELSE (CURRENT_DATE - ec.start_date)
    END as days_active,
    (ec.end_date IS NULL OR ec.end_date >= CURRENT_DATE) as is_current
  FROM public.employment_contracts ec
  WHERE ec.employee_id = p_employee_id
  ORDER BY ec.start_date DESC;
$$;


ALTER FUNCTION "public"."get_contract_history"("p_employee_id" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_contract_history"("p_employee_id" "uuid") IS 'Returns employment contract history with duration and current status. Useful for workforce planning and compliance.';



CREATE OR REPLACE FUNCTION "public"."get_employee_cost_timeline"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date", "p_granularity" "text" DEFAULT 'month'::"text") RETURNS TABLE("period_start" "date", "period_end" "date", "employee_id" "uuid", "employee_name" "text", "base_hours" numeric, "ot50_hours" numeric, "ot100_hours" numeric, "night_hours" numeric, "weekend_hours" numeric, "base_pay" numeric, "ot50_pay" numeric, "ot100_pay" numeric, "night_differential" numeric, "weekend_differential" numeric, "overtime_premium" numeric, "incentive_pay" numeric, "total_labor_cost" numeric)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_interval INTERVAL;
  v_date_trunc TEXT;
  -- Mismo umbral diario que labor-attribution.ts (DEFAULTS.baseHoursPerDay) —
  -- una sola fuente de qué cuenta como jornada normal, no dos que puedan
  -- divergir.
  v_base_hours_per_day CONSTANT NUMERIC := 9;
BEGIN
  IF p_granularity = 'week' THEN
    v_date_trunc := 'week';
    v_interval := '1 week'::INTERVAL;
  ELSE
    v_date_trunc := 'month';
    v_interval := '1 month'::INTERVAL;
  END IF;

  RETURN QUERY
  WITH period_series AS (
    SELECT
      date_trunc(v_date_trunc, d)::DATE as period_start,
      (date_trunc(v_date_trunc, d) + v_interval - '1 day'::INTERVAL)::DATE as period_end
    FROM generate_series(
      date_trunc(v_date_trunc, p_start_date),
      p_end_date,
      v_interval
    ) d
  ),
  assignment_costs AS (
    SELECT
      ps.period_start,
      ps.period_end,
      wa.employee_id,
      COALESCE(SUM(wa.hours_worked), 0) as total_hours,
      COALESCE(SUM(LEAST(wa.hours_worked, v_base_hours_per_day)), 0) as base_hours,
      COALESCE(SUM(GREATEST(wa.hours_worked - v_base_hours_per_day, 0)), 0) as ot50_hours,
      0::NUMERIC as ot100_hours,
      COALESCE(SUM(CASE WHEN s.is_night_shift THEN wa.hours_worked ELSE 0 END), 0) as night_hours,
      COALESCE(SUM(CASE WHEN EXTRACT(DOW FROM wa.date) IN (0, 6) THEN wa.hours_worked ELSE 0 END), 0) as weekend_hours,
      COALESCE(SUM(LEAST(wa.hours_worked, v_base_hours_per_day) * cr.hourly_rate), 0) as base_pay,
      COALESCE(SUM(
        GREATEST(wa.hours_worked - v_base_hours_per_day, 0)
        * cr.hourly_rate * COALESCE(cr.overtime_multiplier_50, 1.5)
      ), 0) as ot50_pay,
      0::NUMERIC as ot100_pay,
      COALESCE(SUM(
        CASE WHEN s.is_night_shift
        THEN wa.hours_worked * cr.hourly_rate * COALESCE(cr.night_shift_multiplier, 0.15)
        ELSE 0 END
      ), 0) as night_differential,
      COALESCE(SUM(
        CASE WHEN EXTRACT(DOW FROM wa.date) IN (0, 6)
        THEN wa.hours_worked * cr.hourly_rate * COALESCE(cr.weekend_multiplier, 0.20)
        ELSE 0 END
      ), 0) as weekend_differential
    FROM period_series ps
    CROSS JOIN LATERAL (
      SELECT * FROM employees e WHERE e.id = p_employee_id
    ) e
    LEFT JOIN worker_assignments wa ON wa.employee_id = e.id
      AND wa.date BETWEEN ps.period_start AND ps.period_end
    LEFT JOIN employment_contracts ec ON ec.employee_id = wa.employee_id
      AND ec.start_date <= wa.date
      AND (ec.end_date IS NULL OR ec.end_date >= wa.date)
    LEFT JOIN shifts s ON s.id = wa.shift_id
    LEFT JOIN compensation_rates cr ON cr.employee_id = wa.employee_id
      AND cr.effective_from <= wa.date
      AND (cr.effective_to IS NULL OR cr.effective_to >= wa.date)
    GROUP BY ps.period_start, ps.period_end, wa.employee_id
  ),
  incentive_costs AS (
    SELECT
      ps.period_start,
      ps.period_end,
      ei.employee_id,
      COALESCE(SUM(ei.amount), 0) as total_incentives
    FROM period_series ps
    CROSS JOIN employee_incentives ei
    WHERE ei.employee_id = p_employee_id
      AND ei.awarded_date BETWEEN ps.period_start AND ps.period_end
    GROUP BY ps.period_start, ps.period_end, ei.employee_id
  )
  SELECT
    ps.period_start,
    ps.period_end,
    e.id as employee_id,
    e.full_name as employee_name,
    COALESCE(ac.base_hours, 0)::NUMERIC as base_hours,
    COALESCE(ac.ot50_hours, 0)::NUMERIC as ot50_hours,
    COALESCE(ac.ot100_hours, 0)::NUMERIC as ot100_hours,
    COALESCE(ac.night_hours, 0)::NUMERIC as night_hours,
    COALESCE(ac.weekend_hours, 0)::NUMERIC as weekend_hours,
    COALESCE(ac.base_pay, 0)::NUMERIC as base_pay,
    COALESCE(ac.ot50_pay, 0)::NUMERIC as ot50_pay,
    COALESCE(ac.ot100_pay, 0)::NUMERIC as ot100_pay,
    COALESCE(ac.night_differential, 0)::NUMERIC as night_differential,
    COALESCE(ac.weekend_differential, 0)::NUMERIC as weekend_differential,
    (COALESCE(ac.ot50_pay, 0) + COALESCE(ac.ot100_pay, 0))::NUMERIC as overtime_premium,
    COALESCE(ic.total_incentives, 0)::NUMERIC as incentive_pay,
    (
      COALESCE(ac.base_pay, 0) +
      COALESCE(ac.ot50_pay, 0) +
      COALESCE(ac.ot100_pay, 0) +
      COALESCE(ac.night_differential, 0) +
      COALESCE(ac.weekend_differential, 0) +
      COALESCE(ic.total_incentives, 0)
    )::NUMERIC as total_labor_cost
  FROM period_series ps
  CROSS JOIN employees e
  LEFT JOIN assignment_costs ac ON ac.period_start = ps.period_start
    AND ac.period_end = ps.period_end
    AND ac.employee_id = e.id
  LEFT JOIN incentive_costs ic ON ic.period_start = ps.period_start
    AND ic.period_end = ps.period_end
    AND ic.employee_id = e.id
  WHERE e.id = p_employee_id
  ORDER BY ps.period_start;
END;
$$;


ALTER FUNCTION "public"."get_employee_cost_timeline"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date", "p_granularity" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_employee_cost_timeline"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date", "p_granularity" "text") IS 'Serie de tiempo de costo de mano de obra por empleado. Sobretiempo a un solo escalon diario (9h base, resto a overtime_multiplier_50) — mismo modelo que src/lib/labor-attribution.ts, no dos. ot100_hours/ot100_pay se mantienen en cero por compatibilidad de forma; no hay un segundo escalon en el esquema real.';



CREATE OR REPLACE FUNCTION "public"."get_order_labor_margin"("p_ot_id" "uuid" DEFAULT NULL::"uuid", "p_start_date" "date" DEFAULT NULL::"date", "p_end_date" "date" DEFAULT NULL::"date") RETURNS TABLE("ot_id" "uuid", "ot_number" "text", "client_name" "text", "order_date" "date", "completion_date" "date", "revenue" numeric, "base_labor_cost" numeric, "overtime_premium" numeric, "night_differential" numeric, "weekend_differential" numeric, "total_labor_cost" numeric, "incentive_cost" numeric, "total_cost" numeric, "gross_margin" numeric, "margin_percentage" numeric, "labor_hours" numeric, "overtime_hours" numeric, "cost_per_hour" numeric)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
BEGIN
  RETURN QUERY
  WITH ot_assignments AS (
    -- Get all assignments linked to OTs
    SELECT
      wa.ot_id,
      wa.employee_id,
      wa.assignment_date,
      wa.hours_worked,
      wa.shift_id,
      s.is_night_shift,
      EXTRACT(DOW FROM wa.assignment_date) as day_of_week,
      ec.regular_hours_limit,
      ec.ot50_hours_limit,
      cr.hourly_rate
    FROM worker_assignments wa
    LEFT JOIN shifts s ON s.id = wa.shift_id
    LEFT JOIN employment_contracts ec ON ec.employee_id = wa.employee_id
      AND ec.contract_start_date <= wa.assignment_date
      AND (ec.contract_end_date IS NULL OR ec.contract_end_date >= wa.assignment_date)
    LEFT JOIN compensation_rates cr ON cr.employee_id = wa.employee_id
      AND cr.effective_date <= wa.assignment_date
      AND (cr.end_date IS NULL OR cr.end_date >= wa.assignment_date)
    WHERE wa.ot_id IS NOT NULL
      AND (p_ot_id IS NULL OR wa.ot_id = p_ot_id)
      AND (p_start_date IS NULL OR wa.assignment_date >= p_start_date)
      AND (p_end_date IS NULL OR wa.assignment_date <= p_end_date)
  ),
  labor_costs AS (
    -- Calculate detailed labor costs per OT
    SELECT
      ot_id,
      SUM(hours_worked) as total_hours,
      SUM(
        CASE 
          WHEN hours_worked <= COALESCE(regular_hours_limit, 8) 
          THEN hours_worked 
          ELSE COALESCE(regular_hours_limit, 8)
        END
      ) as regular_hours,
      SUM(
        CASE 
          WHEN hours_worked > COALESCE(regular_hours_limit, 8) 
          THEN hours_worked - COALESCE(regular_hours_limit, 8)
          ELSE 0
        END
      ) as ot_hours,
      -- Base labor cost (regular hours at base rate)
      SUM(
        CASE 
          WHEN hours_worked <= COALESCE(regular_hours_limit, 8) 
          THEN hours_worked * COALESCE(hourly_rate, 0)
          ELSE COALESCE(regular_hours_limit, 8) * COALESCE(hourly_rate, 0)
        END
      ) as base_cost,
      -- OT50 premium (1.5x - 1.0x = 0.5x extra)
      SUM(
        CASE 
          WHEN hours_worked > COALESCE(regular_hours_limit, 8) 
            AND hours_worked <= COALESCE(regular_hours_limit, 8) + COALESCE(ot50_hours_limit, 2)
          THEN (hours_worked - COALESCE(regular_hours_limit, 8)) * COALESCE(hourly_rate, 0) * 1.5
          WHEN hours_worked > COALESCE(regular_hours_limit, 8) + COALESCE(ot50_hours_limit, 2)
          THEN COALESCE(ot50_hours_limit, 2) * COALESCE(hourly_rate, 0) * 1.5
          ELSE 0
        END
      ) as ot50_cost,
      -- OT100 premium (2.0x)
      SUM(
        CASE 
          WHEN hours_worked > COALESCE(regular_hours_limit, 8) + COALESCE(ot50_hours_limit, 2)
          THEN (hours_worked - COALESCE(regular_hours_limit, 8) - COALESCE(ot50_hours_limit, 2)) * COALESCE(hourly_rate, 0) * 2.0
          ELSE 0
        END
      ) as ot100_cost,
      -- Night differential (15% of hours)
      SUM(
        CASE 
          WHEN is_night_shift = true
          THEN hours_worked * COALESCE(hourly_rate, 0) * 0.15
          ELSE 0
        END
      ) as night_diff,
      -- Weekend differential (20% of hours)
      SUM(
        CASE 
          WHEN day_of_week IN (0, 6)
          THEN hours_worked * COALESCE(hourly_rate, 0) * 0.20
          ELSE 0
        END
      ) as weekend_diff
    FROM ot_assignments
    GROUP BY ot_id
  ),
  ot_incentives AS (
    -- Sum incentives associated with each OT
    SELECT
      wa.ot_id,
      COALESCE(SUM(ei.amount), 0) as total_incentives
    FROM worker_assignments wa
    LEFT JOIN employee_incentives ei ON ei.employee_id = wa.employee_id
      AND ei.payment_date = wa.assignment_date
    WHERE wa.ot_id IS NOT NULL
      AND (p_ot_id IS NULL OR wa.ot_id = p_ot_id)
      AND (p_start_date IS NULL OR wa.assignment_date >= p_start_date)
      AND (p_end_date IS NULL OR wa.assignment_date <= p_end_date)
    GROUP BY wa.ot_id
  )
  SELECT
    o.id as ot_id,
    o.ot_number,
    o.client_name,
    o.order_date,
    o.completion_date,
    COALESCE(o.revenue, 0)::NUMERIC as revenue,
    COALESCE(lc.base_cost, 0)::NUMERIC as base_labor_cost,
    (COALESCE(lc.ot50_cost, 0) + COALESCE(lc.ot100_cost, 0))::NUMERIC as overtime_premium,
    COALESCE(lc.night_diff, 0)::NUMERIC as night_differential,
    COALESCE(lc.weekend_diff, 0)::NUMERIC as weekend_differential,
    (
      COALESCE(lc.base_cost, 0) + 
      COALESCE(lc.ot50_cost, 0) + 
      COALESCE(lc.ot100_cost, 0) + 
      COALESCE(lc.night_diff, 0) + 
      COALESCE(lc.weekend_diff, 0)
    )::NUMERIC as total_labor_cost,
    COALESCE(oi.total_incentives, 0)::NUMERIC as incentive_cost,
    (
      COALESCE(lc.base_cost, 0) + 
      COALESCE(lc.ot50_cost, 0) + 
      COALESCE(lc.ot100_cost, 0) + 
      COALESCE(lc.night_diff, 0) + 
      COALESCE(lc.weekend_diff, 0) +
      COALESCE(oi.total_incentives, 0)
    )::NUMERIC as total_cost,
    (
      COALESCE(o.revenue, 0) - 
      COALESCE(lc.base_cost, 0) - 
      COALESCE(lc.ot50_cost, 0) - 
      COALESCE(lc.ot100_cost, 0) - 
      COALESCE(lc.night_diff, 0) - 
      COALESCE(lc.weekend_diff, 0) -
      COALESCE(oi.total_incentives, 0)
    )::NUMERIC as gross_margin,
    CASE 
      WHEN COALESCE(o.revenue, 0) > 0 
      THEN (
        (COALESCE(o.revenue, 0) - 
         COALESCE(lc.base_cost, 0) - 
         COALESCE(lc.ot50_cost, 0) - 
         COALESCE(lc.ot100_cost, 0) - 
         COALESCE(lc.night_diff, 0) - 
         COALESCE(lc.weekend_diff, 0) -
         COALESCE(oi.total_incentives, 0)) / o.revenue * 100
      )
      ELSE 0
    END::NUMERIC as margin_percentage,
    COALESCE(lc.total_hours, 0)::NUMERIC as labor_hours,
    COALESCE(lc.ot_hours, 0)::NUMERIC as overtime_hours,
    CASE 
      WHEN COALESCE(lc.total_hours, 0) > 0 
      THEN (
        COALESCE(lc.base_cost, 0) + 
        COALESCE(lc.ot50_cost, 0) + 
        COALESCE(lc.ot100_cost, 0) + 
        COALESCE(lc.night_diff, 0) + 
        COALESCE(lc.weekend_diff, 0)
      ) / lc.total_hours
      ELSE 0
    END::NUMERIC as cost_per_hour
  FROM ots o
  LEFT JOIN labor_costs lc ON lc.ot_id = o.id
  LEFT JOIN ot_incentives oi ON oi.ot_id = o.id
  WHERE (p_ot_id IS NULL OR o.id = p_ot_id)
    AND (p_start_date IS NULL OR o.order_date >= p_start_date)
    AND (p_end_date IS NULL OR o.completion_date <= p_end_date OR (o.completion_date IS NULL AND o.order_date <= p_end_date))
  ORDER BY o.order_date DESC, o.ot_number;
END;
$$;


ALTER FUNCTION "public"."get_order_labor_margin"("p_ot_id" "uuid", "p_start_date" "date", "p_end_date" "date") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."get_order_labor_margin"("p_ot_id" "uuid", "p_start_date" "date", "p_end_date" "date") IS 'Returns profitability analysis per OT/order showing revenue, labor costs (base + OT + differentials), incentive costs, and gross margin. Supports filtering by OT ID or date range.';



CREATE OR REPLACE FUNCTION "public"."get_skill_tree_hierarchy"("p_root_skill_id" "uuid" DEFAULT NULL::"uuid") RETURNS TABLE("skill_id" "uuid", "name" "text", "category" "text", "level" integer, "parent_id" "uuid", "tree_type" "public"."skill_tree_type")
    LANGUAGE "sql" STABLE
    AS $$
WITH RECURSIVE skill_tree(skill_id, name, category, level, parent_id, tree_type) AS (
  SELECT
    s.id,
    s.name,
    s.category,
    0 as level,
    s.parent_skill_id,
    s.skill_tree_type
  FROM public.skills s
  WHERE (p_root_skill_id IS NULL AND s.parent_skill_id IS NULL)
     OR s.id = p_root_skill_id

  UNION ALL

  SELECT
    s.id,
    s.name,
    s.category,
    st.level + 1,
    s.parent_skill_id,
    s.skill_tree_type
  FROM public.skills s
  INNER JOIN skill_tree st ON s.parent_skill_id = st.skill_id
)
SELECT
  skill_id,
  name,
  category,
  level,
  parent_id,
  tree_type
FROM skill_tree
ORDER BY level, name;
$$;


ALTER FUNCTION "public"."get_skill_tree_hierarchy"("p_root_skill_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_worker_machine_qualification"("p_employee_id" "uuid", "p_machine_id" "uuid") RETURNS TABLE("can_operate" boolean, "proficiency_score" numeric, "missing_skills" "jsonb")
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
  RETURN QUERY
  WITH required_skills AS (
    SELECT msr.skill_id, msr.min_proficiency
    FROM public.machine_skill_requirements msr
    WHERE msr.machine_id = p_machine_id
  ),
  employee_proficiencies AS (
    SELECT es.skill_id, es.proficiency_level
    FROM public.employee_skills es
    WHERE es.employee_id = p_employee_id
  )
  SELECT
    (COUNT(CASE WHEN ep.proficiency_level >= rs.min_proficiency THEN 1 END) = COUNT(rs.skill_id))::BOOLEAN as can_operate,
    (COUNT(CASE WHEN ep.proficiency_level >= rs.min_proficiency THEN 1 END)::DECIMAL / NULLIF(COUNT(rs.skill_id), 0))::DECIMAL as proficiency_score,
    COALESCE(
      (
        SELECT jsonb_agg(
          JSONB_BUILD_OBJECT(
            'skill_id', rs2.skill_id,
            'skill_name', s2.name,
            'required_level', rs2.min_proficiency,
            'current_level', COALESCE(ep2.proficiency_level, 0)
          )
        )
        FROM required_skills rs2
        LEFT JOIN public.skills s2 ON s2.id = rs2.skill_id
        LEFT JOIN employee_proficiencies ep2 ON ep2.skill_id = rs2.skill_id
        WHERE ep2.proficiency_level IS NULL OR ep2.proficiency_level < rs2.min_proficiency
      ),
      '[]'::jsonb
    ) as missing_skills
  FROM required_skills rs
  LEFT JOIN employee_proficiencies ep ON ep.skill_id = rs.skill_id;
END;
$$;


ALTER FUNCTION "public"."get_worker_machine_qualification"("p_employee_id" "uuid", "p_machine_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."has_role"("_user_id" "uuid", "_role" "public"."app_role") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_roles
    WHERE user_id = _user_id AND role = _role
  )
$$;


ALTER FUNCTION "public"."has_role"("_user_id" "uuid", "_role" "public"."app_role") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."has_role_name"("p_user_id" "uuid", "p_role_name" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.user_roles ur
    WHERE ur.user_id = p_user_id
      AND ur.role::text = p_role_name
  );
$$;


ALTER FUNCTION "public"."has_role_name"("p_user_id" "uuid", "p_role_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."initialize_leave_balances_on_employee"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  PERFORM public.ensure_leave_balances_for_employee(NEW.id);
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."initialize_leave_balances_on_employee"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."insert_whatsapp_log_idempotent"("p_external_message_id" "text", "p_ot_number" "text", "p_ot_id" "uuid", "p_operator_phone" "text", "p_operator_name" "text", "p_operator_employee_id" "uuid", "p_message_type" "public"."whatsapp_message_type", "p_raw_message" "text", "p_message_timestamp" timestamp with time zone, "p_review_status" "public"."whatsapp_review_status", "p_parsed_data" "jsonb" DEFAULT NULL::"jsonb", "p_inferred_costs" "jsonb" DEFAULT NULL::"jsonb", "p_start_log_id" "uuid" DEFAULT NULL::"uuid", "p_elapsed_minutes" numeric DEFAULT NULL::numeric) RETURNS TABLE("id" "uuid", "inserted" boolean)
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_id UUID;
BEGIN
  INSERT INTO public.whatsapp_production_logs (
    external_message_id, ot_number, ot_id, operator_phone, operator_name,
    operator_employee_id, message_type, raw_message, message_timestamp,
    parsed_data, inferred_costs, start_log_id, elapsed_minutes, review_status
  ) VALUES (
    p_external_message_id, p_ot_number, p_ot_id, p_operator_phone, p_operator_name,
    p_operator_employee_id, p_message_type, p_raw_message, p_message_timestamp,
    p_parsed_data, p_inferred_costs, p_start_log_id, p_elapsed_minutes, p_review_status
  )
  RETURNING public.whatsapp_production_logs.id INTO v_id;

  RETURN QUERY SELECT v_id, true;
EXCEPTION WHEN unique_violation THEN
  -- Otro request (u otra entrega del mismo wamid) ganó la carrera. No es un
  -- error -- es exactamente el caso que esta función existe para manejar --
  -- así que se devuelve la fila que ya existe, no una excepción.
  RETURN QUERY
    SELECT wl.id, false
    FROM public.whatsapp_production_logs wl
    WHERE wl.external_message_id = p_external_message_id;
END;
$$;


ALTER FUNCTION "public"."insert_whatsapp_log_idempotent"("p_external_message_id" "text", "p_ot_number" "text", "p_ot_id" "uuid", "p_operator_phone" "text", "p_operator_name" "text", "p_operator_employee_id" "uuid", "p_message_type" "public"."whatsapp_message_type", "p_raw_message" "text", "p_message_timestamp" timestamp with time zone, "p_review_status" "public"."whatsapp_review_status", "p_parsed_data" "jsonb", "p_inferred_costs" "jsonb", "p_start_log_id" "uuid", "p_elapsed_minutes" numeric) OWNER TO "postgres";


COMMENT ON FUNCTION "public"."insert_whatsapp_log_idempotent"("p_external_message_id" "text", "p_ot_number" "text", "p_ot_id" "uuid", "p_operator_phone" "text", "p_operator_name" "text", "p_operator_employee_id" "uuid", "p_message_type" "public"."whatsapp_message_type", "p_raw_message" "text", "p_message_timestamp" timestamp with time zone, "p_review_status" "public"."whatsapp_review_status", "p_parsed_data" "jsonb", "p_inferred_costs" "jsonb", "p_start_log_id" "uuid", "p_elapsed_minutes" numeric) IS 'Único camino de escritura para whatsapp_production_logs (start/end). Atrapa la
   violación de unicidad de external_message_id -- que la deduplicación sea correcta
   bajo entregas concurrentes depende de que sea EXCEPTION, no un SELECT previo.';



CREATE OR REPLACE FUNCTION "public"."liberar_reserva"("p_ot_id" "uuid", "p_lot_id" "uuid", "p_motivo" "text") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_n INTEGER;
BEGIN
  IF COALESCE(btrim(p_motivo), '') = '' THEN
    RAISE EXCEPTION 'Liberar una reserva exige decir por qué.';
  END IF;

  UPDATE inventory_reservations
     SET status = 'liberada', released_at = now(), released_reason = btrim(p_motivo)
   WHERE ot_id = p_ot_id
     AND (p_lot_id IS NULL OR lot_id = p_lot_id)
     AND status = 'activa';

  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$$;


ALTER FUNCTION "public"."liberar_reserva"("p_ot_id" "uuid", "p_lot_id" "uuid", "p_motivo" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_status TEXT;
  v_oc     TEXT;
BEGIN
  SELECT status, oc_number INTO v_status, v_oc
    FROM purchases
   WHERE id = COALESCE(NEW.purchase_id, OLD.purchase_id);

  IF v_status IS NOT NULL AND v_status <> 'draft' THEN
    -- Recibir escribe `lot_id` en la línea, y eso es parte del flujo normal.
    IF TG_OP = 'UPDATE'
       AND NEW.quantity  IS NOT DISTINCT FROM OLD.quantity
       AND NEW.unit_cost IS NOT DISTINCT FROM OLD.unit_cost
       AND NEW.item_id   IS NOT DISTINCT FROM OLD.item_id THEN
      RETURN NEW;
    END IF;
    RAISE EXCEPTION 'La OC % ya fue emitida: sus líneas no se modifican.', COALESCE(v_oc, '(sin número)');
  END IF;

  RETURN COALESCE(NEW, OLD);
END;
$$;


ALTER FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."log_hr_compliance_access"("p_table_name" "text", "p_record_id" "uuid" DEFAULT NULL::"uuid", "p_employee_id" "uuid" DEFAULT NULL::"uuid", "p_access_type" "text" DEFAULT 'SELECT'::"text", "p_purpose" "text" DEFAULT NULL::"text", "p_request_path" "text" DEFAULT NULL::"text", "p_request_method" "text" DEFAULT NULL::"text", "p_metadata" "jsonb" DEFAULT '{}'::"jsonb") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_access_type TEXT;
BEGIN
  v_access_type := UPPER(COALESCE(p_access_type, 'SELECT'));

  IF v_access_type NOT IN ('SELECT', 'VIEW_SENSITIVE', 'EXPORT', 'DOWNLOAD') THEN
    RAISE EXCEPTION 'Invalid HR access type: %', v_access_type;
  END IF;

  INSERT INTO public.hr_compliance_access_logs (
    table_name,
    record_id,
    employee_id,
    access_type,
    purpose,
    request_path,
    request_method,
    accessed_by,
    metadata
  )
  VALUES (
    p_table_name,
    p_record_id,
    p_employee_id,
    v_access_type,
    p_purpose,
    p_request_path,
    p_request_method,
    auth.uid(),
    COALESCE(p_metadata, '{}'::jsonb)
  );
END;
$$;


ALTER FUNCTION "public"."log_hr_compliance_access"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_access_type" "text", "p_purpose" "text", "p_request_path" "text", "p_request_method" "text", "p_metadata" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."log_hr_sensitive_audit_event"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_action" "text", "p_old_data" "jsonb", "p_new_data" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_changed_by UUID;
  v_changed_fields TEXT[] := ARRAY[]::TEXT[];
BEGIN
  v_changed_by := auth.uid();

  IF p_action IN ('UPDATE', 'APPROVAL_UPDATE') THEN
    SELECT COALESCE(array_agg(k ORDER BY k), ARRAY[]::TEXT[])
    INTO v_changed_fields
    FROM (
      SELECT k
      FROM (
        SELECT jsonb_object_keys(COALESCE(p_old_data, '{}'::jsonb)) AS k
        UNION
        SELECT jsonb_object_keys(COALESCE(p_new_data, '{}'::jsonb)) AS k
      ) all_keys
      WHERE (COALESCE(p_old_data, '{}'::jsonb) -> k)
            IS DISTINCT FROM
            (COALESCE(p_new_data, '{}'::jsonb) -> k)
    ) diffs;
  END IF;

  INSERT INTO public.hr_sensitive_audit_log (
    table_name,
    record_id,
    employee_id,
    action,
    changed_by,
    changed_fields,
    old_data,
    new_data
  )
  VALUES (
    p_table_name,
    p_record_id,
    p_employee_id,
    p_action,
    v_changed_by,
    v_changed_fields,
    p_old_data,
    p_new_data
  );
END;
$$;


ALTER FUNCTION "public"."log_hr_sensitive_audit_event"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_action" "text", "p_old_data" "jsonb", "p_new_data" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."log_ot_status_transition"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    INSERT INTO ot_state_transitions (
      ot_id,
      from_status,
      to_status,
      changed_by,
      reason,
      metadata,
      created_at
    ) VALUES (
      NEW.id,
      OLD.status,
      NEW.status,
      NULL,
      'db_trigger_auto_log',
      jsonb_build_object('source', 'trigger'),
      now()
    );
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."log_ot_status_transition"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."map_real_cost_category"("p_category" "text") RETURNS "public"."cost_line_category"
    LANGUAGE "sql" IMMUTABLE
    AS $$
  SELECT CASE p_category
    WHEN 'materiales'    THEN 'material'::public.cost_line_category
    WHEN 'papel'         THEN 'material'::public.cost_line_category
    WHEN 'tinta'         THEN 'material'::public.cost_line_category
    WHEN 'impresion'     THEN 'machine'::public.cost_line_category
    WHEN 'guillotina'    THEN 'machine'::public.cost_line_category
    WHEN 'energia'       THEN 'overhead'::public.cost_line_category
    WHEN 'terminaciones' THEN 'finishing'::public.cost_line_category
    WHEN 'tercerizado'   THEN 'outsourced'::public.cost_line_category
    WHEN 'mano_de_obra'  THEN 'labor'::public.cost_line_category
    ELSE 'other'::public.cost_line_category
  END;
$$;


ALTER FUNCTION "public"."map_real_cost_category"("p_category" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."map_real_cost_category"("p_category" "text") IS 'Traduce la categoria de texto libre de ot_real_costs al enum cost_line_category que lee /api/ots/cost-summary. Punto unico donde las dos listas se encuentran — si ot_real_costs gana una categoria nueva, se agrega ACA, no en cada escritor.';



CREATE OR REPLACE FUNCTION "public"."marcar_uso_de_troquel"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.die_id IS NOT NULL AND NEW.die_id IS DISTINCT FROM OLD.die_id THEN
    UPDATE dies
       SET times_used   = times_used + 1,
           last_used_at = now(),
           updated_at   = now()
     WHERE id = NEW.die_id;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."marcar_uso_de_troquel"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."mirror_legacy_capture"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_exists BOOLEAN;
BEGIN
  SELECT EXISTS (
    SELECT 1 FROM public.capture_events
    WHERE legacy_table = TG_TABLE_NAME AND legacy_id = NEW.id
  ) INTO v_exists;

  IF TG_TABLE_NAME = 'whatsapp_production_logs' THEN
    IF v_exists THEN
      UPDATE public.capture_events SET
        event_type      = NEW.message_type::text,
        ot_id           = NEW.ot_id,
        ot_number       = NEW.ot_number,
        raw_message     = NEW.raw_message,
        elapsed_minutes = NEW.elapsed_minutes,
        parsed_data     = NEW.parsed_data,
        inferred_costs  = NEW.inferred_costs,
        corrected_data  = NEW.corrected_data,
        corrected_costs = NEW.corrected_costs,
        status          = NEW.review_status::text::public.capture_status,
        review_comments = NEW.review_comments,
        reviewed_by     = NEW.reviewed_by,
        reviewed_at     = NEW.reviewed_at,
        applied         = NEW.fed_to_system,
        updated_at      = now()
      WHERE legacy_table = 'whatsapp_production_logs' AND legacy_id = NEW.id;
    ELSE
      INSERT INTO public.capture_events (
        domain, event_type, channel, operator_phone, operator_name, operator_employee_id,
        ot_id, ot_number, raw_message, message_timestamp, elapsed_minutes,
        parsed_data, inferred_costs, corrected_data, corrected_costs,
        status, review_comments, reviewed_by, reviewed_at, applied,
        legacy_table, legacy_id, created_at, updated_at
      ) VALUES (
        'production', NEW.message_type::text, 'whatsapp', NEW.operator_phone, NEW.operator_name, NEW.operator_employee_id,
        NEW.ot_id, NEW.ot_number, NEW.raw_message, NEW.message_timestamp, NEW.elapsed_minutes,
        NEW.parsed_data, NEW.inferred_costs, NEW.corrected_data, NEW.corrected_costs,
        NEW.review_status::text::public.capture_status, NEW.review_comments, NEW.reviewed_by, NEW.reviewed_at, NEW.fed_to_system,
        'whatsapp_production_logs', NEW.id, NEW.created_at, NEW.updated_at
      );
    END IF;

  ELSIF TG_TABLE_NAME = 'whatsapp_warehouse_logs' THEN
    IF v_exists THEN
      UPDATE public.capture_events SET
        event_type      = NEW.action_type::text,
        ot_id           = NEW.ot_id,
        ot_number       = NEW.ot_number,
        item_id         = NEW.item_id,
        lot_id          = NEW.lot_id,
        raw_message     = NEW.raw_message,
        scanned_value   = NEW.scanned_value,
        quantity        = COALESCE(NEW.corrected_quantity, NEW.quantity),
        unit            = NEW.unit,
        unit_cost       = COALESCE(NEW.corrected_unit_cost, NEW.unit_cost),
        parsed_data     = NEW.parsed_data,
        status          = NEW.review_status::text::public.capture_status,
        review_comments = NEW.review_comments,
        reviewed_by     = NEW.reviewed_by,
        reviewed_at     = NEW.reviewed_at,
        applied          = NEW.fed_to_inventory,
        applied_ref_type = CASE WHEN NEW.inventory_tx_id IS NOT NULL THEN 'inventory_tx' END,
        applied_ref_id   = NEW.inventory_tx_id,
        updated_at       = now()
      WHERE legacy_table = 'whatsapp_warehouse_logs' AND legacy_id = NEW.id;
    ELSE
      INSERT INTO public.capture_events (
        domain, event_type, channel, operator_phone, operator_name, operator_employee_id,
        ot_id, ot_number, item_id, lot_id, raw_message, scanned_value, message_timestamp,
        quantity, unit, unit_cost, parsed_data,
        status, review_comments, reviewed_by, reviewed_at, applied, applied_ref_type, applied_ref_id,
        legacy_table, legacy_id, created_at, updated_at
      ) VALUES (
        'warehouse', NEW.action_type::text, 'whatsapp', NEW.operator_phone, NEW.operator_name, NEW.operator_employee_id,
        NEW.ot_id, NEW.ot_number, NEW.item_id, NEW.lot_id, NEW.raw_message, NEW.scanned_value, NEW.message_timestamp,
        COALESCE(NEW.corrected_quantity, NEW.quantity), NEW.unit, COALESCE(NEW.corrected_unit_cost, NEW.unit_cost), NEW.parsed_data,
        NEW.review_status::text::public.capture_status, NEW.review_comments, NEW.reviewed_by, NEW.reviewed_at,
        NEW.fed_to_inventory, CASE WHEN NEW.inventory_tx_id IS NOT NULL THEN 'inventory_tx' END, NEW.inventory_tx_id,
        'whatsapp_warehouse_logs', NEW.id, NEW.created_at, NEW.updated_at
      );
    END IF;
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."mirror_legacy_capture"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."mirror_legacy_capture"() IS 'Phase B2: mirrors whatsapp_production_logs / whatsapp_warehouse_logs writes into capture_events (one-way), keeping the unified inbox live without changing the webhooks.';



CREATE OR REPLACE FUNCTION "public"."oc_emitida_no_se_edita"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF OLD.status = 'draft' THEN
    RETURN NEW;   -- un borrador se edita libremente: para eso es borrador
  END IF;

  -- Anular es una salida legítima, y lo único que cambia son sus propias marcas.
  IF NEW.status = 'cancelled' AND OLD.status <> 'cancelled' THEN
    RETURN NEW;
  END IF;

  -- Lo económico y la identidad del documento quedan congelados. El avance de
  -- estado (recibida, facturada, cerrada) sí puede seguir.
  IF NEW.oc_number    IS DISTINCT FROM OLD.oc_number
  OR NEW.total_cost   IS DISTINCT FROM OLD.total_cost
  OR NEW.supplier     IS DISTINCT FROM OLD.supplier
  OR NEW.supplier_rut IS DISTINCT FROM OLD.supplier_rut
  OR NEW.ot_id        IS DISTINCT FROM OLD.ot_id
  OR NEW.issued_by    IS DISTINCT FROM OLD.issued_by
  OR NEW.issued_at    IS DISTINCT FROM OLD.issued_at THEN
    RAISE EXCEPTION
      'La OC % ya fue emitida: no se puede cambiar proveedor, montos ni numeración. Anulala y emití una nueva.',
      OLD.oc_number;
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."oc_emitida_no_se_edita"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."ot_cost_rollup"("p_ot_ids" "uuid"[], "p_include_seed" boolean DEFAULT false) RETURNS TABLE("ot_id" "uuid", "estimated_cost" numeric, "actual_cost" numeric, "committed_cost" numeric, "material_actual" numeric, "labor_actual" numeric, "machine_actual" numeric, "finishing_actual" numeric, "outsourced_actual" numeric, "overhead_actual" numeric, "other_actual" numeric, "real_lines" integer, "legacy_lines" integer, "seed_lines" integer, "estimate_lines" integer)
    LANGUAGE "sql" STABLE
    AS $$
  SELECT
    cl.ot_id,
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind = 'estimate'  AND (p_include_seed OR cl.source <> 'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind = 'actual'    AND (p_include_seed OR cl.source <> 'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind = 'committed' AND (p_include_seed OR cl.source <> 'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='material'   AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='labor'      AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='machine'    AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='finishing'  AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='outsourced' AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='overhead'   AND (p_include_seed OR cl.source<>'seed')), 0),
    COALESCE(SUM(cl.total) FILTER (WHERE cl.kind='actual' AND cl.category='other'      AND (p_include_seed OR cl.source<>'seed')), 0),
    -- realLines/legacyLines/estimateLines: sobre el mismo subconjunto que
    -- `usables` en rollupCosts (seed excluido salvo p_include_seed) --
    -- realLines es "actual y no legacy" DENTRO de usables, así que con
    -- p_include_seed=true una línea sembrada SÍ cuenta como realLine, igual
    -- que hacía rollupCosts (`l.source !== 'legacy'`, sin excluir seed aparte
    -- -- lo excluía sólo `usables`, que con include_seed=true no la saca).
    -- Encontrado por prueba directa contra Postgres, no a simple vista: la
    -- primera versión de esta función excluía seed de realLines siempre,
    -- que no es lo que hacía el JS que reemplaza.
    COUNT(*) FILTER (WHERE cl.kind='actual' AND cl.source<>'legacy' AND (p_include_seed OR cl.source<>'seed'))::int,
    COUNT(*) FILTER (WHERE cl.kind='actual' AND cl.source='legacy')::int,
    -- seedLines: SIEMPRE sobre el total sin filtrar -- es la señal de "esta OT
    -- tiene siembra adentro", y tiene que verse incluso cuando se excluye.
    COUNT(*) FILTER (WHERE cl.source='seed')::int,
    COUNT(*) FILTER (WHERE cl.kind='estimate' AND (p_include_seed OR cl.source<>'seed'))::int
  FROM public.ot_cost_lines cl
  WHERE cl.ot_id = ANY(p_ot_ids)
  GROUP BY cl.ot_id;
$$;


ALTER FUNCTION "public"."ot_cost_rollup"("p_ot_ids" "uuid"[], "p_include_seed" boolean) OWNER TO "postgres";


COMMENT ON FUNCTION "public"."ot_cost_rollup"("p_ot_ids" "uuid"[], "p_include_seed" boolean) IS 'Suma y cuenta ot_cost_lines por OT, agrupado por kind/category/source. Reemplaza el
   fetchAll + suma-en-JS que tenía /api/ots/cost-summary -- misma semántica que
   rollupCosts() en cost-rollup.ts, ejecutada donde ya viven las filas.';



CREATE OR REPLACE FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  RAISE EXCEPTION 'hr_compliance_access_logs is immutable and cannot be modified';
END;
$$;


ALTER FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  RAISE EXCEPTION 'hr_sensitive_audit_log is immutable and cannot be modified';
END;
$$;


ALTER FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."receive_oc_into_lot"("p_purchase_id" "uuid", "p_item_id" "uuid", "p_quantity" numeric, "p_unit_cost" numeric DEFAULT NULL::numeric, "p_lot_number" "text" DEFAULT NULL::"text", "p_cert_code" "text" DEFAULT NULL::"text", "p_cert_expires" "date" DEFAULT NULL::"date", "p_recorded_by" "uuid" DEFAULT NULL::"uuid", "p_variance_reason" "text" DEFAULT NULL::"text", "p_cert_override_reason" "text" DEFAULT NULL::"text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_p          public.purchases%ROWTYPE;
  v_item       public.inventory_items%ROWTYPE;
  v_lot_id     UUID;
  v_lot_number TEXT;
BEGIN
  SELECT * INTO v_p FROM public.purchases WHERE id = p_purchase_id;
  IF v_p.id IS NULL THEN
    RAISE EXCEPTION 'OC no encontrada: %', p_purchase_id;
  END IF;

  IF v_p.status = 'draft' THEN
    RAISE EXCEPTION 'La OC todavía es un borrador: emitila antes de recibir.';
  END IF;
  IF v_p.status = 'cancelled' THEN
    RAISE EXCEPTION 'La OC % está anulada.', COALESCE(v_p.oc_number, '(sin número)');
  END IF;

  IF p_item_id IS NULL THEN
    RAISE EXCEPTION 'Debe indicar el material recibido.';
  END IF;
  SELECT * INTO v_item FROM public.inventory_items WHERE id = p_item_id;
  IF v_item.id IS NULL THEN
    RAISE EXCEPTION 'Material no encontrado: %', p_item_id;
  END IF;
  IF p_quantity IS NULL OR p_quantity <= 0 THEN
    RAISE EXCEPTION 'Cantidad recibida inválida.';
  END IF;

  -- FSSC 22000: material sin certificado vigente no entra a producción sin
  -- autorización nominal.
  IF p_cert_expires IS NOT NULL
     AND p_cert_expires < CURRENT_DATE
     AND COALESCE(btrim(p_cert_override_reason), '') = '' THEN
    RAISE EXCEPTION
      'El certificado del lote venció el % y no puede entrar a producción sin autorización escrita.',
      to_char(p_cert_expires, 'DD-MM-YYYY');
  END IF;

  v_lot_number := COALESCE(NULLIF(p_lot_number, ''),
                           COALESCE(v_p.oc_number, 'OC') || '-L' || to_char(now(), 'HH24MISS'));

  -- El lote nace en 0: la transacción de compra es el único escritor de la
  -- disponibilidad (trg_sync_inventory_lot_quantities).
  INSERT INTO public.inventory_lots (
    item_id, lot_number, purchase_id, supplier_name, received_date,
    unit_cost, oc_unit_cost, quantity_received, quantity_available,
    certification_code, certification_expires_on,
    received_by, variance_reason, cert_override_by, cert_override_reason
  ) VALUES (
    p_item_id, v_lot_number, p_purchase_id, v_p.supplier, CURRENT_DATE,
    COALESCE(p_unit_cost, 0), COALESCE(p_unit_cost, 0), p_quantity, 0,
    p_cert_code, p_cert_expires,
    p_recorded_by,
    NULLIF(btrim(COALESCE(p_variance_reason, '')), ''),
    CASE WHEN COALESCE(btrim(p_cert_override_reason), '') <> '' THEN p_recorded_by END,
    NULLIF(btrim(COALESCE(p_cert_override_reason, '')), '')
  )
  RETURNING id INTO v_lot_id;

  INSERT INTO public.inventory_stock_transactions (
    item_id, lot_id, tx_type, quantity, unit_cost, reference_code, notes
  ) VALUES (
    p_item_id, v_lot_id, 'purchase', p_quantity, COALESCE(p_unit_cost, 0),
    v_p.oc_number, 'Recepción de ' || COALESCE(v_p.oc_number, 'OC')
  );

  -- Ya NO se asienta costo en la OT: recibir no es consumir. Antes esto
  -- insertaba en ot_real_costs ('oc_receipt') y la OT cargaba el papel
  -- comprado aunque no se usara, y otra vez al facturar. Lo que se compró
  -- PARA una OT queda reservado para ella: nadie más lo toma, y el backflush
  -- de esa OT lo prefiere. Cuesta cuando sale.
  IF v_p.ot_id IS NOT NULL THEN
    INSERT INTO public.inventory_reservations (lot_id, ot_id, quantity, status, expires_at, created_by)
    VALUES (v_lot_id, v_p.ot_id, p_quantity, 'activa', now() + interval '90 days', p_recorded_by);
  END IF;

  UPDATE public.purchases
     SET status = 'received', updated_at = now()
   WHERE id = p_purchase_id AND status = 'sent';

  PERFORM public.sync_purchase_ledger(p_purchase_id);

  RETURN v_lot_id;
END;
$$;


ALTER FUNCTION "public"."receive_oc_into_lot"("p_purchase_id" "uuid", "p_item_id" "uuid", "p_quantity" numeric, "p_unit_cost" numeric, "p_lot_number" "text", "p_cert_code" "text", "p_cert_expires" "date", "p_recorded_by" "uuid", "p_variance_reason" "text", "p_cert_override_reason" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."receive_oc_into_lot"("p_purchase_id" "uuid", "p_item_id" "uuid", "p_quantity" numeric, "p_unit_cost" numeric, "p_lot_number" "text", "p_cert_code" "text", "p_cert_expires" "date", "p_recorded_by" "uuid", "p_variance_reason" "text", "p_cert_override_reason" "text") IS 'Recibe material de una OC emitida: lote con trazabilidad FSSC, bloqueo por certificado vencido salvo autorización nominal, movimiento de stock, y reserva para la OT si la OC cuelga de una. No costea la OT: eso pasa al consumir (20261110120000).';



CREATE OR REPLACE FUNCTION "public"."reconciliar_inventario"() RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_count INTEGER;
  v_corte CONSTANT DATE := DATE '2026-09-15';
BEGIN
  WITH libro AS (
    SELECT
      l.id AS lot_id,
      l.item_id,
      l.quantity_available,
      COALESCE(SUM(
        CASE WHEN t.tx_type IN ('purchase', 'adjustment_in', 'return_to_stock') THEN t.quantity
             WHEN t.tx_type IN ('consumption', 'adjustment_out') THEN -t.quantity
             ELSE 0 END
      ), 0) AS quantity_ledger
    FROM public.inventory_lots l
    LEFT JOIN public.inventory_stock_transactions t ON t.lot_id = l.id
    WHERE l.received_date >= v_corte
    GROUP BY l.id, l.item_id, l.quantity_available
  )
  INSERT INTO public.inventory_reconciliation_alerts
    (lot_id, item_id, quantity_available, quantity_ledger, drift, detected_at)
  SELECT lot_id, item_id, quantity_available, quantity_ledger,
         quantity_available - quantity_ledger, now()
  FROM libro
  WHERE quantity_available <> quantity_ledger
  ON CONFLICT (lot_id) DO UPDATE SET
    quantity_available = EXCLUDED.quantity_available,
    quantity_ledger     = EXCLUDED.quantity_ledger,
    drift               = EXCLUDED.drift,
    detected_at         = now();

  -- Un lote dentro del corte que vuelve a cuadrar sale de la lista.
  WITH libro AS (
    SELECT
      l.id AS lot_id,
      l.quantity_available,
      COALESCE(SUM(
        CASE WHEN t.tx_type IN ('purchase', 'adjustment_in', 'return_to_stock') THEN t.quantity
             WHEN t.tx_type IN ('consumption', 'adjustment_out') THEN -t.quantity
             ELSE 0 END
      ), 0) AS quantity_ledger
    FROM public.inventory_lots l
    LEFT JOIN public.inventory_stock_transactions t ON t.lot_id = l.id
    WHERE l.received_date >= v_corte
    GROUP BY l.id, l.quantity_available
  )
  DELETE FROM public.inventory_reconciliation_alerts a
  USING libro b
  WHERE a.lot_id = b.lot_id AND b.quantity_available = b.quantity_ledger;

  -- Un lote legado (anterior al corte) ya no está en el alcance de este
  -- control -- su alerta, si tenía una abierta de antes de esta migración,
  -- se retira. No es "resuelto": es "fuera de este chequeo".
  DELETE FROM public.inventory_reconciliation_alerts a
  USING public.inventory_lots l
  WHERE a.lot_id = l.id AND l.received_date < v_corte;

  SELECT count(*) INTO v_count FROM public.inventory_reconciliation_alerts;
  RETURN v_count;
END;
$$;


ALTER FUNCTION "public"."reconciliar_inventario"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."reconciliar_inventario"() IS 'Compara quantity_available contra la suma firmada de inventory_stock_transactions por lote, sólo para lotes recibidos desde 2026-09-15 (cuando esta convención empezó a regir). El stock anterior a esa fecha queda fuera del chequeo a propósito -- ver comentario de la migración 20261002120000.';



CREATE OR REPLACE FUNCTION "public"."reemplazar_requisitos"("p_ot_id" "uuid", "p_filas" "jsonb", "p_by" "uuid" DEFAULT NULL::"uuid", "p_visto_en" timestamp with time zone DEFAULT NULL::timestamp with time zone) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_actual TIMESTAMPTZ;
  v_n      INTEGER;
BEGIN
  PERFORM 1 FROM ot_requirements WHERE ot_id = p_ot_id FOR UPDATE;

  SELECT max(updated_at) INTO v_actual FROM ot_requirements WHERE ot_id = p_ot_id;

  IF p_visto_en IS NOT NULL AND v_actual IS NOT NULL AND v_actual > p_visto_en THEN
    -- Sin ERRCODE: el default P0001 es definitivo. Con 40001 el cliente lo
    -- tomaba por transitorio y reintentaba hasta el timeout.
    RAISE EXCEPTION
      'Alguien más guardó esta lista mientras la editabas. Recargá para no pisarle el trabajo.';
  END IF;

  DELETE FROM ot_requirements WHERE ot_id = p_ot_id;

  INSERT INTO ot_requirements (
    ot_id, kind, description, item_id, quantity, unit,
    source, purchase_id, lot_id, status, notes, resolved_at, resolved_by
  )
  SELECT
    p_ot_id,
    f->>'kind',
    f->>'description',
    NULLIF(f->>'item_id', '')::UUID,
    NULLIF(f->>'quantity', '')::NUMERIC,
    NULLIF(f->>'unit', ''),
    f->>'source',
    CASE WHEN f->>'source' = 'comprar' THEN NULLIF(f->>'purchase_id', '')::UUID END,
    CASE WHEN f->>'source' = 'bodega'  THEN NULLIF(f->>'lot_id', '')::UUID END,
    COALESCE(f->>'status', 'pendiente'),
    NULLIF(f->>'notes', ''),
    CASE WHEN f->>'status' = 'resuelto' THEN now() END,
    CASE WHEN f->>'status' = 'resuelto' THEN p_by END
  FROM jsonb_array_elements(p_filas) AS f;

  GET DIAGNOSTICS v_n = ROW_COUNT;

  RETURN jsonb_build_object('guardados', v_n);
END;
$$;


ALTER FUNCTION "public"."reemplazar_requisitos"("p_ot_id" "uuid", "p_filas" "jsonb", "p_by" "uuid", "p_visto_en" timestamp with time zone) OWNER TO "postgres";


COMMENT ON FUNCTION "public"."reemplazar_requisitos"("p_ot_id" "uuid", "p_filas" "jsonb", "p_by" "uuid", "p_visto_en" timestamp with time zone) IS 'Borra e inserta los requisitos de una OT en UNA transacción. Si algo falla, no se borró nada; si alguien más guardó en el medio, se rechaza en vez de pisarlo.';



CREATE OR REPLACE FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  destino UUID;
BEGIN
  IF NEW.decision IS NULL THEN
    RETURN NEW;
  END IF;

  destino := COALESCE(NEW.vb_id, (SELECT vb_id FROM ots WHERE id = NEW.ot_id));
  IF destino IS NULL THEN
    RETURN NEW;
  END IF;

  UPDATE vistos_buenos
     -- Si el vendedor no anotó el contacto, el documento queda sin nombre en vez
     -- de inventar uno. Un nulo dice «no se sabe»; 'Cliente' decía «se sabe» y
     -- era mentira.
     SET signed_by_name = NULLIF(btrim(COALESCE(NEW.approver_name, '')), ''),
         signed_at      = NEW.decided_at,
         status         = CASE WHEN NEW.decision = 'approved' THEN 'signed'::vb_status ELSE status END,
         updated_at     = now()
   WHERE id = destino;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"() OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_number" "text" NOT NULL,
    "client_name" "text" NOT NULL,
    "description" "text",
    "quantity" integer DEFAULT 0 NOT NULL,
    "priority" integer DEFAULT 1 NOT NULL,
    "deadline" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone,
    "product_name" "text",
    "product_type" "public"."ot_product_type",
    "priority_level" "public"."ot_priority_level" DEFAULT 'normal'::"public"."ot_priority_level" NOT NULL,
    "width_cm" numeric(8,2),
    "height_cm" numeric(8,2),
    "substrate_type" "public"."ot_substrate_type",
    "grammage_gsm" integer,
    "substrate_brand" "text",
    "substrate_supplier" "text",
    "color_front" "public"."ot_color_mode" DEFAULT 'cmyk'::"public"."ot_color_mode",
    "color_back" "public"."ot_color_mode" DEFAULT 'sin_impresion'::"public"."ot_color_mode",
    "pantone_colors" "text"[],
    "finish_troquelado" boolean DEFAULT false NOT NULL,
    "finish_plegado" boolean DEFAULT false NOT NULL,
    "finish_pegado" boolean DEFAULT false NOT NULL,
    "finish_laminado" boolean DEFAULT false NOT NULL,
    "finish_barniz" boolean DEFAULT false NOT NULL,
    "finish_relieve" boolean DEFAULT false NOT NULL,
    "finish_perforado" boolean DEFAULT false NOT NULL,
    "finish_hot_stamping" boolean DEFAULT false NOT NULL,
    "finish_uv_localizado" boolean DEFAULT false NOT NULL,
    "finish_numeracion" boolean DEFAULT false NOT NULL,
    "calc_sheets" integer,
    "calc_substrate_kg" numeric(10,2),
    "calc_ink_kg" numeric(10,3),
    "calc_plates" integer,
    "calc_print_hours" numeric(8,2),
    "calc_finish_hours" numeric(8,2),
    "subtotal" numeric(12,2) DEFAULT 0,
    "margin_pct" numeric(5,2) DEFAULT 10.00,
    "margin_amount" numeric(12,2) DEFAULT 0,
    "increment_pct" numeric(5,2) DEFAULT 10.00,
    "increment_amount" numeric(12,2) DEFAULT 0,
    "commission_pct" numeric(5,2) DEFAULT 1.00,
    "commission_amount" numeric(12,2) DEFAULT 0,
    "total_price" numeric(12,2) DEFAULT 0,
    "unit_price" numeric(12,4) DEFAULT 0,
    "created_by" "uuid",
    "notes" "text",
    "status" "public"."ot_status" DEFAULT 'pre_press'::"public"."ot_status" NOT NULL,
    "client_id" "uuid",
    "proceso_actual" "text",
    "assigned_machine_id" "uuid",
    "flag_ord" boolean DEFAULT false NOT NULL,
    "flag_pro" boolean DEFAULT false NOT NULL,
    "flag_vbp" boolean DEFAULT false NOT NULL,
    "flag_plan" boolean DEFAULT false NOT NULL,
    "flag_paper_arrived" boolean DEFAULT false NOT NULL,
    "product_image_url" "text",
    "is_partial" boolean DEFAULT false NOT NULL,
    "split_group_id" "uuid",
    "split_label" "text",
    "template_id" "uuid",
    "production_detail" "jsonb",
    "salesman_id" "uuid",
    "vb_id" "uuid",
    "share_token" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sin_arte" boolean DEFAULT false NOT NULL,
    "ink_coverage" "text",
    "die_source" "text",
    "die_code" "text",
    "cliche_code" "text",
    "relieve_matrix_code" "text",
    "lamination_type" "text",
    "die_id" "uuid",
    "ajuste_minutes" integer,
    "route_steps" "text"[],
    "cancelled_at" timestamp with time zone,
    "cancel_reason" "text",
    "cancelled_by" "uuid",
    CONSTRAINT "ots_ajuste_minutes_check" CHECK ((("ajuste_minutes" IS NULL) OR (("ajuste_minutes" >= 0) AND ("ajuste_minutes" <= 600)))),
    CONSTRAINT "ots_calc_finish_hours_check" CHECK ((("calc_finish_hours" IS NULL) OR ("calc_finish_hours" >= (0)::numeric))),
    CONSTRAINT "ots_calc_ink_kg_check" CHECK ((("calc_ink_kg" IS NULL) OR ("calc_ink_kg" >= (0)::numeric))),
    CONSTRAINT "ots_calc_plates_check" CHECK ((("calc_plates" IS NULL) OR ("calc_plates" >= 0))),
    CONSTRAINT "ots_calc_print_hours_check" CHECK ((("calc_print_hours" IS NULL) OR ("calc_print_hours" >= (0)::numeric))),
    CONSTRAINT "ots_calc_sheets_check" CHECK ((("calc_sheets" IS NULL) OR ("calc_sheets" >= 0))),
    CONSTRAINT "ots_calc_substrate_kg_check" CHECK ((("calc_substrate_kg" IS NULL) OR ("calc_substrate_kg" >= (0)::numeric))),
    CONSTRAINT "ots_cancelada_con_motivo" CHECK ((("cancelled_at" IS NULL) OR ("length"("btrim"(COALESCE("cancel_reason", ''::"text"))) >= 5))),
    CONSTRAINT "ots_die_source_valido" CHECK ((("die_source" IS NULL) OR ("die_source" = ANY (ARRAY['nuevo'::"text", 'existente'::"text"])))),
    CONSTRAINT "ots_grammage_gsm_check" CHECK ((("grammage_gsm" IS NULL) OR ("grammage_gsm" > 0))),
    CONSTRAINT "ots_height_cm_check" CHECK ((("height_cm" IS NULL) OR ("height_cm" >= (0)::numeric))),
    CONSTRAINT "ots_ink_coverage_check" CHECK ((("ink_coverage" IS NULL) OR ("ink_coverage" = ANY (ARRAY['light'::"text", 'medium'::"text", 'heavy'::"text"])))),
    CONSTRAINT "ots_lamination_type_valido" CHECK ((("lamination_type" IS NULL) OR ("lamination_type" = ANY (ARRAY['brillante'::"text", 'mate'::"text", 'soft_touch'::"text"])))),
    CONSTRAINT "ots_route_steps_validas" CHECK ((("route_steps" IS NULL) OR (("cardinality"("route_steps") > 0) AND ("route_steps" <@ ARRAY['corte_inicial'::"text", 'offset'::"text", 'digital'::"text", 'laminado'::"text", 'troquelado'::"text", 'corte_final'::"text", 'desglose'::"text", 'plegado'::"text", 'terminaciones'::"text", 'tercerizado'::"text", 'revision_etiquetas'::"text", 'embalaje'::"text", 'despacho'::"text"])))),
    CONSTRAINT "ots_width_cm_check" CHECK ((("width_cm" IS NULL) OR ("width_cm" >= (0)::numeric)))
);


ALTER TABLE "public"."ots" OWNER TO "postgres";


COMMENT ON COLUMN "public"."ots"."client_id" IS 'FK al maestro de clientes. Rellenada por calce exacto de nombre en 2026-08. `client_name` se conserva como el texto que escribió el vendedor; cuando ambos existen, manda client_id.';



COMMENT ON COLUMN "public"."ots"."proceso_actual" IS 'Free-text supervisor note for the current production step (e.g. TROQ/PEGI PAQ 13.000 ENT)';



COMMENT ON COLUMN "public"."ots"."assigned_machine_id" IS 'Specific physical machine (MAQ) currently processing this OT';



COMMENT ON COLUMN "public"."ots"."flag_ord" IS 'Order confirmed by sales';



COMMENT ON COLUMN "public"."ots"."flag_pro" IS 'Proof/prepress completed';



COMMENT ON COLUMN "public"."ots"."flag_vbp" IS 'Visto Bueno — client sign-off received';



COMMENT ON COLUMN "public"."ots"."flag_plan" IS 'Scheduled into production plan';



COMMENT ON COLUMN "public"."ots"."flag_paper_arrived" IS 'Physical paper arrived in warehouse — job is runnable';



COMMENT ON COLUMN "public"."ots"."production_detail" IS 'Full OT production bundle captured by the unified wizard (montaje, finishing, machine, tapas, pliegos, admin, work_category). Replaces the prior per-browser localStorage stash.';



COMMENT ON COLUMN "public"."ots"."share_token" IS 'Public tracker token (/track/[share_token]). Regenerate to revoke shared links. Never expose the primary key instead.';



COMMENT ON COLUMN "public"."ots"."sin_arte" IS 'true = la OT se creó declarando que aún no hay arte/imagen. Visible en la UI hasta que se adjunte; la creación sin imagen y sin esta bandera se rechaza.';



COMMENT ON COLUMN "public"."ots"."ink_coverage" IS 'Clase de cobertura del arte (light|medium|heavy). Multiplica el consumo de tinta en el motor de costeo junto con la absorbencia del sustrato. Viaja desde el Visto Bueno (auditoría 2026-07).';



COMMENT ON COLUMN "public"."ots"."die_source" IS 'Troquel nuevo o existente. Nuevo = ~$320.000 y dos semanas: hay que saberlo en Pre-Prensa, no en Compra de Papel.';



COMMENT ON COLUMN "public"."ots"."die_code" IS 'Identificación física del troquel en la estantería. Sin esto, «el del año pasado» no lo encuentra nadie.';



COMMENT ON COLUMN "public"."ots"."ajuste_minutes" IS 'Corrección del ajuste por pasada para este trabajo, fijada desde el Cronograma. Manda sobre la máquina y lo medido.';



COMMENT ON COLUMN "public"."ots"."route_steps" IS 'Las etapas por las que pasa la OT (claves de PLAN_STEPS, production-route.ts), declaradas al crearla. NULL = OT anterior a 20261111130000: la ruta se deduce de su ficha. El papel sale de bodega al entrar a la primera.';



COMMENT ON COLUMN "public"."ots"."cancelled_at" IS 'Cuándo se canceló la OT. NULL = vigente. La OT conserva su `status`: dice hasta dónde llegó el trabajo.';



COMMENT ON COLUMN "public"."ots"."cancel_reason" IS 'Por qué se canceló. Obligatorio al cancelar.';



COMMENT ON COLUMN "public"."ots"."cancelled_by" IS 'Quién la canceló (auth.users.id).';



CREATE OR REPLACE FUNCTION "public"."replace_ot_operations"("p_ot_id" "uuid", "p_operations" "jsonb") RETURNS "public"."ots"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_subtotal   NUMERIC(12,2);
  v_margin     NUMERIC(12,2);
  v_increment  NUMERIC(12,2);
  v_commission NUMERIC(12,2);
  v_total      NUMERIC(12,2);
  v_margin_pct     NUMERIC;
  v_increment_pct  NUMERIC;
  v_commission_pct NUMERIC;
  v_quantity   NUMERIC;
  v_row public.ots;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.ots WHERE id = p_ot_id) THEN
    RAISE EXCEPTION 'No existe esa OT.';
  END IF;

  DELETE FROM public.ot_operations WHERE ot_id = p_ot_id;

  INSERT INTO public.ot_operations (ot_id, category, name, unit, quantity, unit_cost, sort_order, is_manual)
  SELECT
    p_ot_id,
    (r->>'category')::public.ot_operation_category,
    r->>'name',
    COALESCE(r->>'unit', 'unit'),
    COALESCE((r->>'quantity')::numeric, 0),
    COALESCE((r->>'unit_cost')::numeric, 0),
    COALESCE((r->>'sort_order')::int, 0),
    COALESCE((r->>'is_manual')::boolean, false)
  FROM jsonb_array_elements(p_operations) AS r;

  SELECT margin_pct, increment_pct, commission_pct, quantity
    INTO v_margin_pct, v_increment_pct, v_commission_pct, v_quantity
    FROM public.ots WHERE id = p_ot_id;

  SELECT COALESCE(SUM(total_cost), 0) INTO v_subtotal
    FROM public.ot_operations WHERE ot_id = p_ot_id;

  v_margin     := ROUND(v_subtotal * COALESCE(v_margin_pct, 0) / 100, 2);
  v_increment  := ROUND((v_subtotal + v_margin) * COALESCE(v_increment_pct, 0) / 100, 2);
  v_commission := ROUND((v_subtotal + v_margin + v_increment) * COALESCE(v_commission_pct, 0) / 100, 2);
  v_total      := v_subtotal + v_margin + v_increment + v_commission;

  UPDATE public.ots
  SET subtotal = v_subtotal,
      margin_amount = v_margin,
      increment_amount = v_increment,
      commission_amount = v_commission,
      total_price = v_total,
      unit_price = CASE WHEN COALESCE(v_quantity, 0) > 0 THEN ROUND(v_total / v_quantity, 4) ELSE 0 END,
      updated_at = now()
  WHERE id = p_ot_id
  RETURNING * INTO v_row;

  RETURN v_row;
END;
$$;


ALTER FUNCTION "public"."replace_ot_operations"("p_ot_id" "uuid", "p_operations" "jsonb") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."replace_ot_operations"("p_ot_id" "uuid", "p_operations" "jsonb") IS 'Único camino que debe recalcular el precio de una OT desde sus operaciones: borra e
   inserta el set completo y recalcula subtotal/margen/incremento/comisión/total en la misma
   transacción. Nada más debe tocar ot_operations y esperar que el precio lo siga solo -- esa
   confianza implícita (un trigger por-fila) es lo que causó el bug de $1.147.500 a $0.';



CREATE TABLE IF NOT EXISTS "public"."ot_role_transitions" (
    "role" "text" NOT NULL,
    "to_status" "text" NOT NULL
);


ALTER TABLE "public"."ot_role_transitions" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_role_transitions" IS 'A qué estados puede mover una OT cada rol. Semántica todo-o-nada: si esta tabla tiene
   alguna fila, ES el mapa completo (un rol sin fila acá no puede mover a ningún estado); si
   está vacía, la app usa el default hardcodeado en ot-state-machine.ts como red de
   seguridad. Ver loadRoleAccess() en src/lib/transition-rules.ts.';



CREATE OR REPLACE FUNCTION "public"."replace_role_transitions"("p_rows" "jsonb") RETURNS SETOF "public"."ot_role_transitions"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
BEGIN
  DELETE FROM public.ot_role_transitions WHERE true;

  INSERT INTO public.ot_role_transitions (role, to_status)
  SELECT DISTINCT r->>'role', r->>'to_status'
  FROM jsonb_array_elements(p_rows) AS r;

  RETURN QUERY SELECT * FROM public.ot_role_transitions;
END;
$$;


ALTER FUNCTION "public"."replace_role_transitions"("p_rows" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."reservar_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid" DEFAULT NULL::"uuid") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_lot   public.inventory_lots%ROWTYPE;
  v_ot    public.ots%ROWTYPE;
  v_libre NUMERIC;
  v_vence TIMESTAMPTZ;
  v_id    UUID;
BEGIN
  SELECT * INTO v_lot FROM inventory_lots WHERE id = p_lot_id FOR UPDATE;
  IF v_lot.id IS NULL THEN
    RAISE EXCEPTION 'No existe ese lote.';
  END IF;
  IF v_lot.blocked_reason IS NOT NULL THEN
    RAISE EXCEPTION 'El lote % está retenido: %', v_lot.lot_number, v_lot.blocked_reason;
  END IF;

  SELECT * INTO v_ot FROM ots WHERE id = p_ot_id;
  IF v_ot.id IS NULL THEN
    RAISE EXCEPTION 'No existe esa OT.';
  END IF;

  IF p_quantity IS NULL OR p_quantity <= 0 THEN
    RAISE EXCEPTION 'Cantidad inválida.';
  END IF;

  SELECT COALESCE(v_lot.quantity_available, 0) - COALESCE(SUM(quantity), 0)
    INTO v_libre
    FROM inventory_reservations
   WHERE lot_id = p_lot_id AND status = 'activa' AND expires_at > now()
     AND ot_id <> p_ot_id;

  IF v_libre < p_quantity THEN
    RAISE EXCEPTION
      'El lote % tiene % pliegos libres: el resto está comprometido con otras órdenes.',
      v_lot.lot_number, round(GREATEST(v_libre, 0))::BIGINT;
  END IF;

  v_vence := GREATEST(
    COALESCE(v_ot.deadline::timestamptz, now()) + INTERVAL '7 days',
    now() + INTERVAL '7 days'
  );

  INSERT INTO inventory_reservations (lot_id, ot_id, quantity, expires_at, created_by)
  VALUES (p_lot_id, p_ot_id, p_quantity, v_vence, p_by)
  ON CONFLICT (ot_id, lot_id) WHERE status = 'activa'
  DO UPDATE SET quantity = EXCLUDED.quantity, expires_at = EXCLUDED.expires_at
  RETURNING id INTO v_id;

  RETURN jsonb_build_object(
    'id', v_id, 'lot_number', v_lot.lot_number, 'ot_number', v_ot.ot_number,
    'quantity', p_quantity, 'expires_at', v_vence
  );
END;
$$;


ALTER FUNCTION "public"."reservar_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_hr_document_remind_on"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.expires_on IS NOT NULL THEN
    NEW.remind_on := NEW.expires_on - (NEW.reminder_days_before || ' days')::INTERVAL;
  ELSE
    NEW.remind_on := NULL;
  END IF;

  IF NEW.expires_on IS NOT NULL AND NEW.expires_on < CURRENT_DATE THEN
    NEW.status := 'expired';
  ELSIF NEW.status = 'expired' AND (NEW.expires_on IS NULL OR NEW.expires_on >= CURRENT_DATE) THEN
    NEW.status := 'active';
  END IF;

  IF NEW.created_by IS NULL THEN
    NEW.created_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."set_hr_document_remind_on"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_leave_request_audit_fields"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.requested_by IS NULL THEN
      NEW.requested_by := auth.uid();
    END IF;
  END IF;

  IF NEW.status = 'approved' AND (TG_OP = 'INSERT' OR OLD.status IS DISTINCT FROM NEW.status) THEN
    IF NEW.approved_by IS NULL THEN
      NEW.approved_by := auth.uid();
    END IF;
    NEW.approved_at := COALESCE(NEW.approved_at, now());
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."set_leave_request_audit_fields"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END; $$;


ALTER FUNCTION "public"."set_updated_at"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) RETURNS numeric
    LANGUAGE "sql" IMMUTABLE
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
  SELECT GREATEST(
    (EXTRACT(EPOCH FROM (p_end - p_start)) / 3600.0
      + CASE WHEN p_end <= p_start THEN 24 ELSE 0 END)
    - COALESCE(p_break_minutes, 0) / 60.0,
    0
  )::NUMERIC;
$$;


ALTER FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) OWNER TO "postgres";


COMMENT ON FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) IS 'Horas pagadas de un turno: de inicio a fin (cruzando la medianoche si hace falta) menos la pausa no pagada.';



CREATE OR REPLACE FUNCTION "public"."split_ot"("p_ot_id" "uuid", "p_advance_quantity" numeric, "p_target_status" "public"."ot_status") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $_$
DECLARE
  v_parent          public.ots%ROWTYPE;
  v_group_id        uuid;
  v_parent_label    text;
  v_max_label       text;
  v_new_label       text;
  v_base_number     text;
  v_new_number      text;
  v_remaining       numeric;
  v_new_id          uuid;
  -- Reparto de precio: el fragmento se lleva su proporción exacta de
  -- cantidad; el padre se lleva el resto, calculado por resta y no por su
  -- propia proporción redondeada, así la suma nunca se desvía del original.
  v_share_fragment  numeric;
  v_subtotal_frag   numeric;
  v_total_frag      numeric;
  v_margin_amt_frag numeric;
  v_incr_amt_frag   numeric;
  v_comm_amt_frag   numeric;
BEGIN
  -- Lock the parent row for the duration of the transaction.
  SELECT * INTO v_parent FROM public.ots WHERE id = p_ot_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'OT not found' USING ERRCODE = 'no_data_found';
  END IF;

  IF p_advance_quantity <= 0 OR p_advance_quantity >= v_parent.quantity THEN
    RAISE EXCEPTION 'advance_quantity must be greater than 0 and less than the OT total quantity (%).', v_parent.quantity
      USING ERRCODE = 'check_violation';
  END IF;

  v_remaining := v_parent.quantity - p_advance_quantity;

  -- Establish / reuse the split group and compute the next label.
  IF v_parent.split_group_id IS NULL THEN
    v_group_id     := gen_random_uuid();
    v_parent_label := 'A';
    v_new_label    := 'B';
  ELSE
    v_group_id     := v_parent.split_group_id;
    v_parent_label := COALESCE(v_parent.split_label, 'A');

    -- Lock every fragment in the group so concurrent splits serialise on label
    -- generation; the ot_number UNIQUE index is the ultimate safety net.
    PERFORM 1 FROM public.ots WHERE split_group_id = v_group_id FOR UPDATE;

    SELECT MAX(split_label) INTO v_max_label
    FROM public.ots
    WHERE split_group_id = v_group_id;

    v_max_label := COALESCE(v_max_label, v_parent_label);
    v_new_label := chr(ascii(v_max_label) + 1);
  END IF;

  IF v_new_label > 'Z' THEN
    RAISE EXCEPTION 'Split limit reached (maximum 26 fragments per order).'
      USING ERRCODE = 'check_violation';
  END IF;

  -- Base number = parent number without any trailing "-<LETTER>" suffix, so
  -- splitting a fragment (e.g. OT-100-B) yields OT-100-C, not OT-100-B-C.
  v_base_number := regexp_replace(v_parent.ot_number, '-[A-Z]$', '');
  v_new_number  := v_base_number || '-' || v_new_label;

  -- ── El reparto de precio ────────────────────────────────────────────────
  v_share_fragment := p_advance_quantity / v_parent.quantity;

  v_subtotal_frag   := ROUND(COALESCE(v_parent.subtotal, 0)          * v_share_fragment);
  v_total_frag      := ROUND(COALESCE(v_parent.total_price, 0)       * v_share_fragment);
  v_margin_amt_frag := ROUND(COALESCE(v_parent.margin_amount, 0)     * v_share_fragment);
  v_incr_amt_frag   := ROUND(COALESCE(v_parent.increment_amount, 0)  * v_share_fragment);
  v_comm_amt_frag   := ROUND(COALESCE(v_parent.commission_amount, 0) * v_share_fragment);

  -- 1. Shrink the parent and stamp its group membership. Its money columns
  --    become "original minus fragment" — the exact remainder, not its own
  --    independently-rounded share — so parent + fragment always reconstructs
  --    the pre-split total to the peso.
  UPDATE public.ots
  SET quantity          = v_remaining,
      is_partial        = true,
      split_group_id    = v_group_id,
      split_label       = v_parent_label,
      subtotal          = COALESCE(v_parent.subtotal, 0)          - v_subtotal_frag,
      total_price       = COALESCE(v_parent.total_price, 0)       - v_total_frag,
      margin_amount     = COALESCE(v_parent.margin_amount, 0)     - v_margin_amt_frag,
      increment_amount  = COALESCE(v_parent.increment_amount, 0)  - v_incr_amt_frag,
      commission_amount = COALESCE(v_parent.commission_amount, 0) - v_comm_amt_frag
      -- unit_price no cambia: total_price/quantity es invariante bajo un
      -- reparto proporcional exacto.
  WHERE id = p_ot_id;

  -- 2. Insert the advancing fragment, copying every spec column from the parent
  --    and overriding identity / quantity / status / split metadata / price.
  v_new_id := gen_random_uuid();

  INSERT INTO public.ots (
    id, ot_number, quantity, status, is_partial, split_group_id, split_label,
    completed_at,
    client_id, client_name, description, deadline, priority, priority_level,
    product_name, product_type, product_image_url,
    width_cm, height_cm, grammage_gsm,
    color_front, color_back, pantone_colors,
    substrate_type, substrate_brand, substrate_supplier,
    finish_troquelado, finish_plegado, finish_pegado, finish_laminado,
    finish_barniz, finish_relieve, finish_perforado, finish_hot_stamping,
    finish_uv_localizado, finish_numeracion,
    flag_ord, flag_paper_arrived, flag_plan, flag_pro, flag_vbp,
    calc_sheets, calc_substrate_kg, calc_ink_kg, calc_plates,
    calc_print_hours, calc_finish_hours,
    subtotal, margin_pct, margin_amount, increment_pct, increment_amount,
    commission_pct, commission_amount, total_price, unit_price,
    assigned_machine_id, proceso_actual,
    template_id, created_by, notes
  )
  VALUES (
    v_new_id, v_new_number, p_advance_quantity, p_target_status, true, v_group_id, v_new_label,
    NULL,
    v_parent.client_id, v_parent.client_name, v_parent.description, v_parent.deadline, v_parent.priority, v_parent.priority_level,
    v_parent.product_name, v_parent.product_type, v_parent.product_image_url,
    v_parent.width_cm, v_parent.height_cm, v_parent.grammage_gsm,
    v_parent.color_front, v_parent.color_back, v_parent.pantone_colors,
    v_parent.substrate_type, v_parent.substrate_brand, v_parent.substrate_supplier,
    v_parent.finish_troquelado, v_parent.finish_plegado, v_parent.finish_pegado, v_parent.finish_laminado,
    v_parent.finish_barniz, v_parent.finish_relieve, v_parent.finish_perforado, v_parent.finish_hot_stamping,
    v_parent.finish_uv_localizado, v_parent.finish_numeracion,
    v_parent.flag_ord, v_parent.flag_paper_arrived, v_parent.flag_plan, v_parent.flag_pro, v_parent.flag_vbp,
    v_parent.calc_sheets, v_parent.calc_substrate_kg, v_parent.calc_ink_kg, v_parent.calc_plates,
    v_parent.calc_print_hours, v_parent.calc_finish_hours,
    v_subtotal_frag, v_parent.margin_pct, v_margin_amt_frag, v_parent.increment_pct, v_incr_amt_frag,
    v_parent.commission_pct, v_comm_amt_frag, v_total_frag, v_parent.unit_price,
    v_parent.assigned_machine_id, v_parent.proceso_actual,
    v_parent.template_id, v_parent.created_by, v_parent.notes
  );

  RETURN jsonb_build_object(
    'original', jsonb_build_object(
      'id', p_ot_id, 'quantity', v_remaining, 'split_label', v_parent_label,
      'total_price', COALESCE(v_parent.total_price, 0) - v_total_frag
    ),
    'split',    jsonb_build_object(
      'id', v_new_id, 'ot_number', v_new_number, 'quantity', p_advance_quantity,
      'status', p_target_status, 'split_label', v_new_label, 'total_price', v_total_frag
    ),
    'split_group_id', v_group_id
  );
END;
$_$;


ALTER FUNCTION "public"."split_ot"("p_ot_id" "uuid", "p_advance_quantity" numeric, "p_target_status" "public"."ot_status") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."sync_inventory_lot_quantities"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_delta       NUMERIC(12,3);
  v_item_id     UUID;
  v_lot_item_id UUID;
  v_direction   TEXT;
  v_ajena       NUMERIC(14,2);
BEGIN
  IF NEW.lot_id IS NULL THEN
    RAISE EXCEPTION 'Inventory transaction requires lot_id for traceability.';
  END IF;

  -- Bloquea la fila del lote ANTES de mirar reservas o saldo: es lo que hace
  -- que el chequeo de abajo (y el UPDATE de más abajo) vean el estado real,
  -- no uno que otro movimiento concurrente todavía no terminó de escribir.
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

  -- ── La reserva, para CUALQUIER salida ────────────────────────────────────
  --
  -- `consumir_lote()` ya resta su PROPIA reserva antes de llegar acá (la
  -- consume, no la pisa) — por eso se excluye `NEW.work_order_id` del cálculo
  -- de lo ajeno. Un movimiento sin OT (un ajuste que no dice para quién es)
  -- no puede excluir nada: si el lote tiene algo reservado, todo lo reservado
  -- cuenta como ajeno.
  IF v_direction = 'out' THEN
    SELECT COALESCE(SUM(quantity), 0) INTO v_ajena
      FROM public.inventory_reservations
     WHERE lot_id = NEW.lot_id
       AND status = 'activa'
       AND expires_at > now()
       AND (NEW.work_order_id IS NULL OR ot_id <> NEW.work_order_id);

    IF v_ajena > 0 THEN
      PERFORM 1 FROM public.inventory_lots
       WHERE id = NEW.lot_id
         AND quantity_available - v_ajena >= NEW.quantity;

      IF NOT FOUND THEN
        RAISE EXCEPTION
          'Lot % has % committed to other work orders; this movement would consume reserved material.',
          NEW.lot_id, v_ajena;
      END IF;
    END IF;
  END IF;

  v_delta := CASE WHEN v_direction = 'in' THEN NEW.quantity ELSE -NEW.quantity END;

  UPDATE public.inventory_lots
  SET quantity_available = quantity_available + v_delta
  WHERE id = NEW.lot_id
    AND quantity_available + v_delta >= 0;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Insufficient stock in lot % for quantity %.', NEW.lot_id, NEW.quantity;
  END IF;

  IF NEW.created_by IS NULL THEN
    NEW.created_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."sync_inventory_lot_quantities"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."sync_inventory_lot_quantities"() IS 'Único escritor de inventory_lots.quantity_available. Bloquea la fila del lote, rechaza una salida
   que comería stock reservado por OTRA OT (inventory_reservations), y sólo entonces aplica el delta.
   Vale para todo insert en inventory_stock_transactions, venga de consumir_lote() o de la ruta manual
   de movimientos — la regla vive acá una sola vez.';



CREATE OR REPLACE FUNCTION "public"."sync_machine_usage_counter"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
BEGIN
  UPDATE public.machines
     SET usage_counter = NEW.reading,
         usage_counter_updated_at = NEW.read_at
   WHERE id = NEW.machine_id
     AND (usage_counter_updated_at IS NULL OR NEW.read_at >= usage_counter_updated_at);
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."sync_machine_usage_counter"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."sync_ot_completed_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  IF NEW.status = 'completed' AND (OLD.status IS DISTINCT FROM 'completed') THEN
    NEW.completed_at := COALESCE(NEW.completed_at, now());
  ELSIF NEW.status <> 'completed' AND OLD.status = 'completed' THEN
    NEW.completed_at := NULL;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."sync_ot_completed_at"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."sync_purchase_ledger"("p_purchase_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_p      public.purchases%ROWTYPE;
  v_net    NUMERIC;
  v_factor NUMERIC;
BEGIN
  SELECT * INTO v_p FROM public.purchases WHERE id = p_purchase_id;
  IF v_p.id IS NULL THEN RETURN; END IF;

  DELETE FROM public.ot_cost_lines WHERE ref_type = 'oc' AND ref_id = p_purchase_id;

  -- La factura conciliada es el precio REAL del material. Corrige los lotes
  -- de esta OC (tengan o no OT) y, por el trigger, cada consumo ya hecho de
  -- ellos. El neto, porque la OC se emite neta: el IVA es crédito fiscal, no
  -- costo del trabajo.
  SELECT COALESCE(net, amount) INTO v_net
    FROM public.purchase_invoices
   WHERE purchase_id = p_purchase_id AND status IN ('matched', 'paid')
   ORDER BY matched_at DESC NULLS LAST, created_at DESC
   LIMIT 1;

  IF v_net IS NOT NULL AND COALESCE(v_p.total_cost, 0) > 0 THEN
    v_factor := v_net / v_p.total_cost;
    UPDATE public.inventory_lots
       SET unit_cost = round(oc_unit_cost * v_factor, 4)
     WHERE purchase_id = p_purchase_id
       AND oc_unit_cost IS NOT NULL
       AND unit_cost IS DISTINCT FROM round(oc_unit_cost * v_factor, 4);
    UPDATE public.inventory_stock_transactions t
       SET unit_cost = l.unit_cost
      FROM public.inventory_lots l
     WHERE l.id = t.lot_id AND l.purchase_id = p_purchase_id
       AND t.unit_cost IS DISTINCT FROM l.unit_cost;
  END IF;

  -- Una OC emitida y no recibida es plata comprometida para su OT: se ve en el
  -- carril 'committed', no en el real. Al recibirse pasa a bodega y deja de
  -- estar comprometida; a la OT llega cuando se consume.
  IF v_p.ot_id IS NOT NULL AND v_p.status = 'sent' THEN
    INSERT INTO public.ot_cost_lines
      (ot_id, kind, category, source, description, quantity, unit, unit_cost, ref_type, ref_id, occurred_at)
    VALUES
      (v_p.ot_id, 'committed', 'material', 'purchase',
       COALESCE(v_p.oc_number, 'OC') || ' — ' || COALESCE(v_p.supplier, ''),
       1, 'OC', COALESCE(v_p.total_cost, 0), 'oc', p_purchase_id, now());
  END IF;
END;
$$;


ALTER FUNCTION "public"."sync_purchase_ledger"("p_purchase_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."trg_audit_hr_sensitive_table_changes"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_old_data JSONB;
  v_new_data JSONB;
  v_record_id UUID;
  v_employee_id UUID;
BEGIN
  IF TG_OP = 'DELETE' THEN
    v_old_data := to_jsonb(OLD);
    v_new_data := NULL;
  ELSIF TG_OP = 'INSERT' THEN
    v_old_data := NULL;
    v_new_data := to_jsonb(NEW);
  ELSE
    v_old_data := to_jsonb(OLD);
    v_new_data := to_jsonb(NEW);
  END IF;

  v_record_id := NULLIF(COALESCE(v_new_data ->> 'id', v_old_data ->> 'id'), '')::UUID;
  v_employee_id := NULLIF(COALESCE(v_new_data ->> 'employee_id', v_old_data ->> 'employee_id'), '')::UUID;

  PERFORM public.log_hr_sensitive_audit_event(
    TG_TABLE_NAME,
    v_record_id,
    v_employee_id,
    TG_OP,
    v_old_data,
    v_new_data
  );

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."trg_audit_hr_sensitive_table_changes"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."trg_audit_leave_approval_changes"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
BEGIN
  IF (
    OLD.status IS DISTINCT FROM NEW.status
    OR OLD.approved_by IS DISTINCT FROM NEW.approved_by
    OR OLD.approved_at IS DISTINCT FROM NEW.approved_at
    OR OLD.review_notes IS DISTINCT FROM NEW.review_notes
  )
  AND NEW.status IN ('approved'::public.leave_request_status, 'rejected'::public.leave_request_status, 'cancelled'::public.leave_request_status)
  THEN
    PERFORM public.log_hr_sensitive_audit_event(
      'leave_requests',
      NEW.id,
      NEW.employee_id,
      'APPROVAL_UPDATE',
      to_jsonb(OLD),
      to_jsonb(NEW)
    );
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."trg_audit_leave_approval_changes"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_updated_at_column"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  BEGIN
    NEW.updated_at = now();
  EXCEPTION
    WHEN undefined_column THEN
      NULL;
  END;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."update_updated_at_column"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."validate_compensation_contract_alignment"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_has_contract BOOLEAN;
BEGIN
  -- Check if employee has active contract at effective_from date
  SELECT EXISTS (
    SELECT 1 FROM public.employment_contracts
    WHERE employee_id = NEW.employee_id
      AND start_date <= NEW.effective_from
      AND (end_date IS NULL OR end_date >= NEW.effective_from)
  ) INTO v_has_contract;
  
  IF NOT v_has_contract THEN
    RAISE WARNING 'Compensation rate set for employee % starting % but no employment contract exists for that date',
      NEW.employee_id, NEW.effective_from;
  END IF;
  
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."validate_compensation_contract_alignment"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."validate_compensation_contract_alignment"() IS 'Trigger function to warn when compensation rates are set without corresponding employment contracts';



CREATE OR REPLACE FUNCTION "public"."validate_contract_coverage"("p_employee_id" "uuid", "p_from_date" "date", "p_to_date" "date") RETURNS TABLE("has_complete_coverage" boolean, "days_with_coverage" integer, "days_expected" integer, "coverage_gaps" "jsonb")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'pg_temp'
    AS $$
DECLARE
  v_days_covered INTEGER;
  v_days_expected INTEGER;
  v_gaps JSONB := '[]'::jsonb;
  v_date DATE;
  v_has_contract BOOLEAN;
  v_gap_start DATE := NULL;
BEGIN
  v_days_expected := (p_to_date - p_from_date) + 1;
  v_days_covered := 0;
  
  -- Check each day in range
  FOR v_date IN 
    SELECT generate_series::date 
    FROM generate_series(p_from_date, p_to_date, '1 day'::interval)
  LOOP
    SELECT EXISTS (
      SELECT 1 FROM public.employment_contracts
      WHERE employee_id = p_employee_id
        AND start_date <= v_date
        AND (end_date IS NULL OR end_date >= v_date)
    ) INTO v_has_contract;
    
    IF v_has_contract THEN
      v_days_covered := v_days_covered + 1;
      
      -- End any ongoing gap
      IF v_gap_start IS NOT NULL THEN
        v_gaps := v_gaps || jsonb_build_object(
          'start_date', v_gap_start,
          'end_date', v_date - 1,
          'days', v_date - v_gap_start
        );
        v_gap_start := NULL;
      END IF;
    ELSE
      -- Start new gap if not already in one
      IF v_gap_start IS NULL THEN
        v_gap_start := v_date;
      END IF;
    END IF;
  END LOOP;
  
  -- Close any open gap
  IF v_gap_start IS NOT NULL THEN
    v_gaps := v_gaps || jsonb_build_object(
      'start_date', v_gap_start,
      'end_date', p_to_date,
      'days', (p_to_date - v_gap_start) + 1
    );
  END IF;
  
  RETURN QUERY SELECT 
    (v_days_covered = v_days_expected)::boolean,
    v_days_covered,
    v_days_expected,
    v_gaps;
END;
$$;


ALTER FUNCTION "public"."validate_contract_coverage"("p_employee_id" "uuid", "p_from_date" "date", "p_to_date" "date") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."validate_contract_coverage"("p_employee_id" "uuid", "p_from_date" "date", "p_to_date" "date") IS 'Validates continuous contract coverage for a date range. Returns gaps if any exist. Useful for payroll verification.';



CREATE OR REPLACE FUNCTION "public"."validate_worker_assignment_compliance"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
  v_employee_id UUID;
  v_contract public.employment_contracts;
  v_shift public.shifts;
  v_shift_start TIMESTAMPTZ;
  v_shift_end TIMESTAMPTZ;
  v_shift_hours NUMERIC;
  v_daily_hours NUMERIC;
  v_weekly_hours NUMERIC;
  v_week_start DATE;
  v_week_end DATE;
  v_overtime_hours NUMERIC;
  v_prev_end TIMESTAMPTZ;
  v_next_start TIMESTAMPTZ;
  v_rest_hours NUMERIC;
BEGIN
  -- La identidad es `employees.id` y nada más. El puente hacia la vieja tabla
  -- `workers` se retiró con ella.
  v_employee_id := NEW.employee_id;

  IF v_employee_id IS NULL THEN
    RAISE EXCEPTION 'La asignación necesita un empleado válido (employee_id).';
  END IF;

  SELECT * INTO v_shift
  FROM public.shifts
  WHERE id = NEW.shift_id;

  IF v_shift IS NULL THEN
    RAISE EXCEPTION 'El turno % no existe.', NEW.shift_id;
  END IF;

  SELECT * INTO v_contract
  FROM public.get_contract_at_date(v_employee_id, NEW.date);

  -- Sin contrato no se bloquea la asignación: se puede programar a alguien que
  -- todavía no tiene papeles firmados. Las comprobaciones de cumplimiento sólo
  -- aplican cuando hay un contrato contra el cual comprobar.
  IF v_contract IS NULL THEN
    RETURN NEW;
  END IF;

  v_shift_start := (NEW.date + v_shift.start_time);
  v_shift_end := (NEW.date + v_shift.end_time);
  IF v_shift_end <= v_shift_start THEN
    v_shift_end := v_shift_end + INTERVAL '1 day';
  END IF;

  v_shift_hours := public.shift_paid_hours(v_shift.start_time, v_shift.end_time, v_shift.break_minutes);

  -- ── Tope diario ───────────────────────────────────────────────────────────
  -- Se cuentan las horas del TURNO, no las trabajadas: un turno de ocho horas
  -- ocupa el día aunque la persona haya estado dos. Por eso, en la práctica,
  -- nadie admite más de una asignación por día.

  SELECT COALESCE(SUM(public.shift_paid_hours(s.start_time, s.end_time, s.break_minutes)), 0)
  INTO v_daily_hours
  FROM public.worker_assignments a
  JOIN public.shifts s ON s.id = a.shift_id
  WHERE a.employee_id = v_employee_id
    AND a.date = NEW.date
    AND (TG_OP = 'INSERT' OR a.id <> NEW.id);

  v_daily_hours := v_daily_hours + v_shift_hours;
  IF v_daily_hours > v_contract.max_hours_per_day THEN
    RAISE EXCEPTION 'Excede las horas diarias del contrato: % h contra un tope de % h.',
      round(v_daily_hours, 2), round(v_contract.max_hours_per_day, 2);
  END IF;

  -- ── Tope semanal ──────────────────────────────────────────────────────────
  -- La semana es de lunes a domingo y NO se corta en el fin de mes.

  v_week_start := date_trunc('week', NEW.date)::date;
  v_week_end := (v_week_start + INTERVAL '6 days')::date;

  SELECT COALESCE(SUM(public.shift_paid_hours(s.start_time, s.end_time, s.break_minutes)), 0)
  INTO v_weekly_hours
  FROM public.worker_assignments a
  JOIN public.shifts s ON s.id = a.shift_id
  WHERE a.employee_id = v_employee_id
    AND a.date BETWEEN v_week_start AND v_week_end
    AND (TG_OP = 'INSERT' OR a.id <> NEW.id);

  v_weekly_hours := v_weekly_hours + v_shift_hours;
  IF v_weekly_hours > v_contract.max_hours_per_week THEN
    RAISE EXCEPTION 'Excede las horas semanales del contrato: % h contra un tope de % h.',
      round(v_weekly_hours, 2), round(v_contract.max_hours_per_week, 2);
  END IF;

  -- ── Horas extra ───────────────────────────────────────────────────────────

  v_overtime_hours := GREATEST(0, v_weekly_hours - v_contract.base_hours_per_week);
  IF NOT v_contract.overtime_allowed AND v_overtime_hours > 0 THEN
    RAISE EXCEPTION 'El contrato no permite horas extra.';
  END IF;

  IF v_overtime_hours > v_contract.overtime_cap_hours_per_week THEN
    RAISE EXCEPTION 'Excede el tope de horas extra: % h contra un máximo de % h.',
      round(v_overtime_hours, 2), round(v_contract.overtime_cap_hours_per_week, 2);
  END IF;

  -- ── Descanso mínimo entre turnos ──────────────────────────────────────────

  SELECT MAX(
    CASE
      WHEN (a.date + s.end_time) <= (a.date + s.start_time)
        THEN (a.date + s.end_time) + INTERVAL '1 day'
      ELSE (a.date + s.end_time)
    END
  )
  INTO v_prev_end
  FROM public.worker_assignments a
  JOIN public.shifts s ON s.id = a.shift_id
  WHERE a.employee_id = v_employee_id
    AND (a.date < NEW.date OR (a.date = NEW.date AND s.start_time < v_shift.start_time))
    AND (TG_OP = 'INSERT' OR a.id <> NEW.id);

  IF v_prev_end IS NOT NULL THEN
    v_rest_hours := EXTRACT(EPOCH FROM (v_shift_start - v_prev_end)) / 3600.0;
    IF v_rest_hours < v_contract.minimum_rest_hours THEN
      RAISE EXCEPTION 'No se respeta el descanso mínimo entre turnos: % h contra las % h que pide el contrato.',
        round(v_rest_hours, 2), round(v_contract.minimum_rest_hours, 2);
    END IF;
  END IF;

  SELECT MIN(a.date + s.start_time)
  INTO v_next_start
  FROM public.worker_assignments a
  JOIN public.shifts s ON s.id = a.shift_id
  WHERE a.employee_id = v_employee_id
    AND (a.date > NEW.date OR (a.date = NEW.date AND s.start_time > v_shift.start_time))
    AND (TG_OP = 'INSERT' OR a.id <> NEW.id);

  IF v_next_start IS NOT NULL THEN
    v_rest_hours := EXTRACT(EPOCH FROM (v_next_start - v_shift_end)) / 3600.0;
    IF v_rest_hours < v_contract.minimum_rest_hours THEN
      RAISE EXCEPTION 'No se respeta el descanso mínimo entre turnos: % h contra las % h que pide el contrato.',
        round(v_rest_hours, 2), round(v_contract.minimum_rest_hours, 2);
    END IF;
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."validate_worker_assignment_compliance"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."validate_worker_assignment_compliance"() IS 'Topes de jornada por contrato. Cuenta las horas del TURNO, no las trabajadas, así que en la práctica una persona admite una asignación por día. Se limpió la referencia a worker_id, que quedó rota cuando se retiró la tabla workers (2026-08-02) y hacía fallar todo insert.';



CREATE TABLE IF NOT EXISTS "public"."app_settings" (
    "key" "text" NOT NULL,
    "value" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."app_settings" OWNER TO "postgres";


COMMENT ON TABLE "public"."app_settings" IS 'Key-value app settings (e.g. cost_overrun_threshold_pct). Read broadly, written by admin/manager.';



CREATE TABLE IF NOT EXISTS "public"."bulk_operation_jobs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "operation_type" "text" NOT NULL,
    "requested_by" "uuid" NOT NULL,
    "status" "public"."bulk_job_status" DEFAULT 'queued'::"public"."bulk_job_status" NOT NULL,
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "result" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone
);


ALTER TABLE "public"."bulk_operation_jobs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."capture_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "domain" "public"."capture_domain" NOT NULL,
    "event_type" "text" NOT NULL,
    "channel" "public"."capture_channel" DEFAULT 'whatsapp'::"public"."capture_channel" NOT NULL,
    "operator_phone" "text",
    "operator_name" "text",
    "operator_employee_id" "uuid",
    "ot_id" "uuid",
    "ot_number" "text",
    "item_id" "uuid",
    "lot_id" "uuid",
    "purchase_id" "uuid",
    "guide_id" "uuid",
    "raw_message" "text",
    "scanned_value" "text",
    "photo_url" "text",
    "message_timestamp" timestamp with time zone DEFAULT "now"() NOT NULL,
    "quantity" numeric(14,3),
    "unit" "text",
    "unit_cost" numeric(14,4),
    "elapsed_minutes" numeric,
    "parsed_data" "jsonb",
    "inferred_costs" "jsonb",
    "corrected_data" "jsonb",
    "corrected_costs" "jsonb",
    "status" "public"."capture_status" DEFAULT 'pending'::"public"."capture_status" NOT NULL,
    "review_comments" "text",
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "applied" boolean DEFAULT false NOT NULL,
    "applied_ref_type" "text",
    "applied_ref_id" "uuid",
    "legacy_table" "text",
    "legacy_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."capture_events" OWNER TO "postgres";


COMMENT ON TABLE "public"."capture_events" IS 'Unified human-capture spine (WhatsApp/QR/photo/manual) across all domains. Router: apply_capture_event(). Phase A backfills the two legacy whatsapp_*_logs tables.';



CREATE OR REPLACE VIEW "public"."capture_feed" WITH ("security_invoker"='true') AS
 SELECT "id",
    "domain",
    "event_type",
    "channel",
    "status",
    "applied",
    "operator_name",
    "operator_phone",
    "ot_id",
    "ot_number",
    "item_id",
    "quantity",
    "unit",
    "unit_cost",
    "raw_message",
    "message_timestamp",
    "reviewed_by",
    "reviewed_at",
    "created_at"
   FROM "public"."capture_events" "c";


ALTER VIEW "public"."capture_feed" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."certification_requirements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "material_category" "text",
    "min_days_valid_at_use" integer DEFAULT 0 NOT NULL,
    "override_role" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."certification_requirements" OWNER TO "postgres";


COMMENT ON TABLE "public"."certification_requirements" IS 'Qué exige cada familia de material. Se evalúa al recibir y al consumir — los dos momentos donde todavía se puede hacer algo.';



CREATE TABLE IF NOT EXISTS "public"."clients" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "rut" "text",
    "contact_name" "text",
    "phone" "text",
    "email" "text",
    "address" "text",
    "city" "text",
    "payment_terms" "text" DEFAULT '30 días'::"text",
    "notes" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "salesman_id" "uuid",
    "giro" "text",
    "region_code" "text",
    "comuna_code" "text"
);


ALTER TABLE "public"."clients" OWNER TO "postgres";


COMMENT ON TABLE "public"."clients" IS 'RLS activo y sin policies a propósito (20261014120000): se lee sólo por service-role desde rutas de API.';



COMMENT ON COLUMN "public"."clients"."giro" IS 'Giro (actividad principal) del cliente; obligatorio para emitir factura electrónica. Máx. 40 caracteres en el DTE.';



COMMENT ON COLUMN "public"."clients"."comuna_code" IS 'Código de comuna de 5 dígitos (ej. 13101) para el DTE.';



CREATE TABLE IF NOT EXISTS "public"."cost_catalog" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "category" "text" NOT NULL,
    "unit" "text" DEFAULT 'und'::"text" NOT NULL,
    "unit_cost" numeric(14,4) DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "catalog_key" "text"
);


ALTER TABLE "public"."cost_catalog" OWNER TO "postgres";


COMMENT ON TABLE "public"."cost_catalog" IS 'Shared cost catalog (rates for pricing). Was localStorage workshop_cost_center; lazily seeded from DEFAULT_COST_CENTER on first API read.';



COMMENT ON COLUMN "public"."cost_catalog"."catalog_key" IS 'Stable machine-readable identity for the costing resolver (rename-safe). Null for custom rows (name-matched as fallback).';



CREATE TABLE IF NOT EXISTS "public"."dies" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "product_type" "text",
    "width_cm" numeric(8,2),
    "height_cm" numeric(8,2),
    "cavities" integer DEFAULT 1 NOT NULL,
    "shelf_location" "text",
    "client_id" "uuid",
    "exclusive" boolean DEFAULT false NOT NULL,
    "acquisition_cost" numeric(14,2),
    "acquired_on" "date",
    "status" "text" DEFAULT 'activo'::"text" NOT NULL,
    "times_used" integer DEFAULT 0 NOT NULL,
    "last_used_at" timestamp with time zone,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "dies_status_valido" CHECK (("status" = ANY (ARRAY['activo'::"text", 'desgastado'::"text", 'dado_de_baja'::"text"])))
);


ALTER TABLE "public"."dies" OWNER TO "postgres";


COMMENT ON TABLE "public"."dies" IS 'El estante de troqueles. Herramienta física, cara y reutilizable: el primer trabajo la paga y los siguientes la usan gratis.';



COMMENT ON COLUMN "public"."dies"."times_used" IS 'Cuántos trabajos la usaron. No es estadística: es el denominador con el que se amortiza.';



CREATE SEQUENCE IF NOT EXISTS "public"."gd_number_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."gd_number_seq" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."dispatch_guides" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "guide_number" "text" DEFAULT ('GD-'::"text" || "lpad"(("nextval"('"public"."gd_number_seq"'::"regclass"))::"text", 5, '0'::"text")) NOT NULL,
    "ot_id" "uuid",
    "client_id" "uuid",
    "client_name" "text",
    "quantity" integer DEFAULT 0 NOT NULL,
    "dispatch_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "carrier" "text",
    "vehicle_plate" "text",
    "received_by" "text",
    "status" "public"."dispatch_status" DEFAULT 'dispatched'::"public"."dispatch_status" NOT NULL,
    "invoice_id" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "dte_type" smallint,
    "dte_status" "public"."dte_status" DEFAULT 'not_sent'::"public"."dte_status" NOT NULL,
    "dte_provider" "text",
    "dte_provider_id" "text",
    "dte_folio" "text",
    "dte_idempotency_key" "uuid",
    "dte_errors" "jsonb",
    "dte_sent_at" timestamp with time zone,
    "dte_checked_at" timestamp with time zone,
    "carrier_rut" "text",
    "driver_rut" "text",
    "driver_name" "text",
    "destination_comuna_code" "text"
);


ALTER TABLE "public"."dispatch_guides" OWNER TO "postgres";


COMMENT ON TABLE "public"."dispatch_guides" IS 'Guía de Despacho: a (possibly partial) shipment of an OT to its client. Forward FSSC traceability OT→client.';



CREATE TABLE IF NOT EXISTS "public"."domain_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "event_type" "text" NOT NULL,
    "ot_id" "uuid",
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "actor_id" "uuid",
    "actor_role" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."domain_events" OWNER TO "postgres";


COMMENT ON TABLE "public"."domain_events" IS 'Bitácora de eventos de dominio. Best-effort: quien emite (ver emitDomainEvent()) no
   deshace su operación si esto falla -- la fuente de verdad del estado de una OT sigue
   siendo ots.status / ot_status_history, esto es el rastro para quien necesite reaccionar.';



CREATE TABLE IF NOT EXISTS "public"."employee_incentives" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "incentive_rule_id" "uuid",
    "awarded_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "period_start" "date",
    "period_end" "date",
    "amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "currency_code" "text" DEFAULT 'USD'::"text" NOT NULL,
    "status" "public"."incentive_award_status" DEFAULT 'approved'::"public"."incentive_award_status" NOT NULL,
    "notes" "text",
    "approved_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "employee_incentives_period_valid" CHECK ((("period_end" IS NULL) OR ("period_start" IS NULL) OR ("period_end" >= "period_start")))
);


ALTER TABLE "public"."employee_incentives" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."employee_skills" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "skill_id" "uuid" NOT NULL,
    "proficiency_level" smallint DEFAULT 1 NOT NULL,
    "certified" boolean DEFAULT false NOT NULL,
    "certification_expires_on" "date",
    "last_assessed_on" "date",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "hours_practiced" integer DEFAULT 0,
    "demonstrated_proficiency_date" "date",
    "assessor_id" "uuid",
    "assessment_method" "text",
    "source_of_knowledge" "text",
    CONSTRAINT "employee_skills_level_valid" CHECK ((("proficiency_level" >= 1) AND ("proficiency_level" <= 5)))
);


ALTER TABLE "public"."employee_skills" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."employees" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "employee_code" "text",
    "full_name" "text" NOT NULL,
    "department" "text" NOT NULL,
    "status" "public"."employee_status" DEFAULT 'active'::"public"."employee_status" NOT NULL,
    "hire_date" "date",
    "termination_date" "date",
    "email" "text",
    "phone" "text",
    "emergency_contact_name" "text",
    "emergency_contact_phone" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sheets_per_hour" integer DEFAULT 0,
    "teamwork_rating" integer,
    "overtime_availability" boolean DEFAULT true,
    "attendance_score" integer,
    "lateness_minutes" integer DEFAULT 0,
    "quality_score" integer,
    "speed_score" integer,
    "overall_rating" integer,
    "badge_code" "text"
);


ALTER TABLE "public"."employees" OWNER TO "postgres";


COMMENT ON COLUMN "public"."employees"."badge_code" IS 'Operator badge / QR credential — resolves a station badge-in to this employee.';



CREATE TABLE IF NOT EXISTS "public"."equipment_investments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid",
    "equipment_name" "text" NOT NULL,
    "purchase_cost" numeric(12,2) NOT NULL,
    "estimated_annual_savings" numeric(10,2) DEFAULT 0,
    "estimated_roi_months" integer,
    "payback_period_months" integer GENERATED ALWAYS AS (
CASE
    WHEN ("estimated_annual_savings" > (0)::numeric) THEN "ceil"(("purchase_cost" / ("estimated_annual_savings" / (12)::numeric)))
    ELSE NULL::numeric
END) STORED,
    "status" "text" DEFAULT 'proposal'::"text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "equipment_investments_status_check" CHECK (("status" = ANY (ARRAY['proposal'::"text", 'approved'::"text", 'rejected'::"text", 'completed'::"text"])))
);


ALTER TABLE "public"."equipment_investments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."estimator_calibration_proposals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "proposed_by" "uuid",
    "proposed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "changes" "jsonb" NOT NULL,
    "based_on" "jsonb",
    "reason" "text" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "applied_by" "uuid",
    "applied_at" timestamp with time zone,
    "applied_note" "text",
    CONSTRAINT "calibracion_cambios_no_vacios" CHECK ((("jsonb_typeof"("changes") = 'array'::"text") AND ("jsonb_array_length"("changes") > 0))),
    CONSTRAINT "calibracion_motivo_obligatorio" CHECK (("btrim"("reason") <> ''::"text")),
    CONSTRAINT "calibracion_resuelta_esta_completa" CHECK ((("status" = 'pending'::"text") OR (("applied_by" IS NOT NULL) AND ("applied_at" IS NOT NULL)))),
    CONSTRAINT "calibracion_status_valido" CHECK (("status" = ANY (ARRAY['pending'::"text", 'applied'::"text", 'rejected'::"text"])))
);


ALTER TABLE "public"."estimator_calibration_proposals" OWNER TO "postgres";


COMMENT ON TABLE "public"."estimator_calibration_proposals" IS 'Propuestas de ajuste a CALIBRATION (src/lib/ot-calculations.ts), con motivo y evidencia, previas a que alguien edite el código. Cierra el registro que faltaba — no vuelve la constante dinámica.';



CREATE SEQUENCE IF NOT EXISTS "public"."fv_number_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."fv_number_seq" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hr_compliance_access_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "table_name" "text" NOT NULL,
    "record_id" "uuid",
    "employee_id" "uuid",
    "access_type" "text" NOT NULL,
    "purpose" "text",
    "request_path" "text",
    "request_method" "text",
    "accessed_by" "uuid",
    "accessed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    CONSTRAINT "hr_compliance_access_logs_access_type_check" CHECK (("access_type" = ANY (ARRAY['SELECT'::"text", 'VIEW_SENSITIVE'::"text", 'EXPORT'::"text", 'DOWNLOAD'::"text"])))
);


ALTER TABLE "public"."hr_compliance_access_logs" OWNER TO "postgres";


COMMENT ON TABLE "public"."hr_compliance_access_logs" IS 'Access log for compliance-sensitive HR records (read/view/export/download events).';



CREATE TABLE IF NOT EXISTS "public"."hr_data_retention_policies" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "table_name" "text" NOT NULL,
    "retention_days" integer NOT NULL,
    "enforcement_action" "text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "hr_data_retention_policies_enforcement_action_check" CHECK (("enforcement_action" = ANY (ARRAY['delete'::"text", 'archive'::"text", 'redact'::"text", 'report_only'::"text"]))),
    CONSTRAINT "hr_data_retention_policies_retention_days_check" CHECK (("retention_days" > 0))
);


ALTER TABLE "public"."hr_data_retention_policies" OWNER TO "postgres";


COMMENT ON TABLE "public"."hr_data_retention_policies" IS 'Retention policy catalog for compliance-sensitive HR tables.';



CREATE TABLE IF NOT EXISTS "public"."hr_documents" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "doc_type" "public"."hr_document_type" DEFAULT 'other'::"public"."hr_document_type" NOT NULL,
    "issuer" "text",
    "issue_date" "date",
    "expires_on" "date",
    "reminder_days_before" integer DEFAULT 30 NOT NULL,
    "remind_on" "date",
    "status" "public"."hr_document_status" DEFAULT 'active'::"public"."hr_document_status" NOT NULL,
    "file_url" "text",
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "hr_documents_reminder_valid" CHECK (("reminder_days_before" >= 0))
);


ALTER TABLE "public"."hr_documents" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."hr_sensitive_audit_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "table_name" "text" NOT NULL,
    "record_id" "uuid",
    "employee_id" "uuid",
    "action" "text" NOT NULL,
    "changed_by" "uuid",
    "changed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "changed_fields" "text"[] DEFAULT ARRAY[]::"text"[] NOT NULL,
    "old_data" "jsonb",
    "new_data" "jsonb",
    CONSTRAINT "hr_sensitive_audit_log_action_check" CHECK (("action" = ANY (ARRAY['INSERT'::"text", 'UPDATE'::"text", 'DELETE'::"text", 'APPROVAL_UPDATE'::"text"])))
);


ALTER TABLE "public"."hr_sensitive_audit_log" OWNER TO "postgres";


COMMENT ON TABLE "public"."hr_sensitive_audit_log" IS 'Immutable audit trail for HR-sensitive mutations (salary, contract, leave approvals, incentive edits).';



CREATE TABLE IF NOT EXISTS "public"."incentive_rules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "incentive_type" "public"."incentive_rule_type" DEFAULT 'fixed_bonus'::"public"."incentive_rule_type" NOT NULL,
    "amount" numeric(12,2) DEFAULT 0 NOT NULL,
    "currency_code" "text" DEFAULT 'USD'::"text" NOT NULL,
    "calculation_formula" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "effective_from" "date" DEFAULT CURRENT_DATE NOT NULL,
    "effective_to" "date",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "incentive_rule_effective_dates_valid" CHECK ((("effective_to" IS NULL) OR ("effective_to" >= "effective_from")))
);


ALTER TABLE "public"."incentive_rules" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."integration_connectors" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "provider" "text" NOT NULL,
    "name" "text" NOT NULL,
    "status" "public"."integration_status" DEFAULT 'inactive'::"public"."integration_status" NOT NULL,
    "config" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "last_sync_at" timestamp with time zone,
    "last_error" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."integration_connectors" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."inventory" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_name" character varying(255) NOT NULL,
    "quantity" integer DEFAULT 0 NOT NULL,
    "cost_per_unit" numeric(10,2) DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    "updated_at" timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE "public"."inventory" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."inventory_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "sku" "text" NOT NULL,
    "name" "text" NOT NULL,
    "category" "public"."inventory_item_category" NOT NULL,
    "unit" "text" DEFAULT 'unit'::"text" NOT NULL,
    "min_stock" numeric(12,3) DEFAULT 0 NOT NULL,
    "estimated_unit_cost" numeric(12,4) DEFAULT 0 NOT NULL,
    "is_certification_required" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "barcode_value" "text",
    "qr_value" "text",
    "sheet_width_cm" numeric,
    "sheet_height_cm" numeric,
    "grammage_gsm" integer,
    "sheets_per_package" integer,
    "material_kind" "text",
    CONSTRAINT "inventory_items_estimated_unit_cost_check" CHECK (("estimated_unit_cost" >= (0)::numeric)),
    CONSTRAINT "inventory_items_material_kind_valido" CHECK ((("material_kind" IS NULL) OR ("material_kind" = ANY (ARRAY['papel'::"text", 'tinta_especial'::"text", 'envase'::"text", 'servicio'::"text", 'insumo'::"text", 'herramental'::"text", 'otro'::"text"])))),
    CONSTRAINT "inventory_items_min_stock_check" CHECK (("min_stock" >= (0)::numeric)),
    CONSTRAINT "inventory_items_precio_con_escala" CHECK ((("estimated_unit_cost" IS NULL) OR ("unit" <> 'kg'::"text") OR ("estimated_unit_cost" >= (100)::numeric)))
);


ALTER TABLE "public"."inventory_items" OWNER TO "postgres";


COMMENT ON COLUMN "public"."inventory_items"."sheet_width_cm" IS 'Ancho del pliego en cm. Con alto y gramaje permite convertir kg ↔ pliego.';



COMMENT ON COLUMN "public"."inventory_items"."sheets_per_package" IS 'Pliegos por resma/paquete. NULL = 500 (convención).';



COMMENT ON COLUMN "public"."inventory_items"."material_kind" IS 'Familia de material (papel, tinta_especial, envase, ...) — mismo vocabulario que ot_requirements.kind. Nulo = sin clasificar, se trata como "no es papel" en cualquier filtro que dependa de esto.';



CREATE OR REPLACE VIEW "public"."inventory_items_stock_v" AS
SELECT
    NULL::"uuid" AS "id",
    NULL::"text" AS "sku",
    NULL::"text" AS "barcode_value",
    NULL::"text" AS "qr_value",
    NULL::"text" AS "name",
    NULL::"public"."inventory_item_category" AS "category",
    NULL::"text" AS "unit",
    NULL::numeric(12,3) AS "min_stock",
    NULL::numeric(12,4) AS "estimated_unit_cost",
    NULL::boolean AS "is_certification_required",
    NULL::boolean AS "is_active",
    NULL::"text" AS "notes",
    NULL::timestamp with time zone AS "created_at",
    NULL::timestamp with time zone AS "updated_at",
    NULL::numeric(12,3) AS "current_stock",
    NULL::numeric(12,4) AS "weighted_unit_cost",
    NULL::"text" AS "material_kind";


ALTER VIEW "public"."inventory_items_stock_v" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."inventory_lots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_id" "uuid" NOT NULL,
    "lot_number" "text" NOT NULL,
    "certification_code" "text",
    "certification_expires_on" "date",
    "supplier_name" "text",
    "received_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "unit_cost" numeric(12,4) DEFAULT 0 NOT NULL,
    "quantity_received" numeric(12,3) NOT NULL,
    "quantity_available" numeric(12,3) NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "purchase_id" "uuid",
    "received_by" "uuid",
    "variance_reason" "text",
    "cert_override_by" "uuid",
    "cert_override_reason" "text",
    "qr_printed_at" timestamp with time zone,
    "blocked_reason" "text",
    "blocked_by" "uuid",
    "blocked_at" timestamp with time zone,
    "oc_unit_cost" numeric,
    CONSTRAINT "inventory_lots_quantity_available_check" CHECK (("quantity_available" >= (0)::numeric)),
    CONSTRAINT "inventory_lots_quantity_received_check" CHECK (("quantity_received" >= (0)::numeric)),
    CONSTRAINT "inventory_lots_unit_cost_check" CHECK (("unit_cost" >= (0)::numeric))
);


ALTER TABLE "public"."inventory_lots" OWNER TO "postgres";


COMMENT ON COLUMN "public"."inventory_lots"."purchase_id" IS 'OC (purchases) this lot was received on — FSSC 22000 one-up traceability.';



COMMENT ON COLUMN "public"."inventory_lots"."variance_reason" IS 'Por qué llegó distinto de lo pedido. La diferencia entre pedido y recibido es donde se pierde plata en silencio.';



COMMENT ON COLUMN "public"."inventory_lots"."cert_override_reason" IS 'FSSC 22000: recibir con certificado vencido exige autorización nominal. Sin esto, el campo de vencimiento es decorativo.';



COMMENT ON COLUMN "public"."inventory_lots"."blocked_reason" IS 'Retención manual: llegó dañado, en cuarentena, no conforme. Nulo = disponible.';



COMMENT ON COLUMN "public"."inventory_lots"."oc_unit_cost" IS 'Precio unitario al recibir (el de la OC). unit_cost = oc_unit_cost × (neto facturado / total OC) cuando la factura se concilia.';



CREATE TABLE IF NOT EXISTS "public"."inventory_reservations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "lot_id" "uuid" NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "quantity" numeric(14,2) NOT NULL,
    "status" "text" DEFAULT 'activa'::"text" NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "released_at" timestamp with time zone,
    "released_reason" "text",
    CONSTRAINT "inventory_reservations_quantity_check" CHECK (("quantity" > (0)::numeric)),
    CONSTRAINT "reservas_liberar_exige_motivo" CHECK ((("status" <> 'liberada'::"text") OR (("released_reason" IS NOT NULL) AND ("btrim"("released_reason") <> ''::"text")))),
    CONSTRAINT "reservas_status_valido" CHECK (("status" = ANY (ARRAY['activa'::"text", 'consumida'::"text", 'liberada'::"text"])))
);


ALTER TABLE "public"."inventory_reservations" OWNER TO "postgres";


COMMENT ON TABLE "public"."inventory_reservations" IS 'Papel comprometido con una OT antes de consumirlo. Lo reservado se calcula de estas filas: nunca hay un contador que se pueda desincronizar.';



COMMENT ON COLUMN "public"."inventory_reservations"."expires_at" IS 'Se evalúa al LEER. Una reserva vencida deja de contar sola — no hay proceso periódico que se pueda olvidar de correr.';



CREATE OR REPLACE VIEW "public"."inventory_lots_disponibilidad" WITH ("security_invoker"='true') AS
 SELECT "l"."id",
    "l"."lot_number",
    "l"."item_id",
    "l"."purchase_id",
    "l"."supplier_name",
    "l"."received_date",
    "l"."unit_cost",
    "l"."quantity_received",
    "l"."quantity_available",
    "l"."certification_code",
    "l"."certification_expires_on",
    "l"."blocked_reason",
    COALESCE("r"."reservado", (0)::numeric) AS "reservado",
    GREATEST(("l"."quantity_available" - COALESCE("r"."reservado", (0)::numeric)), (0)::numeric) AS "libre",
    COALESCE("r"."reservas", (0)::bigint) AS "reservas_activas"
   FROM ("public"."inventory_lots" "l"
     LEFT JOIN LATERAL ( SELECT "sum"("inventory_reservations"."quantity") AS "reservado",
            "count"(*) AS "reservas"
           FROM "public"."inventory_reservations"
          WHERE (("inventory_reservations"."lot_id" = "l"."id") AND ("inventory_reservations"."status" = 'activa'::"text") AND ("inventory_reservations"."expires_at" > "now"()))) "r" ON (true));


ALTER VIEW "public"."inventory_lots_disponibilidad" OWNER TO "postgres";


COMMENT ON VIEW "public"."inventory_lots_disponibilidad" IS 'El saldo con lo reservado descontado. `libre` es lo que se puede prometer; `quantity_available` es lo que físicamente hay.';



CREATE OR REPLACE VIEW "public"."inventory_low_stock_alerts_v" WITH ("security_invoker"='true') AS
 SELECT "id",
    "sku",
    "name",
    "category",
    "unit",
    "min_stock",
    "current_stock",
    "weighted_unit_cost",
    (("min_stock" - "current_stock"))::numeric(12,3) AS "shortage",
        CASE
            WHEN ("current_stock" <= (0)::numeric) THEN 'critical'::"text"
            WHEN ("current_stock" <= ("min_stock" * 0.5)) THEN 'high'::"text"
            ELSE 'medium'::"text"
        END AS "severity"
   FROM "public"."inventory_items_stock_v"
  WHERE (("is_active" = true) AND ("current_stock" <= "min_stock"));


ALTER VIEW "public"."inventory_low_stock_alerts_v" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."inventory_reconciliation_alerts" (
    "lot_id" "uuid" NOT NULL,
    "item_id" "uuid" NOT NULL,
    "quantity_available" numeric(12,3) NOT NULL,
    "quantity_ledger" numeric(12,3) NOT NULL,
    "drift" numeric(12,3) NOT NULL,
    "detected_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."inventory_reconciliation_alerts" OWNER TO "postgres";


COMMENT ON TABLE "public"."inventory_reconciliation_alerts" IS 'Lotes cuyo quantity_available no coincide con la suma de sus inventory_stock_transactions. Sólo alertas abiertas: un lote que vuelve a cuadrar sale de la tabla — no es un historial, es la lista de lo pendiente.';



CREATE TABLE IF NOT EXISTS "public"."inventory_stock_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_id" "uuid" NOT NULL,
    "lot_id" "uuid",
    "work_order_id" "uuid",
    "tx_type" "public"."inventory_tx_type" NOT NULL,
    "quantity" numeric(12,3) NOT NULL,
    "unit_cost" numeric(12,4),
    "reference_code" "text",
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "authorized_deviation" boolean DEFAULT false NOT NULL,
    "deviation_reason" "text",
    CONSTRAINT "inventory_stock_transactions_quantity_check" CHECK (("quantity" > (0)::numeric)),
    CONSTRAINT "inventory_stock_transactions_unit_cost_check" CHECK ((("unit_cost" IS NULL) OR ("unit_cost" >= (0)::numeric)))
);


ALTER TABLE "public"."inventory_stock_transactions" OWNER TO "postgres";


COMMENT ON COLUMN "public"."inventory_stock_transactions"."authorized_deviation" IS 'Este consumo entró con autorización escrita pese a no cumplir el requisito de certificación.';



CREATE OR REPLACE VIEW "public"."inventory_stock_transactions_v" WITH ("security_invoker"='true') AS
 SELECT "t"."id",
    "t"."created_at",
    "t"."tx_type",
    "t"."quantity",
    "t"."unit_cost",
    ((COALESCE("t"."unit_cost", "l"."unit_cost", "i"."estimated_unit_cost") * "t"."quantity"))::numeric(12,4) AS "estimated_total_cost",
    "t"."reference_code",
    "t"."notes",
    "t"."item_id",
    "i"."sku",
    "i"."name" AS "item_name",
    "i"."category",
    "i"."unit",
    "t"."lot_id",
    "l"."lot_number",
    "l"."certification_code",
    "l"."certification_expires_on",
    "t"."work_order_id",
    "o"."ot_number",
    "o"."client_name",
    "t"."created_by"
   FROM ((("public"."inventory_stock_transactions" "t"
     JOIN "public"."inventory_items" "i" ON (("i"."id" = "t"."item_id")))
     LEFT JOIN "public"."inventory_lots" "l" ON (("l"."id" = "t"."lot_id")))
     LEFT JOIN "public"."ots" "o" ON (("o"."id" = "t"."work_order_id")));


ALTER VIEW "public"."inventory_stock_transactions_v" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."jobs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "description" "text" NOT NULL,
    "status" "public"."job_status" DEFAULT 'pending'::"public"."job_status" NOT NULL,
    "assigned_machine_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "created_by" "uuid",
    "assigned_employee_id" "uuid"
);


ALTER TABLE "public"."jobs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."leave_balances" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "leave_type" "public"."hr_leave_type" NOT NULL,
    "balance_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "accrued_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "used_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "carry_over_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "as_of" "date" DEFAULT CURRENT_DATE NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "balance_year" integer DEFAULT (EXTRACT(year FROM CURRENT_DATE))::integer,
    "accrual_rate_per_month" numeric(6,2) DEFAULT 0 NOT NULL,
    "max_balance_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "last_accrued_on" "date" DEFAULT CURRENT_DATE,
    "notes" "text"
);


ALTER TABLE "public"."leave_balances" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."leave_policies" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "leave_type" "public"."hr_leave_type" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "initial_balance_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "accrual_rate_per_month" numeric(6,2) DEFAULT 0 NOT NULL,
    "max_balance_hours" numeric(8,2) DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."leave_policies" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."leave_requests" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "leave_type" "public"."hr_leave_type" NOT NULL,
    "status" "public"."leave_request_status" DEFAULT 'pending'::"public"."leave_request_status" NOT NULL,
    "start_date" "date" NOT NULL,
    "end_date" "date" NOT NULL,
    "hours_requested" numeric(8,2) DEFAULT 0 NOT NULL,
    "reason" "text",
    "review_notes" "text",
    "requested_by" "uuid",
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "leave_request_dates_valid" CHECK (("end_date" >= "start_date")),
    CONSTRAINT "leave_request_hours_valid" CHECK (("hours_requested" >= (0)::numeric))
);


ALTER TABLE "public"."leave_requests" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."lote_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."lote_seq" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."machine_costs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "month" "date" NOT NULL,
    "energy_cost" numeric(16,2) DEFAULT 0,
    "labor_cost" numeric(16,2) DEFAULT 0,
    "maintenance_cost" numeric(16,2) DEFAULT 0,
    "spare_parts_cost" numeric(16,2) DEFAULT 0,
    "outsourcing_cost" numeric(16,2) DEFAULT 0,
    "revenue_generated" numeric(16,2) DEFAULT 0,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "total_operating_cost" numeric(16,2) GENERATED ALWAYS AS (((((COALESCE("energy_cost", (0)::numeric) + COALESCE("labor_cost", (0)::numeric)) + COALESCE("maintenance_cost", (0)::numeric)) + COALESCE("spare_parts_cost", (0)::numeric)) + COALESCE("outsourcing_cost", (0)::numeric))) STORED
);


ALTER TABLE "public"."machine_costs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."machine_downtime_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "reason" "text" NOT NULL,
    "start_time" timestamp with time zone NOT NULL,
    "end_time" timestamp with time zone,
    "duration_hours" numeric(8,2),
    "impact_description" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "work_order_id" "uuid"
);


ALTER TABLE "public"."machine_downtime_logs" OWNER TO "postgres";


COMMENT ON COLUMN "public"."machine_downtime_logs"."work_order_id" IS 'Orden de mantención que abrió esta parada (syncDowntime la setea al crear la fila). Nula en filas anteriores a este cambio. Permite distinguir paradas correctivas (fallas reales) de preventivas para MTBF/MTTR.';



CREATE TABLE IF NOT EXISTS "public"."machine_parts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "system_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "part_number" "text",
    "position" "text",
    "quantity_installed" numeric DEFAULT 1 NOT NULL,
    "inventory_item_id" "uuid",
    "criticality" "text" DEFAULT 'media'::"text" NOT NULL,
    "lead_time_days" integer,
    "preferred_supplier" "text",
    "supplier_part_ref" "text",
    "min_stock" numeric DEFAULT 0 NOT NULL,
    "unit_cost" numeric,
    "is_imported" boolean DEFAULT false NOT NULL,
    "expected_life_usage" numeric,
    "last_replaced_at" timestamp with time zone,
    "last_replaced_usage" numeric,
    "notes" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "machine_parts_criticality_check" CHECK (("criticality" = ANY (ARRAY['critica'::"text", 'alta'::"text", 'media'::"text", 'baja'::"text"])))
);


ALTER TABLE "public"."machine_parts" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_parts" IS 'Piezas de cada máquina, colgando de su sistema. No es un inventario paralelo: el stock vive en inventory_items (categoría spare_part) y acá se guarda la jerarquía, la criticidad y el plazo de reposición.';



COMMENT ON COLUMN "public"."machine_parts"."lead_time_days" IS 'Días de reposición. Con repuestos escasos, este número —no el precio— decide cuánto stock mínimo tener.';



COMMENT ON COLUMN "public"."machine_parts"."expected_life_usage" IS 'Vida útil esperada expresada en la usage_unit de la máquina (impresiones para una offset, horas para una Roland o un compresor, km para un vehículo).';



CREATE TABLE IF NOT EXISTS "public"."machine_systems" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "applies_to" "public"."machine_type"[],
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."machine_systems" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_systems" IS 'Grandes grupos mecánicos. El mecánico entra por el sistema y baja a la pieza, no al revés.';



CREATE TABLE IF NOT EXISTS "public"."machines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "type" "public"."machine_type" NOT NULL,
    "status" "public"."machine_status" DEFAULT 'idle'::"public"."machine_status" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "brand" "text",
    "model" "text",
    "serial_number" "text",
    "year_manufactured" integer,
    "location" "text",
    "description" "text",
    "photo_url" "text",
    "nominal_speed_sheets_hr" integer,
    "optimal_speed_sheets_hr" integer,
    "max_print_width_mm" numeric(8,1),
    "max_print_height_mm" numeric(8,1),
    "colors" integer DEFAULT 1,
    "power_kw" numeric(8,3),
    "energy_cost_per_hr" numeric(10,4),
    "maintenance_cost_monthly" numeric(12,2),
    "depreciation_monthly" numeric(12,2),
    "is_active" boolean DEFAULT true NOT NULL,
    "usage_unit" "public"."machine_usage_unit" DEFAULT 'hours'::"public"."machine_usage_unit" NOT NULL,
    "usage_counter" numeric DEFAULT 0 NOT NULL,
    "usage_counter_updated_at" timestamp with time zone,
    "min_qualified_operators" integer DEFAULT 2 NOT NULL,
    "max_workers" integer DEFAULT 3 NOT NULL,
    "consumption_mode" "text" DEFAULT 'scan'::"text" NOT NULL,
    "qr_token" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ajuste_minutes" integer,
    CONSTRAINT "machines_ajuste_minutes_check" CHECK ((("ajuste_minutes" IS NULL) OR (("ajuste_minutes" >= 0) AND ("ajuste_minutes" <= 600)))),
    CONSTRAINT "machines_colors_check" CHECK ((("colors" IS NULL) OR (("colors" >= 1) AND ("colors" <= 12)))),
    CONSTRAINT "machines_consumption_mode_check" CHECK (("consumption_mode" = ANY (ARRAY['scan'::"text", 'backflush'::"text", 'off'::"text"]))),
    CONSTRAINT "machines_depreciation_monthly_check" CHECK ((("depreciation_monthly" IS NULL) OR ("depreciation_monthly" >= (0)::numeric))),
    CONSTRAINT "machines_energy_cost_per_hr_check" CHECK ((("energy_cost_per_hr" IS NULL) OR ("energy_cost_per_hr" >= (0)::numeric))),
    CONSTRAINT "machines_maintenance_cost_monthly_check" CHECK ((("maintenance_cost_monthly" IS NULL) OR ("maintenance_cost_monthly" >= (0)::numeric))),
    CONSTRAINT "machines_nominal_speed_sheets_hr_check" CHECK ((("nominal_speed_sheets_hr" IS NULL) OR ("nominal_speed_sheets_hr" >= 0))),
    CONSTRAINT "machines_optimal_speed_sheets_hr_check" CHECK ((("optimal_speed_sheets_hr" IS NULL) OR ("optimal_speed_sheets_hr" >= 0))),
    CONSTRAINT "machines_power_kw_check" CHECK ((("power_kw" IS NULL) OR ("power_kw" >= (0)::numeric))),
    CONSTRAINT "machines_year_manufactured_check" CHECK ((("year_manufactured" IS NULL) OR (("year_manufactured" >= 1900) AND ("year_manufactured" <= 2100))))
);


ALTER TABLE "public"."machines" OWNER TO "postgres";


COMMENT ON COLUMN "public"."machines"."usage_unit" IS 'Cómo se mide el desgaste de esta máquina. Offset por impressions, Roland y compresores por hours, vehículos por kilometers. Las pautas y las vidas útiles de repuesto se expresan en esta unidad.';



COMMENT ON COLUMN "public"."machines"."usage_counter" IS 'Lectura actual del contador, en usage_unit. Es lo que hace que una pauta venza por uso y no por calendario.';



COMMENT ON COLUMN "public"."machines"."min_qualified_operators" IS 'Cuántos operarios habilitados debería haber para esta máquina. Por debajo de este número el taller depende de una persona: es el factor bus, y acá se vuelve medible en vez de anecdótico.';



COMMENT ON COLUMN "public"."machines"."consumption_mode" IS 'scan: un operario escanea el lote en /operaciones/escanear (default, sin cambios).
   backflush: el sistema descuenta ots.calc_sheets solo al cerrar la etapa, ver
   src/lib/backflush.ts. off: esta máquina no consume papel, no se pide escaneo.';



COMMENT ON COLUMN "public"."machines"."qr_token" IS 'Token de la etiqueta QR pegada en la maquina (/m/<token>). Es una credencial: abre la pantalla publica de mantenciones pendientes de ESTA maquina, sin sesion. Regenerar y reimprimir la etiqueta para revocar. Nunca usar el id de la maquina en su lugar.';



COMMENT ON COLUMN "public"."machines"."ajuste_minutes" IS 'Minutos de ajuste (planchas + entonar color) por pasada que el supervisor fija para esta prensa. NULL = usar la mediana medida en ot_stage_reports, o el valor del presupuesto.';



CREATE OR REPLACE VIEW "public"."machine_parts_health_v" WITH ("security_invoker"='true') AS
 SELECT "p"."id",
    "p"."machine_id",
    "m"."name" AS "machine_name",
    "m"."usage_unit",
    "m"."usage_counter",
    "s"."code" AS "system_code",
    "s"."name" AS "system_name",
    "p"."name",
    "p"."part_number",
    "p"."criticality",
    "p"."lead_time_days",
    "p"."min_stock",
    "p"."expected_life_usage",
    "p"."last_replaced_usage",
        CASE
            WHEN ("p"."last_replaced_usage" IS NOT NULL) THEN GREATEST((0)::numeric, ("m"."usage_counter" - "p"."last_replaced_usage"))
            ELSE "m"."usage_counter"
        END AS "usage_since_replacement",
        CASE
            WHEN (("p"."expected_life_usage" IS NULL) OR ("p"."expected_life_usage" <= (0)::numeric)) THEN NULL::numeric
            ELSE "round"(((
            CASE
                WHEN ("p"."last_replaced_usage" IS NOT NULL) THEN GREATEST((0)::numeric, ("m"."usage_counter" - "p"."last_replaced_usage"))
                ELSE "m"."usage_counter"
            END / "p"."expected_life_usage") * (100)::numeric), 1)
        END AS "life_used_pct",
    "p"."inventory_item_id",
    "p"."preferred_supplier",
    "p"."is_imported"
   FROM (("public"."machine_parts" "p"
     JOIN "public"."machines" "m" ON (("m"."id" = "p"."machine_id")))
     JOIN "public"."machine_systems" "s" ON (("s"."id" = "p"."system_id")))
  WHERE "p"."is_active";


ALTER VIEW "public"."machine_parts_health_v" OWNER TO "postgres";


COMMENT ON VIEW "public"."machine_parts_health_v" IS 'Vida consumida de cada pieza según el contador de su máquina. Con lead_time_days al lado, dice si todavía se alcanza a pedir.';



CREATE TABLE IF NOT EXISTS "public"."purchase_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "purchase_id" "uuid" NOT NULL,
    "item_id" "uuid",
    "lot_id" "uuid",
    "description" "text",
    "quantity" numeric DEFAULT 0 NOT NULL,
    "unit_cost" numeric,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "machine_part_id" "uuid"
);


ALTER TABLE "public"."purchase_items" OWNER TO "postgres";


COMMENT ON TABLE "public"."purchase_items" IS 'Line items of a purchase (orden de compra); links OC ↔ item ↔ lot for FSSC incoming-goods traceability.';



COMMENT ON COLUMN "public"."purchase_items"."machine_part_id" IS 'Qué pieza de qué máquina cubre esta línea. Permite que Mecánica muestre "ya pedida, llega el 12 de septiembre" en vez de seguir avisando que hay que pedirla.';



CREATE OR REPLACE VIEW "public"."machine_parts_on_order_v" WITH ("security_invoker"='true') AS
 SELECT "pi"."machine_part_id" AS "part_id",
    "p"."id" AS "purchase_id",
    "p"."oc_number",
    "p"."supplier",
    "p"."status",
    "p"."purchase_date",
    "p"."expected_date",
    "pi"."quantity",
    "pi"."unit_cost"
   FROM ("public"."purchase_items" "pi"
     JOIN "public"."purchases" "p" ON (("p"."id" = "pi"."purchase_id")))
  WHERE (("pi"."machine_part_id" IS NOT NULL) AND ("p"."status" = ANY (ARRAY['draft'::"public"."oc_status", 'sent'::"public"."oc_status"])));


ALTER VIEW "public"."machine_parts_on_order_v" OWNER TO "postgres";


COMMENT ON VIEW "public"."machine_parts_on_order_v" IS 'Piezas con compra en curso. Una pieza que ya está pedida no debería seguir apareciendo como "pedir ahora".';



CREATE TABLE IF NOT EXISTS "public"."machine_shift_patterns" (
    "machine_id" "uuid" NOT NULL,
    "shift_id" "uuid" NOT NULL,
    "weekdays" smallint[] DEFAULT '{1,2,3,4,5}'::smallint[] NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "machine_shift_patterns_dias_validos" CHECK ((("weekdays" <@ '{0,1,2,3,4,5,6}'::smallint[]) AND ("cardinality"("weekdays") > 0)))
);


ALTER TABLE "public"."machine_shift_patterns" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_shift_patterns" IS 'Qué turnos trabaja normalmente cada máquina y qué días. El Cronograma lo usa cuando no hay dotación (worker_assignments) para esa máquina ese día.';



CREATE TABLE IF NOT EXISTS "public"."machine_skill_requirements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "skill_id" "uuid" NOT NULL,
    "min_proficiency" smallint DEFAULT 2 NOT NULL,
    "is_critical" boolean DEFAULT true NOT NULL,
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "requires_certification" boolean DEFAULT false NOT NULL,
    "supervised_hours_required" numeric,
    "notes" "text",
    CONSTRAINT "machine_skill_requirements_proficiency_valid" CHECK ((("min_proficiency" >= 1) AND ("min_proficiency" <= 5)))
);


ALTER TABLE "public"."machine_skill_requirements" OWNER TO "postgres";


COMMENT ON COLUMN "public"."machine_skill_requirements"."requires_certification" IS 'Si es true, no basta con alcanzar el nivel: hace falta la certificación firmada por un evaluador para operar sin supervisión.';



CREATE TABLE IF NOT EXISTS "public"."machine_supply_requirements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "inventory_item_id" "uuid" NOT NULL,
    "consumption_rate" numeric(12,4) DEFAULT 0 NOT NULL,
    "rate_unit" "text" DEFAULT 'per_1000_sheets'::"text" NOT NULL,
    "notes" "text",
    "is_critical" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "machine_supply_requirements_consumption_rate_check" CHECK (("consumption_rate" >= (0)::numeric))
);


ALTER TABLE "public"."machine_supply_requirements" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."machine_training_paths" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "step_order" integer DEFAULT 1 NOT NULL,
    "title" "text" NOT NULL,
    "description" "text",
    "skill_id" "uuid",
    "target_proficiency" integer,
    "estimated_hours" numeric,
    "training_article_id" "uuid",
    "mentor_employee_id" "uuid",
    "requires_evidence" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."machine_training_paths" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_training_paths" IS 'Ruta concreta para que alguien nuevo llegue a operar una máquina: pasos ordenados, horas estimadas, mentor y material. Se apoya en skills y training_articles en vez de duplicarlos.';



CREATE TABLE IF NOT EXISTS "public"."machine_training_progress" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "path_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "status" "text" DEFAULT 'pendiente'::"text" NOT NULL,
    "hours_logged" numeric DEFAULT 0 NOT NULL,
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "validated_by" "uuid",
    "validated_at" timestamp with time zone,
    "evidence_url" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "machine_training_progress_status_check" CHECK (("status" = ANY (ARRAY['pendiente'::"text", 'en_curso'::"text", 'completado'::"text", 'validado'::"text"])))
);


ALTER TABLE "public"."machine_training_progress" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_training_progress" IS 'Dónde va cada persona en la ruta de una máquina. "validado" lo pone un evaluador, no el propio aprendiz.';



CREATE TABLE IF NOT EXISTS "public"."machine_usage_readings" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "reading" numeric NOT NULL,
    "unit" "public"."machine_usage_unit" NOT NULL,
    "read_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "recorded_by" "uuid",
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "machine_usage_readings_reading_check" CHECK (("reading" >= (0)::numeric)),
    CONSTRAINT "machine_usage_readings_source_check" CHECK (("source" = ANY (ARRAY['manual'::"text", 'qr'::"text", 'production'::"text", 'import'::"text"])))
);


ALTER TABLE "public"."machine_usage_readings" OWNER TO "postgres";


COMMENT ON TABLE "public"."machine_usage_readings" IS 'Lecturas sucesivas del contador. Dos lecturas dan el ritmo de consumo; el ritmo convierte una vida útil en una FECHA, y una fecha comparada con el lead time dice si todavía se alcanza a comprar.';



CREATE OR REPLACE VIEW "public"."machine_usage_rate_v" WITH ("security_invoker"='true') AS
 WITH "ventana" AS (
         SELECT "machine_usage_readings"."machine_id",
            "min"("machine_usage_readings"."read_at") AS "desde",
            "max"("machine_usage_readings"."read_at") AS "hasta",
            "min"("machine_usage_readings"."reading") AS "reading_min",
            "max"("machine_usage_readings"."reading") AS "reading_max",
            "count"(*) AS "lecturas"
           FROM "public"."machine_usage_readings"
          WHERE ("machine_usage_readings"."read_at" >= ("now"() - '90 days'::interval))
          GROUP BY "machine_usage_readings"."machine_id"
        )
 SELECT "machine_id",
    "lecturas",
    "desde",
    "hasta",
    GREATEST((0)::numeric, ("reading_max" - "reading_min")) AS "uso_periodo",
    (EXTRACT(epoch FROM ("hasta" - "desde")) / 86400.0) AS "dias_periodo",
        CASE
            WHEN ("lecturas" < 2) THEN NULL::numeric
            WHEN (EXTRACT(epoch FROM ("hasta" - "desde")) < (86400)::numeric) THEN NULL::numeric
            ELSE (("reading_max" - "reading_min") / (EXTRACT(epoch FROM ("hasta" - "desde")) / 86400.0))
        END AS "uso_por_dia"
   FROM "ventana" "v";


ALTER VIEW "public"."machine_usage_rate_v" OWNER TO "postgres";


COMMENT ON VIEW "public"."machine_usage_rate_v" IS 'Uso por día de cada máquina en los últimos 90 días. Devuelve NULL —no un cero ni una adivinanza— cuando no hay lecturas suficientes.';



CREATE TABLE IF NOT EXISTS "public"."maintenance_alerts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "alert_type" "text" NOT NULL,
    "severity" "text" NOT NULL,
    "title" "text" NOT NULL,
    "description" "text",
    "is_resolved" boolean DEFAULT false,
    "resolved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "maintenance_alerts_severity_check" CHECK (("severity" = ANY (ARRAY['low'::"text", 'medium'::"text", 'high'::"text", 'critical'::"text"])))
);


ALTER TABLE "public"."maintenance_alerts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_checklists" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid",
    "name" "text" NOT NULL,
    "description" "text",
    "frequency" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "created_by" "uuid",
    "machine_type" "text" NOT NULL,
    "maintenance_type" "text",
    "items" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "total_estimated_time" integer DEFAULT 0 NOT NULL
);


ALTER TABLE "public"."maintenance_checklists" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "schedule_id" "uuid",
    "maintenance_type" "public"."maintenance_type" NOT NULL,
    "technician_name" "text" NOT NULL,
    "start_date" timestamp with time zone NOT NULL,
    "end_date" timestamp with time zone,
    "actual_duration_hours" numeric(5,2),
    "status" "public"."maintenance_status" DEFAULT 'in_progress'::"public"."maintenance_status" NOT NULL,
    "description" "text",
    "issues_found" "text",
    "parts_replaced" "text",
    "cost" numeric(10,2) DEFAULT 0,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."maintenance_logs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_programs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "machine_model" "text" NOT NULL,
    "machine_id" "uuid",
    "description" "text",
    "source_language" "text" DEFAULT 'es'::"text" NOT NULL,
    "manual_source" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."maintenance_programs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_schedules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "maintenance_type" "public"."maintenance_type" NOT NULL,
    "frequency_days" integer DEFAULT 30 NOT NULL,
    "last_maintenance_date" timestamp with time zone,
    "next_maintenance_date" timestamp with time zone NOT NULL,
    "description" "text",
    "estimated_duration_hours" numeric(5,2) DEFAULT 2,
    "status" "public"."maintenance_status" DEFAULT 'scheduled'::"public"."maintenance_status" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "frequency_usage" numeric,
    "last_maintenance_usage" numeric,
    "system_id" "uuid",
    "checklist_id" "uuid"
);


ALTER TABLE "public"."maintenance_schedules" OWNER TO "postgres";


COMMENT ON COLUMN "public"."maintenance_schedules"."frequency_usage" IS 'Cada cuánto uso vence la pauta, en la usage_unit de la máquina. Convive con frequency_days: vence lo que ocurra PRIMERO. Una Ryobi se lubrica cada N impresiones; una Roland cada N horas; y si la máquina estuvo parada, el calendario igual la hace vencer.';



COMMENT ON COLUMN "public"."maintenance_schedules"."checklist_id" IS 'Qué hacer cuando esta pauta vence. Nullable: una pauta puede existir antes de tener checklist, y "Vencimientos" avisa cuando falta.';



CREATE TABLE IF NOT EXISTS "public"."maintenance_task_completions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "work_order_id" "uuid" NOT NULL,
    "task_id" "uuid" NOT NULL,
    "completed" boolean DEFAULT false,
    "completed_at" timestamp with time zone,
    "completed_by" "uuid",
    "time_spent_minutes" integer DEFAULT 0,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."maintenance_task_completions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_tasks" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "checklist_id" "uuid" NOT NULL,
    "task_number" integer NOT NULL,
    "description" "text" NOT NULL,
    "estimated_minutes" integer DEFAULT 15,
    "requires_parts" boolean DEFAULT false,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."maintenance_tasks" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."maintenance_work_orders" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "checklist_id" "uuid",
    "machine_id" "uuid" NOT NULL,
    "ot_id" "uuid",
    "assigned_to" "uuid",
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "priority" integer DEFAULT 3,
    "scheduled_date" timestamp with time zone NOT NULL,
    "started_at" timestamp with time zone,
    "completed_at" timestamp with time zone,
    "total_time_minutes" integer DEFAULT 0,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "created_by" "uuid",
    "work_order_type" "text" DEFAULT 'preventivo'::"text" NOT NULL,
    "title" "text",
    "fault_description" "text",
    "part_id" "uuid",
    "system_id" "uuid",
    "usage_at_creation" numeric,
    "schedule_id" "uuid",
    "completed_items" "jsonb",
    "notified_at" timestamp with time zone,
    "avance_pendiente" boolean DEFAULT false NOT NULL,
    "avance_aprobado_por" "uuid",
    "avance_aprobado_en" timestamp with time zone,
    "cerrada_desde" "text",
    CONSTRAINT "maintenance_work_orders_avance_aprobado_completo" CHECK (((("avance_aprobado_por" IS NULL) AND ("avance_aprobado_en" IS NULL)) OR (("avance_aprobado_por" IS NOT NULL) AND ("avance_aprobado_en" IS NOT NULL)))),
    CONSTRAINT "maintenance_work_orders_cerrada_desde_valida" CHECK ((("cerrada_desde" IS NULL) OR ("cerrada_desde" = ANY (ARRAY['sesion'::"text", 'etiqueta'::"text"])))),
    CONSTRAINT "maintenance_work_orders_work_order_type_check" CHECK (("work_order_type" = ANY (ARRAY['preventivo'::"text", 'correctivo'::"text", 'mejora'::"text"]))),
    CONSTRAINT "orden_describe_el_trabajo" CHECK (((("work_order_type" = 'preventivo'::"text") AND ("checklist_id" IS NOT NULL)) OR (("work_order_type" <> 'preventivo'::"text") AND (("title" IS NOT NULL) OR ("fault_description" IS NOT NULL)))))
);


ALTER TABLE "public"."maintenance_work_orders" OWNER TO "postgres";


COMMENT ON COLUMN "public"."maintenance_work_orders"."assigned_to" IS 'Quién hace el trabajo: employees.id, no un usuario del sistema. Un mecánico no necesita cuenta en la app para que le asignen una orden.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."work_order_type" IS 'preventivo sigue una pauta (checklist); correctivo nace de una falla y describe qué pasó; mejora es intervención planificada que no es ninguna de las dos.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."usage_at_creation" IS 'Contador de la máquina al emitir la orden. Comparado con last_replaced_usage de la pieza, dice a cuánto uso falló de verdad — que es como se corrige una vida útil mal estimada.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."schedule_id" IS 'De qué pauta nació esta orden, si nació de una. Null en correctivas. Al completarse una orden con schedule_id, la pauta avanza su reloj (last_maintenance_date/usage) -- es lo que evita que quede vencida para siempre.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."completed_items" IS 'Snapshot de la checklist al momento de ejecutar: qué ítems había, cuáles se marcaron, cuándo y por quién, y las notas de cada uno. No es un join a maintenance_checklists -- es lo que de verdad se hizo, congelado, aunque la checklist se edite después.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."notified_at" IS 'Cuándo se avisó (in-app + WhatsApp, ver notifyScheduleDue) que esta orden nació de una pauta vencida. Null = todavía no se pudo avisar -- el cron de mañana lo reintenta, no lo salta.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."avance_pendiente" IS 'La orden se cerro pero la pauta NO se avanzo. Lo pone el cierre desde la etiqueta QR, donde no hay persona identificada. Un supervisor lo aprueba y ahi se mueve la fecha.';



COMMENT ON COLUMN "public"."maintenance_work_orders"."cerrada_desde" IS 'De donde vino el cierre: sesion (persona identificada) o etiqueta (QR de la maquina, sin sesion).';



CREATE OR REPLACE VIEW "public"."material_cost_v" WITH ("security_invoker"='true') AS
 SELECT "i"."id" AS "item_id",
    "i"."sku",
    "i"."name",
    "i"."unit",
    ("i"."category")::"text" AS "category",
    "i"."estimated_unit_cost",
    (COALESCE(("sum"(("l"."quantity_received" * "l"."unit_cost")) / NULLIF("sum"("l"."quantity_received"), (0)::numeric)), "i"."estimated_unit_cost"))::numeric(14,4) AS "weighted_cost",
    "count"("l"."id") AS "lot_count",
    (COALESCE("sum"("l"."quantity_received"), (0)::numeric))::numeric(14,3) AS "total_received",
    ( SELECT "l2"."unit_cost"
           FROM "public"."inventory_lots" "l2"
          WHERE ("l2"."item_id" = "i"."id")
          ORDER BY "l2"."received_date" DESC, "l2"."created_at" DESC
         LIMIT 1) AS "latest_cost",
    ( SELECT "l2"."received_date"
           FROM "public"."inventory_lots" "l2"
          WHERE ("l2"."item_id" = "i"."id")
          ORDER BY "l2"."received_date" DESC, "l2"."created_at" DESC
         LIMIT 1) AS "latest_received",
    "i"."sheet_width_cm",
    "i"."sheet_height_cm",
    "i"."grammage_gsm",
    "i"."sheets_per_package"
   FROM ("public"."inventory_items" "i"
     LEFT JOIN "public"."inventory_lots" "l" ON (("l"."item_id" = "i"."id")))
  WHERE ("i"."is_active" = true)
  GROUP BY "i"."id", "i"."sku", "i"."name", "i"."unit", "i"."category", "i"."estimated_unit_cost", "i"."sheet_width_cm", "i"."sheet_height_cm", "i"."grammage_gsm", "i"."sheets_per_package";


ALTER VIEW "public"."material_cost_v" OWNER TO "postgres";


COMMENT ON VIEW "public"."material_cost_v" IS 'Costo por material: estimado, ponderado real de lotes y último de compra, más la geometría del pliego para convertir entre resma, pliego y kilo.';



CREATE TABLE IF NOT EXISTS "public"."movement_types" (
    "code" "public"."inventory_tx_type" NOT NULL,
    "label" "text" NOT NULL,
    "direction" "text" NOT NULL,
    "requires_ot" boolean DEFAULT false NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    CONSTRAINT "movement_types_direction_check" CHECK (("direction" = ANY (ARRAY['in'::"text", 'out'::"text"])))
);


ALTER TABLE "public"."movement_types" OWNER TO "postgres";


COMMENT ON TABLE "public"."movement_types" IS 'Qué significa cada tipo de movimiento: si suma o resta stock (direction) y si exige OT
   (requires_ot). Fuente única para el trigger de sincronización y para la validación de la
   ruta de movimientos — antes cada uno tenía su propia copia de esta regla.';



CREATE TABLE IF NOT EXISTS "public"."notifications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "type" "public"."notification_type" NOT NULL,
    "title" "text" NOT NULL,
    "message" "text",
    "resource_type" "text",
    "resource_id" "uuid",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "is_read" boolean DEFAULT false NOT NULL,
    "read_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."notifications" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."purchase_invoices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "purchase_id" "uuid" NOT NULL,
    "invoice_number" "text" NOT NULL,
    "invoice_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "amount" numeric(16,2) DEFAULT 0 NOT NULL,
    "status" "public"."factura_compra_status" DEFAULT 'received'::"public"."factura_compra_status" NOT NULL,
    "matched_at" timestamp with time zone,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "issuer_rut" "text",
    "net" numeric(16,2),
    "vat" numeric(16,2),
    "match_status" "text",
    "match_notes" "text",
    "recorded_by" "uuid",
    "approved_by" "uuid",
    "approved_at" timestamp with time zone,
    "closure_reason" "text",
    CONSTRAINT "facturas_cuadran" CHECK ((("net" IS NULL) OR ("vat" IS NULL) OR ("amount" IS NULL) OR ("abs"((("net" + "vat") - "amount")) <= (1)::numeric))),
    CONSTRAINT "facturas_match_status_valido" CHECK ((("match_status" IS NULL) OR ("match_status" = ANY (ARRAY['ok'::"text", 'en_revision'::"text", 'con_diferencia'::"text"]))))
);


ALTER TABLE "public"."purchase_invoices" OWNER TO "postgres";


COMMENT ON TABLE "public"."purchase_invoices" IS 'Factura de compra (supplier invoice) reconciled against an OC (purchases). On match/paid, sync_purchase_ledger turns the OC''s committed cost into an actual cost on the linked OT.';



COMMENT ON COLUMN "public"."purchase_invoices"."approved_by" IS 'Quién marcó la factura matched/paid. Se registra siempre que se cierra, con o sin diferencia.';



COMMENT ON COLUMN "public"."purchase_invoices"."closure_reason" IS 'Por qué se cerró (matched/paid) una factura cuyo calce mostraba con_diferencia. Obligatorio sólo en ese caso — ver facturas_diferencia_exige_motivo.';



CREATE OR REPLACE VIEW "public"."oc_billing" WITH ("security_invoker"='true') AS
 SELECT "p"."id",
    "p"."oc_number",
    "p"."ot_id",
    "o"."ot_number",
    "p"."supplier",
    "p"."supplier_rut",
    "p"."status",
    "p"."purchase_date",
    "p"."expected_date",
    "p"."total_cost",
    "p"."notes",
    "p"."created_at",
    COALESCE("inv"."invoiced_total", (0)::numeric) AS "invoiced_total",
    COALESCE("inv"."invoice_count", (0)::bigint) AS "invoice_count",
    COALESCE("inv"."matched_count", (0)::bigint) AS "matched_count",
    (COALESCE("p"."total_cost", (0)::numeric) - COALESCE("inv"."invoiced_total", (0)::numeric)) AS "variance"
   FROM (("public"."purchases" "p"
     LEFT JOIN "public"."ots" "o" ON (("o"."id" = "p"."ot_id")))
     LEFT JOIN LATERAL ( SELECT "sum"("pi"."amount") AS "invoiced_total",
            "count"(*) AS "invoice_count",
            "count"(*) FILTER (WHERE ("pi"."status" = ANY (ARRAY['matched'::"public"."factura_compra_status", 'paid'::"public"."factura_compra_status"]))) AS "matched_count"
           FROM "public"."purchase_invoices" "pi"
          WHERE ("pi"."purchase_id" = "p"."id")) "inv" ON (true));


ALTER VIEW "public"."oc_billing" OWNER TO "postgres";


COMMENT ON VIEW "public"."oc_billing" IS 'OC roll-up for Compras: OC + linked OT + invoiced total / match state / variance (total_cost - invoiced).';



CREATE OR REPLACE VIEW "public"."oc_conciliacion" WITH ("security_invoker"='true') AS
 SELECT "p"."id",
    "p"."oc_number",
    "p"."status",
    "p"."supplier",
    "p"."supplier_rut",
    "p"."ot_id",
    "o"."ot_number",
    "p"."issued_at",
    "p"."created_at",
    "p"."expected_date",
    "p"."purchase_date",
    "p"."notes",
    "p"."total_cost" AS "pedido",
    COALESCE("rec"."recibido_valorizado", (0)::numeric) AS "recibido",
    COALESCE("inv"."facturado", (0)::numeric) AS "facturado",
    (COALESCE("p"."total_cost", (0)::numeric) - COALESCE("rec"."recibido_valorizado", (0)::numeric)) AS "brecha_recepcion",
    (COALESCE("rec"."recibido_valorizado", (0)::numeric) - COALESCE("inv"."facturado", (0)::numeric)) AS "brecha_facturacion",
    COALESCE("rec"."lotes", (0)::bigint) AS "lotes",
    COALESCE("rec"."certificados_vencidos", (0)::bigint) AS "certificados_vencidos",
    "p"."total_cost",
    COALESCE("inv"."facturado", (0)::numeric) AS "invoiced_total",
    COALESCE("inv"."cantidad_facturas", (0)::bigint) AS "invoice_count",
    COALESCE("inv"."conciliadas", (0)::bigint) AS "matched_count",
    (COALESCE("p"."total_cost", (0)::numeric) - COALESCE("inv"."facturado", (0)::numeric)) AS "variance"
   FROM ((("public"."purchases" "p"
     LEFT JOIN "public"."ots" "o" ON (("o"."id" = "p"."ot_id")))
     LEFT JOIN LATERAL ( SELECT "sum"(("l"."quantity_received" * COALESCE("l"."unit_cost", (0)::numeric))) AS "recibido_valorizado",
            "count"(*) AS "lotes",
            "count"(*) FILTER (WHERE (("l"."certification_expires_on" IS NOT NULL) AND ("l"."certification_expires_on" < CURRENT_DATE))) AS "certificados_vencidos"
           FROM "public"."inventory_lots" "l"
          WHERE ("l"."purchase_id" = "p"."id")) "rec" ON (true))
     LEFT JOIN LATERAL ( SELECT "sum"("i"."amount") AS "facturado",
            "count"(*) AS "cantidad_facturas",
            "count"(*) FILTER (WHERE ("i"."status" = ANY (ARRAY['matched'::"public"."factura_compra_status", 'paid'::"public"."factura_compra_status"]))) AS "conciliadas"
           FROM "public"."purchase_invoices" "i"
          WHERE ("i"."purchase_id" = "p"."id")) "inv" ON (true));


ALTER VIEW "public"."oc_conciliacion" OWNER TO "postgres";


COMMENT ON VIEW "public"."oc_conciliacion" IS 'Calce a tres bandas: pedido / recibido / facturado, con las dos brechas separadas — bodega y cuentas por pagar son problemas distintos. Mantiene los alias del contrato anterior de oc_billing.';



CREATE SEQUENCE IF NOT EXISTS "public"."oc_number_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."oc_number_seq" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ot_approvals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "requested_by" "uuid",
    "approver_id" "uuid",
    "status" "public"."ot_approval_status" DEFAULT 'pending'::"public"."ot_approval_status" NOT NULL,
    "comments" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "resolved_at" timestamp with time zone,
    "decision" "text",
    "reject_reason" "text",
    "proofed_on" "text",
    "file_sha256" "text",
    "approver_name" "text",
    "approver_email" "text",
    "approver_role" "text",
    "decided_at" timestamp with time zone,
    "source_ip" "inet",
    "round" integer DEFAULT 1 NOT NULL,
    "recorded_by" "uuid",
    "confirmed_via" "text",
    "vb_id" "uuid",
    CONSTRAINT "ot_approvals_contra_que_valido" CHECK ((("proofed_on" IS NULL) OR ("proofed_on" = ANY (ARRAY['pdf'::"text", 'prueba_fisica'::"text", 'maqueta'::"text"])))),
    CONSTRAINT "ot_approvals_decidida_tiene_quien_y_cuando" CHECK ((("decision" IS NULL) OR (("recorded_by" IS NOT NULL) AND ("decided_at" IS NOT NULL) AND ("confirmed_via" IS NOT NULL)))),
    CONSTRAINT "ot_approvals_decision_valida" CHECK ((("decision" IS NULL) OR ("decision" = ANY (ARRAY['approved'::"text", 'rejected'::"text"])))),
    CONSTRAINT "ot_approvals_medio_valido" CHECK ((("confirmed_via" IS NULL) OR ("confirmed_via" = ANY (ARRAY['correo'::"text", 'whatsapp'::"text", 'telefono'::"text", 'presencial'::"text", 'portal'::"text"])))),
    CONSTRAINT "ot_approvals_motivo_valido" CHECK ((("reject_reason" IS NULL) OR ("reject_reason" = ANY (ARRAY['texto'::"text", 'color'::"text", 'estructura'::"text", 'otro'::"text"])))),
    CONSTRAINT "ot_approvals_nombre_no_es_marcador" CHECK ((("approver_name" IS NULL) OR ("lower"("btrim"("approver_name")) <> ALL (ARRAY['cliente'::"text", 'client'::"text", 'el cliente'::"text", 'n/a'::"text", '-'::"text"])))),
    CONSTRAINT "ot_approvals_rechazo_dice_por_que" CHECK ((("decision" IS DISTINCT FROM 'rejected'::"text") OR ("reject_reason" IS NOT NULL)))
);


ALTER TABLE "public"."ot_approvals" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_approvals" IS 'RLS activo y sin policies a propósito (20261014120000): se lee sólo por service-role desde rutas de API.';



COMMENT ON COLUMN "public"."ot_approvals"."file_sha256" IS 'Huella del archivo exacto que se aprobó. Sin esto, «nos aprobaron otra versión» es indefendible.';



COMMENT ON COLUMN "public"."ot_approvals"."decided_at" IS 'Reloj del SERVIDOR, no el del navegador de quien marca.';



COMMENT ON COLUMN "public"."ot_approvals"."round" IS 'Qué vuelta de prueba fue. Cada vuelta cuesta plata (ver maqueta.ts) y hoy nadie las cuenta.';



COMMENT ON COLUMN "public"."ot_approvals"."recorded_by" IS 'El vendedor que marcó la decisión. Es el responsable del registro: el cliente no entra al sistema.';



COMMENT ON COLUMN "public"."ot_approvals"."confirmed_via" IS 'Por qué medio lo confirmó el cliente. Un correo se puede ir a buscar; un «me dijo que sí» no.';



CREATE TABLE IF NOT EXISTS "public"."ot_attachments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid",
    "draft_id" "uuid",
    "filename" "text" NOT NULL,
    "storage_path" "text" NOT NULL,
    "file_size" integer,
    "mime_type" "text",
    "uploaded_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "vb_id" "uuid",
    CONSTRAINT "attachment_belongs_to_ot_draft_or_vb" CHECK ((("ot_id" IS NOT NULL) OR ("draft_id" IS NOT NULL) OR ("vb_id" IS NOT NULL)))
);


ALTER TABLE "public"."ot_attachments" OWNER TO "postgres";


COMMENT ON COLUMN "public"."ot_attachments"."vb_id" IS 'Evidencia visual de un Visto Bueno: lo que el cliente está aprobando al firmar. El servidor rechaza firmar un VB que no tenga al menos una imagen anclada aquí (auditoría 2026-07).';



CREATE OR REPLACE VIEW "public"."ot_certificacion" WITH ("security_invoker"='true') AS
 SELECT "o"."id" AS "ot_id",
    "o"."ot_number",
    "o"."client_name",
    "count"(DISTINCT "l"."id") AS "lotes_consumidos",
    "count"(DISTINCT "l"."id") FILTER (WHERE (("l"."certification_code" IS NULL) AND COALESCE("i"."is_certification_required", false))) AS "lotes_sin_certificado",
    "count"(DISTINCT "l"."id") FILTER (WHERE (("l"."certification_expires_on" IS NOT NULL) AND ("l"."certification_expires_on" < "t"."fecha_consumo"))) AS "lotes_vencidos_al_usar",
    "count"(DISTINCT "l"."id") FILTER (WHERE "t"."autorizado") AS "lotes_con_desviacion",
        CASE
            WHEN ("count"(DISTINCT "l"."id") = 0) THEN 'sin_consumo'::"text"
            WHEN ("count"(DISTINCT "l"."id") FILTER (WHERE ((NOT "t"."autorizado") AND ((("l"."certification_code" IS NULL) AND COALESCE("i"."is_certification_required", false)) OR (("l"."certification_expires_on" IS NOT NULL) AND ("l"."certification_expires_on" < "t"."fecha_consumo"))))) > 0) THEN 'no_conforme'::"text"
            WHEN ("count"(DISTINCT "l"."id") FILTER (WHERE "t"."autorizado") > 0) THEN 'con_desviacion_autorizada'::"text"
            ELSE 'conforme'::"text"
        END AS "veredicto"
   FROM ((("public"."ots" "o"
     LEFT JOIN LATERAL ( SELECT DISTINCT ON ("tx"."lot_id") "tx"."lot_id",
            ("tx"."created_at")::"date" AS "fecha_consumo",
            "tx"."authorized_deviation" AS "autorizado"
           FROM "public"."inventory_stock_transactions" "tx"
          WHERE (("tx"."work_order_id" = "o"."id") AND ("tx"."tx_type" = 'consumption'::"public"."inventory_tx_type") AND ("tx"."lot_id" IS NOT NULL))
          ORDER BY "tx"."lot_id", "tx"."created_at") "t" ON (true))
     LEFT JOIN "public"."inventory_lots" "l" ON (("l"."id" = "t"."lot_id")))
     LEFT JOIN "public"."inventory_items" "i" ON (("i"."id" = "l"."item_id")))
  GROUP BY "o"."id", "o"."ot_number", "o"."client_name";


ALTER VIEW "public"."ot_certificacion" OWNER TO "postgres";


COMMENT ON VIEW "public"."ot_certificacion" IS 'Un veredicto por OT. Distingue la desviación AUTORIZADA de la que se escapó: para una auditoría no son el mismo hallazgo.';



CREATE TABLE IF NOT EXISTS "public"."ot_requirements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "kind" "text" NOT NULL,
    "description" "text" NOT NULL,
    "item_id" "uuid",
    "quantity" numeric(14,2),
    "unit" "text",
    "source" "text" DEFAULT 'comprar'::"text" NOT NULL,
    "purchase_id" "uuid",
    "lot_id" "uuid",
    "status" "text" DEFAULT 'pendiente'::"text" NOT NULL,
    "notes" "text",
    "resolved_at" timestamp with time zone,
    "resolved_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "ot_requirements_kind_valido" CHECK (("kind" = ANY (ARRAY['papel'::"text", 'tinta_especial'::"text", 'envase'::"text", 'servicio'::"text", 'insumo'::"text", 'herramental'::"text", 'otro'::"text"]))),
    CONSTRAINT "ot_requirements_resuelto_tiene_rastro" CHECK ((("status" <> 'resuelto'::"text") OR ("source" = 'tercerizar'::"text") OR ("purchase_id" IS NOT NULL) OR ("lot_id" IS NOT NULL))),
    CONSTRAINT "ot_requirements_source_valido" CHECK (("source" = ANY (ARRAY['comprar'::"text", 'bodega'::"text", 'tercerizar'::"text"]))),
    CONSTRAINT "ot_requirements_status_valido" CHECK (("status" = ANY (ARRAY['pendiente'::"text", 'en_curso'::"text", 'resuelto'::"text", 'no_aplica'::"text"]))),
    CONSTRAINT "ot_requirements_un_solo_camino" CHECK ((("purchase_id" IS NULL) OR ("lot_id" IS NULL)))
);


ALTER TABLE "public"."ot_requirements" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_requirements" IS 'Todo lo que una OT necesita para producirse, con el camino por el que se consigue. Lo de bodega no lleva OC: ya está.';



COMMENT ON COLUMN "public"."ot_requirements"."kind" IS 'Para qué sirve la cosa, no qué es: decide quién la consigue y por qué camino. `herramental` son troqueles, clichés y matrices — lo que más plazo agrega.';



COMMENT ON COLUMN "public"."ot_requirements"."source" IS 'comprar (OC a proveedor) · bodega (stock existente, sin compra) · tercerizar (servicio de un tercero).';



CREATE OR REPLACE VIEW "public"."ot_compras_estado" WITH ("security_invoker"='true') AS
 SELECT "o"."id" AS "ot_id",
    "o"."ot_number",
    "o"."status",
    "count"("r"."id") AS "requisitos",
    "count"("r"."id") FILTER (WHERE ("r"."status" = 'resuelto'::"text")) AS "resueltos",
    "count"("r"."id") FILTER (WHERE ("r"."status" = ANY (ARRAY['pendiente'::"text", 'en_curso'::"text"]))) AS "pendientes",
    "count"("r"."id") FILTER (WHERE (("r"."source" = 'comprar'::"text") AND ("r"."status" <> 'resuelto'::"text"))) AS "por_comprar",
    "count"("r"."id") FILTER (WHERE (("r"."source" = 'bodega'::"text") AND ("r"."status" <> 'resuelto'::"text"))) AS "por_sacar",
    "count"("r"."id") FILTER (WHERE (("r"."source" = 'tercerizar'::"text") AND ("r"."status" <> 'resuelto'::"text"))) AS "por_tercerizar",
        CASE
            WHEN ("count"("r"."id") = 0) THEN 'sin_cargar'::"text"
            WHEN ("count"("r"."id") FILTER (WHERE ("r"."status" = ANY (ARRAY['pendiente'::"text", 'en_curso'::"text"]))) = 0) THEN 'completo'::"text"
            ELSE 'pendiente'::"text"
        END AS "estado"
   FROM ("public"."ots" "o"
     LEFT JOIN "public"."ot_requirements" "r" ON ((("r"."ot_id" = "o"."id") AND ("r"."status" <> 'no_aplica'::"text"))))
  GROUP BY "o"."id", "o"."ot_number", "o"."status";


ALTER VIEW "public"."ot_compras_estado" OWNER TO "postgres";


COMMENT ON VIEW "public"."ot_compras_estado" IS 'Cuánto le falta a una OT para poder producirse, contando los tres caminos. La etapa avanza cuando no queda nada pendiente.';



CREATE TABLE IF NOT EXISTS "public"."ot_cost_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "kind" "public"."cost_line_kind" NOT NULL,
    "category" "public"."cost_line_category" DEFAULT 'other'::"public"."cost_line_category" NOT NULL,
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "description" "text" NOT NULL,
    "quantity" numeric(14,3) DEFAULT 0 NOT NULL,
    "unit" "text" DEFAULT 'unit'::"text" NOT NULL,
    "unit_cost" numeric(14,4) DEFAULT 0 NOT NULL,
    "total" numeric(16,2) GENERATED ALWAYS AS ("round"(("quantity" * "unit_cost"))) STORED,
    "ref_type" "text",
    "ref_id" "uuid",
    "occurred_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "recorded_by" "uuid",
    "approved_by" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "employee_id" "uuid",
    CONSTRAINT "ot_cost_lines_quantity_check" CHECK ((("quantity" >= (0)::numeric) OR ("source" = 'devolucion'::"text") OR (("source" = 'anulacion'::"text") AND ("ref_type" = 'correccion'::"text") AND ("ref_id" IS NOT NULL)))),
    CONSTRAINT "ot_cost_lines_unit_cost_check" CHECK (("unit_cost" >= (0)::numeric))
);


ALTER TABLE "public"."ot_cost_lines" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_cost_lines" IS 'Unified OT cost ledger: every estimate/actual cost event in one place. Roll-up via ot_cost_summary. See docs/spec-cost-ledger-and-vb.md.';



COMMENT ON COLUMN "public"."ot_cost_lines"."employee_id" IS 'Persona a la que corresponde una línea de mano de obra (category = labor). NULL en líneas que no son de una persona.';



CREATE OR REPLACE VIEW "public"."ot_cost_summary" WITH ("security_invoker"='true') AS
 SELECT "o"."id" AS "ot_id",
    "o"."ot_number",
    "o"."client_name",
    COALESCE("o"."total_price", (0)::numeric) AS "revenue",
    COALESCE("sum"("cl"."total") FILTER (WHERE ("cl"."kind" = 'estimate'::"public"."cost_line_kind")), (0)::numeric) AS "estimated_cost",
    COALESCE("sum"("cl"."total") FILTER (WHERE ("cl"."kind" = 'actual'::"public"."cost_line_kind")), (0)::numeric) AS "actual_cost",
    COALESCE("sum"("cl"."total") FILTER (WHERE (("cl"."kind" = 'actual'::"public"."cost_line_kind") AND ("cl"."category" = 'material'::"public"."cost_line_category"))), (0)::numeric) AS "material_actual",
    COALESCE("sum"("cl"."total") FILTER (WHERE (("cl"."kind" = 'actual'::"public"."cost_line_kind") AND ("cl"."category" = 'labor'::"public"."cost_line_category"))), (0)::numeric) AS "labor_actual",
    COALESCE("sum"("cl"."total") FILTER (WHERE (("cl"."kind" = 'actual'::"public"."cost_line_kind") AND ("cl"."category" = 'machine'::"public"."cost_line_category"))), (0)::numeric) AS "machine_actual",
    COALESCE("sum"("cl"."total") FILTER (WHERE (("cl"."kind" = 'actual'::"public"."cost_line_kind") AND ("cl"."category" = ANY (ARRAY['finishing'::"public"."cost_line_category", 'outsourced'::"public"."cost_line_category", 'overhead'::"public"."cost_line_category", 'other'::"public"."cost_line_category"])))), (0)::numeric) AS "other_actual",
    (COALESCE("o"."total_price", (0)::numeric) - COALESCE("sum"("cl"."total") FILTER (WHERE ("cl"."kind" = 'actual'::"public"."cost_line_kind")), (0)::numeric)) AS "gross_margin"
   FROM ("public"."ots" "o"
     LEFT JOIN "public"."ot_cost_lines" "cl" ON (("cl"."ot_id" = "o"."id")))
  GROUP BY "o"."id", "o"."ot_number", "o"."client_name", "o"."total_price";


ALTER VIEW "public"."ot_cost_summary" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ot_drafts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "title" "text",
    "form_data" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "step" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."ot_drafts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ot_financials" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "material_cost" numeric(16,2),
    "labor_cost" numeric(16,2),
    "machine_cost" numeric(16,2),
    "energy_cost" numeric(16,2),
    "outsourcing_cost" numeric(16,2),
    "overhead_cost" numeric(16,2),
    "hours_spent" numeric,
    "revenue" numeric(16,2),
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "total_cost" numeric(16,2) GENERATED ALWAYS AS ((((((COALESCE("material_cost", (0)::numeric) + COALESCE("labor_cost", (0)::numeric)) + COALESCE("machine_cost", (0)::numeric)) + COALESCE("overhead_cost", (0)::numeric)) + COALESCE("outsourcing_cost", (0)::numeric)) + COALESCE("energy_cost", (0)::numeric))) STORED,
    "profit" numeric(16,2) GENERATED ALWAYS AS ((COALESCE("revenue", (0)::numeric) - (((((COALESCE("material_cost", (0)::numeric) + COALESCE("labor_cost", (0)::numeric)) + COALESCE("machine_cost", (0)::numeric)) + COALESCE("overhead_cost", (0)::numeric)) + COALESCE("outsourcing_cost", (0)::numeric)) + COALESCE("energy_cost", (0)::numeric)))) STORED
);


ALTER TABLE "public"."ot_financials" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_financials" IS 'MIGRADA a ot_cost_lines el 2026-08-01 (P1 de la auditoría de Analítica). Ningún código debe leerla ni escribirla. Se conserva sólo como respaldo de la migración; la verdad de costo es ot_cost_lines + la vista ot_cost_summary.';



COMMENT ON COLUMN "public"."ot_financials"."total_cost" IS 'Suma de TODAS las partidas, tercerizado incluido. Antes lo omitía: un trabajo hecho afuera reportaba un costo que dejaba fuera justamente lo que lo encareció.';



CREATE TABLE IF NOT EXISTS "public"."sales_invoices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "invoice_number" "text" DEFAULT ('FV-'::"text" || "lpad"(("nextval"('"public"."fv_number_seq"'::"regclass"))::"text", 5, '0'::"text")) NOT NULL,
    "ot_id" "uuid",
    "client_id" "uuid",
    "client_name" "text",
    "net_amount" numeric(16,2) DEFAULT 0 NOT NULL,
    "tax_amount" numeric(16,2) DEFAULT 0 NOT NULL,
    "total_amount" numeric(16,2) DEFAULT 0 NOT NULL,
    "status" "public"."sales_invoice_status" DEFAULT 'issued'::"public"."sales_invoice_status" NOT NULL,
    "issued_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "due_date" "date",
    "paid_date" "date",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "dte_type" smallint,
    "dte_status" "public"."dte_status" DEFAULT 'not_sent'::"public"."dte_status" NOT NULL,
    "dte_provider" "text",
    "dte_provider_id" "text",
    "dte_folio" "text",
    "dte_idempotency_key" "uuid",
    "dte_errors" "jsonb",
    "dte_sent_at" timestamp with time zone,
    "dte_checked_at" timestamp with time zone
);


ALTER TABLE "public"."sales_invoices" OWNER TO "postgres";


COMMENT ON TABLE "public"."sales_invoices" IS 'Factura de venta (DTE): bills one or more guías de despacho for an OT. Revenue realization vs the quoted price.';



COMMENT ON COLUMN "public"."sales_invoices"."dte_idempotency_key" IS 'Se escribe antes de llamar al proveedor; un reintento usa la misma llave y no emite dos veces.';



CREATE OR REPLACE VIEW "public"."ot_fulfillment" WITH ("security_invoker"='true') AS
 SELECT "o"."id" AS "ot_id",
    "o"."ot_number",
    "o"."client_name",
    "o"."status",
    "o"."quantity" AS "ordered_qty",
    COALESCE("o"."total_price", (0)::numeric) AS "quoted_price",
    COALESCE("d"."dispatched_qty", (0)::bigint) AS "dispatched_qty",
    COALESCE("d"."guide_count", (0)::bigint) AS "guide_count",
    COALESCE("s"."invoiced_total", (0)::numeric) AS "invoiced_total",
    COALESCE("s"."paid_total", (0)::numeric) AS "paid_total",
        CASE
            WHEN ("o"."quantity" > 0) THEN "round"(((100.0 * (COALESCE("d"."dispatched_qty", (0)::bigint))::numeric) / ("o"."quantity")::numeric), 1)
            ELSE (0)::numeric
        END AS "dispatched_pct"
   FROM (("public"."ots" "o"
     LEFT JOIN ( SELECT "dispatch_guides"."ot_id",
            "sum"("dispatch_guides"."quantity") AS "dispatched_qty",
            "count"(*) AS "guide_count"
           FROM "public"."dispatch_guides"
          WHERE ("dispatch_guides"."status" <> 'cancelled'::"public"."dispatch_status")
          GROUP BY "dispatch_guides"."ot_id") "d" ON (("d"."ot_id" = "o"."id")))
     LEFT JOIN ( SELECT "sales_invoices"."ot_id",
            "sum"("sales_invoices"."total_amount") AS "invoiced_total",
            "sum"("sales_invoices"."total_amount") FILTER (WHERE ("sales_invoices"."status" = 'paid'::"public"."sales_invoice_status")) AS "paid_total"
           FROM "public"."sales_invoices"
          WHERE ("sales_invoices"."status" <> 'cancelled'::"public"."sales_invoice_status")
          GROUP BY "sales_invoices"."ot_id") "s" ON (("s"."ot_id" = "o"."id")));


ALTER VIEW "public"."ot_fulfillment" OWNER TO "postgres";


COMMENT ON VIEW "public"."ot_fulfillment" IS 'Per-OT fulfillment: dispatched vs ordered units, invoiced/paid vs quoted price.';



CREATE TABLE IF NOT EXISTS "public"."ot_machine_schedule" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "scheduled_start" timestamp with time zone,
    "scheduled_end" timestamp with time zone,
    "actual_start" timestamp with time zone,
    "actual_end" timestamp with time zone,
    "estimated_hours" numeric(8,2),
    "hours_override" numeric(8,2),
    "sheet_width_cm" numeric(8,2),
    "sheet_height_cm" numeric(8,2),
    "calc_sheets" integer,
    "paper_type_label" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "plan_step" "text",
    CONSTRAINT "ot_machine_schedule_calc_sheets_check" CHECK ((("calc_sheets" IS NULL) OR ("calc_sheets" >= 0))),
    CONSTRAINT "ot_machine_schedule_estimated_hours_check" CHECK ((("estimated_hours" IS NULL) OR ("estimated_hours" >= (0)::numeric))),
    CONSTRAINT "ot_machine_schedule_hours_override_check" CHECK ((("hours_override" IS NULL) OR ("hours_override" >= (0)::numeric))),
    CONSTRAINT "ot_machine_schedule_plan_step_check" CHECK ((("plan_step" IS NULL) OR ("plan_step" = ANY (ARRAY['corte_inicial'::"text", 'offset'::"text", 'digital'::"text", 'laminado'::"text", 'troquelado'::"text", 'corte_final'::"text", 'desglose'::"text", 'plegado'::"text", 'terminaciones'::"text", 'tercerizado'::"text", 'revision_etiquetas'::"text", 'embalaje'::"text", 'despacho'::"text"]))))
);


ALTER TABLE "public"."ot_machine_schedule" OWNER TO "postgres";


COMMENT ON COLUMN "public"."ot_machine_schedule"."plan_step" IS 'Etapa del plan de producción que ocupa este bloque (PLAN_STEP_KEYS en src/lib/production-route.ts). NULL en filas antiguas: se infiere del tipo de máquina.';



CREATE TABLE IF NOT EXISTS "public"."ot_operations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "category" "public"."ot_operation_category" NOT NULL,
    "name" "text" NOT NULL,
    "unit" "text" DEFAULT 'unit'::"text" NOT NULL,
    "quantity" numeric(12,3) DEFAULT 1 NOT NULL,
    "unit_cost" numeric(12,4) DEFAULT 0 NOT NULL,
    "total_cost" numeric(12,2) GENERATED ALWAYS AS ("round"(("quantity" * "unit_cost"), 2)) STORED,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "is_manual" boolean DEFAULT false NOT NULL,
    CONSTRAINT "ot_operations_quantity_check" CHECK (("quantity" >= (0)::numeric)),
    CONSTRAINT "ot_operations_unit_cost_check" CHECK (("unit_cost" >= (0)::numeric))
);


ALTER TABLE "public"."ot_operations" OWNER TO "postgres";


COMMENT ON COLUMN "public"."ot_operations"."is_manual" IS 'true cuando la línea la escribió o corrigió una persona a mano (UnifiedStepOperations, diálogo
   "Editar/Nueva Operación"). false cuando la generó el motor (generateDefaultOperations) y por lo
   tanto es segura de refrescar automáticamente cuando cambia la especificación de la OT.';



CREATE TABLE IF NOT EXISTS "public"."ot_stage_reports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "workflow_step" "public"."ot_status" NOT NULL,
    "to_status" "public"."ot_status",
    "hours" numeric(8,2),
    "units_moved" integer,
    "machine_id" "uuid",
    "merma_sheets" integer,
    "waste_notes" "text",
    "issues" "text",
    "observations" "text",
    "recorded_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "ajuste_minutes" integer,
    "operator_employee_id" "uuid",
    CONSTRAINT "ot_stage_reports_ajuste_minutes_check" CHECK ((("ajuste_minutes" IS NULL) OR (("ajuste_minutes" > 0) AND ("ajuste_minutes" <= 600)))),
    CONSTRAINT "ot_stage_reports_etapa_se_cierra" CHECK (("workflow_step" = ANY (ARRAY['guillotine_first_cut'::"public"."ot_status", 'offset_printing'::"public"."ot_status", 'digital_printing'::"public"."ot_status", 'die_cutting'::"public"."ot_status", 'guillotine_final_cut'::"public"."ot_status", 'workshop'::"public"."ot_status", 'workshop_revision'::"public"."ot_status", 'in_delivery'::"public"."ot_status"]))),
    CONSTRAINT "ot_stage_reports_horas_creibles" CHECK ((("hours" IS NULL) OR (("hours" > (0)::numeric) AND ("hours" <= (400)::numeric)))),
    CONSTRAINT "ot_stage_reports_merma_no_negativa" CHECK ((("merma_sheets" IS NULL) OR ("merma_sheets" >= 0))),
    CONSTRAINT "ot_stage_reports_unidades_positivas" CHECK ((("units_moved" IS NULL) OR ("units_moved" > 0)))
);


ALTER TABLE "public"."ot_stage_reports" OWNER TO "postgres";


COMMENT ON TABLE "public"."ot_stage_reports" IS 'Cierre de una etapa de taller: horas que tomó, pliegos perdidos y lo que pasó. Una fila por pasada, no por etapa: un avance parcial cierra la misma etapa más de una vez.';



COMMENT ON COLUMN "public"."ot_stage_reports"."workflow_step" IS 'La etapa que termina, no la de destino.';



COMMENT ON COLUMN "public"."ot_stage_reports"."hours" IS 'Horas reales de la pasada. ÚNICA fuente de horas trabajadas: de acá sale el costo de máquina y mano de obra (stage-valuation.ts) y el historial de estimate_ot_hours.';



COMMENT ON COLUMN "public"."ot_stage_reports"."merma_sheets" IS 'Pliegos entrados que no salieron vendibles. Se juzga contra el tiraje (ver src/lib/merma.ts), nunca como porcentaje suelto.';



COMMENT ON COLUMN "public"."ot_stage_reports"."ajuste_minutes" IS 'Minutos reales de ajuste por pasada declarados al cerrar la etapa de offset. El operario se resuelve con worker_assignments (machine_id + fecha).';



COMMENT ON COLUMN "public"."ot_stage_reports"."operator_employee_id" IS 'Operario que hizo la etapa, de primera mano (el que mandó el parte de WhatsApp). NULL = se deduce de worker_assignments.';



CREATE TABLE IF NOT EXISTS "public"."ot_state_transitions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "from_status" "public"."ot_status",
    "to_status" "public"."ot_status" NOT NULL,
    "changed_by" "uuid",
    "reason" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."ot_state_transitions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ot_status_history" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_id" "uuid" NOT NULL,
    "from_status" "public"."ot_status",
    "to_status" "public"."ot_status" NOT NULL,
    "changed_by" "uuid",
    "changed_by_role" "text",
    "reason" "text",
    "rollback" boolean DEFAULT false NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."ot_status_history" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ot_templates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "product_type" "public"."ot_product_type",
    "substrate_type" "public"."ot_substrate_type",
    "grammage_gsm" integer,
    "width_cm" numeric(10,2),
    "height_cm" numeric(10,2),
    "color_front" "public"."ot_color_mode" DEFAULT 'cmyk'::"public"."ot_color_mode",
    "color_back" "public"."ot_color_mode" DEFAULT 'sin_impresion'::"public"."ot_color_mode",
    "finishes" "jsonb" DEFAULT '{}'::"jsonb",
    "default_operations" "jsonb" DEFAULT '[]'::"jsonb",
    "margin_pct" numeric(5,2) DEFAULT 10,
    "increment_pct" numeric(5,2) DEFAULT 10,
    "commission_pct" numeric(5,2) DEFAULT 1,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."ot_templates" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."permission_templates" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "department" "text",
    "role" "public"."app_role",
    "permissions" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."permission_templates" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."worker_assignments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "shift_id" "uuid" NOT NULL,
    "ot_id" "uuid",
    "role" "text" NOT NULL,
    "date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "employee_id" "uuid" NOT NULL,
    "hours_worked" numeric(5,2) DEFAULT 8 NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "source" "text" DEFAULT 'manual'::"text" NOT NULL,
    "rotation_id" "uuid",
    CONSTRAINT "worker_assignments_source_valida" CHECK (("source" = ANY (ARRAY['manual'::"text", 'rotacion'::"text"])))
);


ALTER TABLE "public"."worker_assignments" OWNER TO "postgres";


COMMENT ON COLUMN "public"."worker_assignments"."source" IS '''rotacion'' si la generó una rotación (se puede regenerar), ''manual'' si la cargó una persona (no se pisa).';



CREATE OR REPLACE VIEW "public"."planta_live" WITH ("security_invoker"='true') AS
 SELECT "id" AS "machine_id",
    "id" AS "workstation_id",
    "name" AS "machine_name",
    "name" AS "workstation_name",
    "type" AS "machine_type",
    "type" AS "workstation_type",
    "status" AS "machine_status",
    "status" AS "workstation_status",
    "max_workers",
    "brand",
    "model",
    "colors",
    "power_kw",
    "energy_cost_per_hr",
    "nominal_speed_sheets_hr",
    "optimal_speed_sheets_hr",
    "location",
    "photo_url",
    ( SELECT "jsonb_build_object"('id', "o"."id", 'ot_number', "o"."ot_number", 'client', "o"."client_name", 'product', "o"."product_name", 'status', "o"."status", 'due_date', "o"."deadline", 'priority', "o"."priority_level") AS "jsonb_build_object"
           FROM "public"."ots" "o"
          WHERE (("o"."assigned_machine_id" = "m"."id") AND ("o"."status" = ANY (ARRAY['pre_press'::"public"."ot_status", 'visto_bueno'::"public"."ot_status", 'paper_purchase'::"public"."ot_status", 'in_storage'::"public"."ot_status", 'guillotine_first_cut'::"public"."ot_status", 'offset_printing'::"public"."ot_status", 'die_cutting'::"public"."ot_status", 'guillotine_final_cut'::"public"."ot_status", 'workshop'::"public"."ot_status", 'outsourced'::"public"."ot_status", 'workshop_revision'::"public"."ot_status", 'ready_for_delivery'::"public"."ot_status", 'in_delivery'::"public"."ot_status"])))
          ORDER BY "o"."updated_at" DESC
         LIMIT 1) AS "active_ot",
    ( SELECT "count"(*) AS "count"
           FROM "public"."worker_assignments" "wa"
          WHERE (("wa"."machine_id" = "m"."id") AND ("wa"."date" = CURRENT_DATE))) AS "workers_today",
    ( SELECT "jsonb_agg"("jsonb_build_object"('id', ("e"."id")::"text", 'name', "e"."full_name", 'role', "wa"."role") ORDER BY "wa"."role") AS "jsonb_agg"
           FROM ("public"."worker_assignments" "wa"
             JOIN "public"."employees" "e" ON (("e"."id" = "wa"."employee_id")))
          WHERE (("wa"."machine_id" = "m"."id") AND ("wa"."date" = CURRENT_DATE))) AS "workers_assigned",
    ( SELECT "count"(*) AS "count"
           FROM (("public"."machine_supply_requirements" "msr"
             JOIN "public"."inventory_items" "ii" ON (("ii"."id" = "msr"."inventory_item_id")))
             LEFT JOIN ( SELECT "lot"."item_id",
                    COALESCE("sum"("lot"."quantity_available"), (0)::numeric) AS "total_available"
                   FROM "public"."inventory_lots" "lot"
                  GROUP BY "lot"."item_id") "stock" ON (("stock"."item_id" = "ii"."id")))
          WHERE (("msr"."machine_id" = "m"."id") AND ("msr"."is_critical" = true) AND (COALESCE("stock"."total_available", (0)::numeric) <= "ii"."min_stock"))) AS "critical_supply_alerts",
    "created_at",
    "updated_at"
   FROM "public"."machines" "m"
  ORDER BY "name";


ALTER VIEW "public"."planta_live" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."program_task_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "task_id" "uuid" NOT NULL,
    "program_id" "uuid" NOT NULL,
    "week_start" "date" NOT NULL,
    "day_of_week" smallint NOT NULL,
    "completed" boolean DEFAULT true NOT NULL,
    "completed_by" "uuid",
    "completed_at" timestamp with time zone,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "program_task_logs_day_of_week_check" CHECK ((("day_of_week" >= 0) AND ("day_of_week" <= 6)))
);


ALTER TABLE "public"."program_task_logs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."program_tasks" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "program_id" "uuid" NOT NULL,
    "task_number" integer,
    "section" "text",
    "subsection" "text",
    "description" "text" NOT NULL,
    "frequency" "public"."task_frequency" NOT NULL,
    "action_type" "public"."task_action" DEFAULT 'check'::"public"."task_action" NOT NULL,
    "source" "text" DEFAULT 'manual'::"text",
    "estimated_minutes" integer DEFAULT 5,
    "notes" "text",
    "sort_order" integer DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."program_tasks" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."reporting_exports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "requested_by" "uuid" NOT NULL,
    "report_type" "text" NOT NULL,
    "format" "text" DEFAULT 'csv'::"text" NOT NULL,
    "filters" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "status" "public"."report_export_status" DEFAULT 'queued'::"public"."report_export_status" NOT NULL,
    "file_path" "text",
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone
);


ALTER TABLE "public"."reporting_exports" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."reporting_snapshots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "snapshot_date" "date" NOT NULL,
    "metrics" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "generated_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."reporting_snapshots" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."roster_workers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "roster_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "employee_id" "uuid"
);


ALTER TABLE "public"."roster_workers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rosters" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "department" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."rosters" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rotation_members" (
    "team_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "machine_id" "uuid" NOT NULL,
    "role" "text" DEFAULT 'Operador'::"text" NOT NULL
);


ALTER TABLE "public"."rotation_members" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rotation_skips" (
    "rotation_id" "uuid" NOT NULL,
    "employee_id" "uuid" NOT NULL,
    "date" "date" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."rotation_skips" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rotation_teams" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "rotation_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "position" smallint NOT NULL,
    CONSTRAINT "rotation_teams_name_check" CHECK (("length"("btrim"("name")) > 0)),
    CONSTRAINT "rotation_teams_position_check" CHECK (("position" >= 0))
);


ALTER TABLE "public"."rotation_teams" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."saved_searches" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "domain" "text" NOT NULL,
    "filters" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "is_default" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."saved_searches" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."scheduling_cost_models" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "cost_weight" numeric(6,2) DEFAULT 1 NOT NULL,
    "rating_weight" numeric(6,2) DEFAULT 0 NOT NULL,
    "skill_weight" numeric(6,2) DEFAULT 0 NOT NULL,
    "overtime_multiplier_50" numeric(6,2),
    "overtime_multiplier_100" numeric(6,2),
    "night_shift_multiplier" numeric(6,2),
    "weekend_multiplier" numeric(6,2),
    "minimum_hourly_rate" numeric(12,2),
    "maximum_hourly_rate" numeric(12,2),
    "rounding_increment" numeric(6,2) DEFAULT 0.01 NOT NULL,
    "prefer_lower_cost" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."scheduling_cost_models" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."shift_rotations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "shift_ids" "uuid"[] NOT NULL,
    "weekdays" smallint[] DEFAULT '{1,2,3,4,5}'::smallint[] NOT NULL,
    "saturday_shift_id" "uuid",
    "anchor_week" "date" NOT NULL,
    "active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "shift_rotations_anchor_week_check" CHECK ((EXTRACT(isodow FROM "anchor_week") = (1)::numeric)),
    CONSTRAINT "shift_rotations_name_check" CHECK (("length"("btrim"("name")) > 0)),
    CONSTRAINT "shift_rotations_shift_ids_check" CHECK ((("cardinality"("shift_ids") >= 1) AND ("cardinality"("shift_ids") <= 4))),
    CONSTRAINT "shift_rotations_weekdays_check" CHECK ((("weekdays" <@ '{0,1,2,3,4,5,6}'::smallint[]) AND ("cardinality"("weekdays") > 0)))
);


ALTER TABLE "public"."shift_rotations" OWNER TO "postgres";


COMMENT ON TABLE "public"."shift_rotations" IS 'Equipos que se reparten turnos y avanzan cada lunes. Regla en src/lib/shift-rotation.ts.';



CREATE TABLE IF NOT EXISTS "public"."shifts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "start_time" time without time zone NOT NULL,
    "end_time" time without time zone NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "is_night_shift" boolean DEFAULT false NOT NULL,
    "code" "text",
    "archived_at" timestamp with time zone,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "break_start" time without time zone,
    "break_minutes" smallint DEFAULT 0 NOT NULL,
    CONSTRAINT "shifts_pausa_valida" CHECK (((("break_minutes" >= 0) AND ("break_minutes" <= 240)) AND (("break_minutes" = 0) OR ("break_start" IS NOT NULL))))
);


ALTER TABLE "public"."shifts" OWNER TO "postgres";


COMMENT ON COLUMN "public"."shifts"."code" IS 'Identificador estable de una definición de turno (manana, tarde, noche, taller). NULL en las filas históricas.';



COMMENT ON COLUMN "public"."shifts"."archived_at" IS 'Fila histórica: no se ofrece para asignar, pero las asignaciones pasadas la siguen usando (horas de nómina).';



COMMENT ON COLUMN "public"."shifts"."break_start" IS 'Inicio de la pausa no pagada (colación). NULL si el turno no tiene.';



COMMENT ON COLUMN "public"."shifts"."break_minutes" IS 'Minutos de pausa no pagada dentro del turno. Se descuentan de las horas pagadas (shift_paid_hours).';



CREATE TABLE IF NOT EXISTS "public"."skill_dependencies" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "skill_id" "uuid" NOT NULL,
    "required_skill_id" "uuid" NOT NULL,
    "min_proficiency_required" smallint DEFAULT 2 NOT NULL,
    "is_hard_requirement" boolean DEFAULT true NOT NULL,
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "skill_dependencies_proficiency_valid" CHECK ((("min_proficiency_required" >= 1) AND ("min_proficiency_required" <= 5)))
);


ALTER TABLE "public"."skill_dependencies" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."skill_proficiency_levels" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "skill_id" "uuid" NOT NULL,
    "level" smallint NOT NULL,
    "title" "text" NOT NULL,
    "description" "text" NOT NULL,
    "min_hours_required" integer,
    "can_certify" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "proficiency_levels_valid" CHECK ((("level" >= 1) AND ("level" <= 5)))
);


ALTER TABLE "public"."skill_proficiency_levels" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."skills" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name" "text" NOT NULL,
    "description" "text",
    "category" "text",
    "is_active" boolean DEFAULT true,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "parent_skill_id" "uuid",
    "skill_tree_type" "public"."skill_tree_type" DEFAULT 'technical'::"public"."skill_tree_type" NOT NULL,
    "proficiency_description" "jsonb",
    "icon_name" "text",
    "position_x" integer,
    "position_y" integer,
    "is_certification_required" boolean DEFAULT false NOT NULL,
    "certification_validity_months" integer,
    "display_order" integer DEFAULT 0
);


ALTER TABLE "public"."skills" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."supplier_categories" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "kind" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."supplier_categories" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."supplier_profiles" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "supplier_name" "text" NOT NULL,
    "rut" "text",
    "giro" "text",
    "category_ids" "uuid"[] DEFAULT '{}'::"uuid"[] NOT NULL,
    "certifications" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "email" "text",
    "phone" "text",
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "status_reason" "text",
    "status_updated_by" "uuid",
    "status_updated_at" timestamp with time zone,
    CONSTRAINT "supplier_profiles_status_valido" CHECK (("status" = ANY (ARRAY['active'::"text", 'blocked'::"text"])))
);


ALTER TABLE "public"."supplier_profiles" OWNER TO "postgres";


COMMENT ON TABLE "public"."supplier_profiles" IS 'Editable overlay on the derived supplier directory: categories supplied + certifications (PEFC chain-of-custody etc.), keyed by purchases.supplier.';



COMMENT ON COLUMN "public"."supplier_profiles"."status" IS 'active|blocked. Bloqueado no impide historial ni recepción contra OCs ya emitidas — sólo emitir una OC nueva sin autorización.';



COMMENT ON COLUMN "public"."supplier_profiles"."status_reason" IS 'Por qué está bloqueado. Se muestra en el error de emitir_oc para que quien intenta emitir sepa qué está pasando.';



CREATE TABLE IF NOT EXISTS "public"."task_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "job_id" "uuid",
    "ot_id" "uuid",
    "task_type" "public"."task_type" NOT NULL,
    "time_spent_minutes" integer DEFAULT 0 NOT NULL,
    "performance_rating" integer DEFAULT 75 NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "employee_id" "uuid",
    CONSTRAINT "task_logs_performance_rating_check" CHECK ((("performance_rating" >= 0) AND ("performance_rating" <= 100)))
);


ALTER TABLE "public"."task_logs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."training_articles" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "title" "text" NOT NULL,
    "slug" "text" NOT NULL,
    "category" "text",
    "tags" "jsonb" DEFAULT '[]'::"jsonb" NOT NULL,
    "content_md" "text" NOT NULL,
    "is_published" boolean DEFAULT false NOT NULL,
    "created_by" "uuid",
    "updated_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."training_articles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."user_roles" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "role" "public"."app_role" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "department" "text",
    "manager_domain" "text"
);


ALTER TABLE "public"."user_roles" OWNER TO "postgres";


COMMENT ON TABLE "public"."user_roles" IS 'Mapa usuario → rol. RLS activo desde 20261016120000: era legible con la publishable key. Se lee por service-role desde /api/admin/stats.';



CREATE TABLE IF NOT EXISTS "public"."users" (
    "id" "uuid" NOT NULL,
    "email" character varying(255) NOT NULL,
    "created_at" timestamp with time zone NOT NULL,
    "updated_at" timestamp with time zone NOT NULL,
    "name" character varying(255) NOT NULL
);


ALTER TABLE "public"."users" OWNER TO "postgres";


COMMENT ON TABLE "public"."users" IS 'Vestigio del andamio original: nada de la aplicacion la lee (el padron es employees y los roles estan en user_roles). RLS activo desde 20261016130000 porque exponia 2 correos a la publishable key. Candidata a DROP una vez revisadas sus filas.';



CREATE TABLE IF NOT EXISTS "public"."vistos_buenos" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "client_id" "uuid",
    "client_name" "text",
    "salesman_id" "uuid",
    "product_name" "text",
    "product_type" "text",
    "quantity" integer,
    "width_cm" numeric,
    "height_cm" numeric,
    "substrate_type" "text",
    "grammage_gsm" integer,
    "color_front" "text",
    "color_back" "text",
    "pantone_colors" "text"[],
    "ink_coverage" "text",
    "finishes" "jsonb",
    "estimate_lines" "jsonb",
    "subtotal_cost" numeric(16,2) DEFAULT 0 NOT NULL,
    "margin_pct" numeric DEFAULT 0 NOT NULL,
    "markup_pct" numeric DEFAULT 0 NOT NULL,
    "total_price" numeric(16,2) DEFAULT 0 NOT NULL,
    "unit_price" numeric(16,4) DEFAULT 0 NOT NULL,
    "floor_price" numeric(16,2) DEFAULT 0 NOT NULL,
    "rush_surcharge_pct" numeric DEFAULT 0 NOT NULL,
    "status" "public"."vb_status" DEFAULT 'draft'::"public"."vb_status" NOT NULL,
    "signed_at" timestamp with time zone,
    "signed_by_name" "text",
    "signature_url" "text",
    "valid_until" "date",
    "ot_id" "uuid",
    "pdf_url" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deadline" "date",
    "priority_level" "text" DEFAULT 'normal'::"text",
    "press_id" "uuid",
    "calc_sheets" numeric,
    "calc_substrate_kg" numeric,
    "calc_ink_kg" numeric,
    "calc_plates" numeric,
    "calc_print_hours" numeric,
    "calc_finish_hours" numeric
);


ALTER TABLE "public"."vistos_buenos" OWNER TO "postgres";


COMMENT ON TABLE "public"."vistos_buenos" IS 'Quote / proof (Visto Bueno). On signature, convert_vb_to_ot() spawns a prefilled OT and freezes estimate_lines into the OT cost ledger. See docs/spec-cost-ledger-and-vb.md.';



COMMENT ON COLUMN "public"."vistos_buenos"."deadline" IS 'Fecha comprometida con el cliente. Es la segunda pregunta que hace, siempre.';



COMMENT ON COLUMN "public"."vistos_buenos"."press_id" IS 'Prensa objetivo. Decide qué pliego se puede montar, y el pliego decide los pliegos, los kilos y las horas: es el dato que más mueve el precio de una cotización.';



COMMENT ON COLUMN "public"."vistos_buenos"."calc_sheets" IS 'Lo mismo que ots.calc_sheets, calculado por el mismo motor (computeOTCalculations) en el
   diálogo de Cotización. Viaja a la OT en convert_vb_to_ot() -- antes se descartaba.';



CREATE TABLE IF NOT EXISTS "public"."week_plan_snapshot_lines" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "snapshot_id" "uuid" NOT NULL,
    "machine_id" "uuid",
    "ot_id" "uuid",
    "slot_id" "uuid",
    "scheduled_date" "date" NOT NULL,
    "sort_order" integer DEFAULT 0 NOT NULL,
    "scheduled_start" timestamp with time zone,
    "scheduled_end" timestamp with time zone,
    "hours_planned" numeric(8,2),
    "ot_number" "text",
    "client_name" "text",
    "product_label" "text",
    "quantity" integer,
    "color_front" "text",
    "color_back" "text",
    "flag_ord" boolean DEFAULT false NOT NULL,
    "flag_pro" boolean DEFAULT false NOT NULL,
    "flag_vbp" boolean DEFAULT false NOT NULL,
    "flag_plan" boolean DEFAULT false NOT NULL,
    "flag_paper_arrived" boolean DEFAULT false NOT NULL,
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."week_plan_snapshot_lines" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."week_plan_snapshots" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "week_start" "date" NOT NULL,
    "week_end" "date" NOT NULL,
    "version" integer NOT NULL,
    "status" "text" DEFAULT 'published'::"text" NOT NULL,
    "notes" "text",
    "created_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "published_by" "uuid",
    "published_at" timestamp with time zone,
    CONSTRAINT "week_plan_snapshots_status_check" CHECK (("status" = ANY (ARRAY['draft'::"text", 'published'::"text"]))),
    CONSTRAINT "week_plan_snapshots_version_check" CHECK (("version" > 0))
);


ALTER TABLE "public"."week_plan_snapshots" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."whatsapp_production_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "ot_number" "text" NOT NULL,
    "ot_id" "uuid",
    "operator_phone" "text" NOT NULL,
    "operator_name" "text",
    "operator_employee_id" "uuid",
    "message_type" "public"."whatsapp_message_type" DEFAULT 'unknown'::"public"."whatsapp_message_type" NOT NULL,
    "raw_message" "text" NOT NULL,
    "message_timestamp" timestamp with time zone DEFAULT "now"() NOT NULL,
    "parsed_data" "jsonb",
    "inferred_costs" "jsonb",
    "start_log_id" "uuid",
    "elapsed_minutes" numeric(10,2),
    "review_status" "public"."whatsapp_review_status" DEFAULT 'pending'::"public"."whatsapp_review_status" NOT NULL,
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "review_comments" "text",
    "corrected_data" "jsonb",
    "corrected_costs" "jsonb",
    "fed_to_system" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "external_message_id" "text"
);


ALTER TABLE "public"."whatsapp_production_logs" OWNER TO "postgres";


COMMENT ON COLUMN "public"."whatsapp_production_logs"."external_message_id" IS 'El wamid de Meta (o el id del proveedor genérico). NULL para mensajes sin uno -- el
   simulador interno, sobre todo. Es la llave real de idempotencia: un INSERT con
   ON CONFLICT (external_message_id) DO NOTHING reemplaza la ventana de 60 segundos que
   sólo cubría "end" y que dejaba una carrera SELECT-antes-de-INSERT abierta.';



CREATE OR REPLACE VIEW "public"."whatsapp_active_sessions" WITH ("security_invoker"='true') AS
 SELECT "id" AS "start_id",
    "ot_number",
    "operator_phone",
    "operator_name",
    "operator_employee_id",
    "message_timestamp" AS "started_at",
    (EXTRACT(epoch FROM ("now"() - "message_timestamp")) / (60)::numeric) AS "minutes_elapsed",
    "ot_id"
   FROM "public"."whatsapp_production_logs" "s"
  WHERE (("message_type" = 'start'::"public"."whatsapp_message_type") AND ("review_status" <> 'rejected'::"public"."whatsapp_review_status") AND ("message_timestamp" > ("now"() - '12:00:00'::interval)) AND (NOT (EXISTS ( SELECT 1
           FROM "public"."whatsapp_production_logs" "e"
          WHERE (("e"."start_log_id" = "s"."id") AND ("e"."message_type" = 'end'::"public"."whatsapp_message_type"))))));


ALTER VIEW "public"."whatsapp_active_sessions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."whatsapp_inbound_claims" (
    "channel" "text" NOT NULL,
    "wamid" "text" NOT NULL,
    "claimed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "whatsapp_inbound_claims_channel_check" CHECK (("length"("btrim"("channel")) > 0)),
    CONSTRAINT "whatsapp_inbound_claims_wamid_check" CHECK (("length"("btrim"("wamid")) > 0))
);


ALTER TABLE "public"."whatsapp_inbound_claims" OWNER TO "postgres";


COMMENT ON TABLE "public"."whatsapp_inbound_claims" IS 'Candado de idempotencia del webhook de WhatsApp: una fila por mensaje (wamid) ya tomado. El webhook inserta antes de procesar; si la llave ya existe, es una reentrega y se responde 200 sin procesar. Regla en src/lib/whatsapp-claim.ts.';



CREATE TABLE IF NOT EXISTS "public"."whatsapp_outbound_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "to_phone" "text" NOT NULL,
    "body" "text" NOT NULL,
    "provider" "text" NOT NULL,
    "ok" boolean NOT NULL,
    "error" "text",
    "context" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."whatsapp_outbound_log" OWNER TO "postgres";


COMMENT ON TABLE "public"."whatsapp_outbound_log" IS 'Registro de cada intento de envío saliente de WhatsApp (ver sendWhatsAppMessage en src/lib/whatsapp-send.ts). provider distingue meta (Graph API real) de generic (modo dev/simulador, no se manda nada de verdad).';



CREATE OR REPLACE VIEW "public"."whatsapp_pending_reviews" WITH ("security_invoker"='true') AS
 SELECT "e"."id",
    "e"."ot_number",
    "e"."ot_id",
    "e"."operator_phone",
    "e"."operator_name",
    "e"."operator_employee_id",
    "e"."raw_message",
    "e"."message_timestamp",
    "e"."parsed_data",
    "e"."inferred_costs",
    "e"."start_log_id",
    "e"."elapsed_minutes",
    "e"."review_status",
    "e"."created_at",
    "s"."raw_message" AS "start_message",
    "s"."message_timestamp" AS "start_timestamp",
    "o"."client_name" AS "ot_client",
    "o"."status" AS "ot_status",
    "o"."product_name" AS "ot_product"
   FROM (("public"."whatsapp_production_logs" "e"
     LEFT JOIN "public"."whatsapp_production_logs" "s" ON (("s"."id" = "e"."start_log_id")))
     LEFT JOIN "public"."ots" "o" ON (("o"."id" = "e"."ot_id")))
  WHERE (("e"."message_type" = 'end'::"public"."whatsapp_message_type") AND ("e"."review_status" = 'pending'::"public"."whatsapp_review_status"))
  ORDER BY "e"."created_at" DESC;


ALTER VIEW "public"."whatsapp_pending_reviews" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."whatsapp_warehouse_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "action_type" "public"."warehouse_action_type" DEFAULT 'unknown'::"public"."warehouse_action_type" NOT NULL,
    "item_id" "uuid",
    "item_name" "text",
    "item_sku" "text",
    "lot_id" "uuid",
    "ot_number" "text",
    "ot_id" "uuid",
    "operator_phone" "text" NOT NULL,
    "operator_name" "text",
    "operator_employee_id" "uuid",
    "scanned_value" "text" DEFAULT ''::"text" NOT NULL,
    "raw_message" "text" NOT NULL,
    "message_timestamp" timestamp with time zone DEFAULT "now"() NOT NULL,
    "parsed_data" "jsonb",
    "quantity" numeric(12,3),
    "unit" "text",
    "unit_cost" numeric(12,4),
    "supplier_name" "text",
    "review_status" "public"."warehouse_review_status" DEFAULT 'pending'::"public"."warehouse_review_status" NOT NULL,
    "reviewed_by" "uuid",
    "reviewed_at" timestamp with time zone,
    "review_comments" "text",
    "corrected_quantity" numeric(12,3),
    "corrected_unit_cost" numeric(12,4),
    "fed_to_inventory" boolean DEFAULT false NOT NULL,
    "inventory_tx_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "external_message_id" "text"
);


ALTER TABLE "public"."whatsapp_warehouse_logs" OWNER TO "postgres";


COMMENT ON COLUMN "public"."whatsapp_warehouse_logs"."external_message_id" IS 'El wamid de Meta. NULL para mensajes sin uno (simulador, proveedor genérico). Llave de idempotencia: una entrega repetida del mismo mensaje no crea otro movimiento.';



CREATE OR REPLACE VIEW "public"."whatsapp_warehouse_pending_v" WITH ("security_invoker"='true') AS
 SELECT "wl"."id",
    "wl"."action_type",
    "wl"."item_id",
    "wl"."item_name",
    "wl"."item_sku",
    "wl"."lot_id",
    "wl"."ot_number",
    "wl"."operator_phone",
    "wl"."operator_name",
    "wl"."scanned_value",
    "wl"."raw_message",
    "wl"."message_timestamp",
    "wl"."parsed_data",
    "wl"."quantity",
    "wl"."unit",
    "wl"."unit_cost",
    "wl"."supplier_name",
    "wl"."review_status",
    "wl"."created_at",
    "i"."name" AS "inv_item_name",
    "i"."category" AS "inv_category",
    "i"."barcode_value" AS "inv_barcode",
    "o"."client_name" AS "ot_client",
    "o"."product_name" AS "ot_product",
    "o"."status" AS "ot_status"
   FROM (("public"."whatsapp_warehouse_logs" "wl"
     LEFT JOIN "public"."inventory_items" "i" ON (("i"."id" = "wl"."item_id")))
     LEFT JOIN "public"."ots" "o" ON (("o"."id" = "wl"."ot_id")))
  WHERE ("wl"."review_status" = 'pending'::"public"."warehouse_review_status")
  ORDER BY "wl"."created_at" DESC;


ALTER VIEW "public"."whatsapp_warehouse_pending_v" OWNER TO "postgres";


CREATE OR REPLACE VIEW "public"."whatsapp_warehouse_today_v" WITH ("security_invoker"='true') AS
 SELECT "count"(*) FILTER (WHERE ("review_status" = 'pending'::"public"."warehouse_review_status")) AS "pending_reviews",
    "count"(*) FILTER (WHERE (("review_status" = 'approved'::"public"."warehouse_review_status") AND ("created_at" >= CURRENT_DATE))) AS "approved_today",
    "count"(*) FILTER (WHERE (("review_status" = 'rejected'::"public"."warehouse_review_status") AND ("created_at" >= CURRENT_DATE))) AS "rejected_today",
    "count"(*) FILTER (WHERE (("action_type" = 'receive'::"public"."warehouse_action_type") AND ("created_at" >= CURRENT_DATE))) AS "receives_today",
    "count"(*) FILTER (WHERE (("action_type" = 'use'::"public"."warehouse_action_type") AND ("created_at" >= CURRENT_DATE))) AS "consumptions_today",
    "count"(*) FILTER (WHERE (("action_type" = 'return'::"public"."warehouse_action_type") AND ("created_at" >= CURRENT_DATE))) AS "returns_today",
    "count"(*) FILTER (WHERE ("created_at" >= CURRENT_DATE)) AS "total_today"
   FROM "public"."whatsapp_warehouse_logs";


ALTER VIEW "public"."whatsapp_warehouse_today_v" OWNER TO "postgres";


CREATE OR REPLACE VIEW "public"."worker_stats" WITH ("security_invoker"='true') AS
 SELECT "e"."id",
    "e"."full_name" AS "name",
    "e"."department",
    "count"("tl"."id") AS "total_tasks",
    "avg"("tl"."time_spent_minutes") AS "avg_time_minutes",
    "avg"("tl"."performance_rating") AS "avg_rating",
    (GREATEST((0)::numeric, ((100)::numeric - ("avg"("tl"."time_spent_minutes") * 0.5))))::integer AS "efficiency_score",
    "e"."sheets_per_hour",
    "e"."teamwork_rating",
    "e"."overtime_availability",
    "e"."attendance_score",
    "e"."lateness_minutes",
    "e"."quality_score",
    "e"."speed_score",
    "e"."overall_rating"
   FROM ("public"."employees" "e"
     LEFT JOIN "public"."task_logs" "tl" ON (("e"."id" = "tl"."employee_id")))
  GROUP BY "e"."id", "e"."full_name", "e"."department", "e"."sheets_per_hour", "e"."teamwork_rating", "e"."overtime_availability", "e"."attendance_score", "e"."lateness_minutes", "e"."quality_score", "e"."speed_score", "e"."overall_rating";


ALTER VIEW "public"."worker_stats" OWNER TO "postgres";


ALTER TABLE ONLY "public"."app_settings"
    ADD CONSTRAINT "app_settings_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "public"."bulk_operation_jobs"
    ADD CONSTRAINT "bulk_operation_jobs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."capture_events"
    ADD CONSTRAINT "capture_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."certification_requirements"
    ADD CONSTRAINT "certification_requirements_material_category_key" UNIQUE ("material_category");



ALTER TABLE ONLY "public"."certification_requirements"
    ADD CONSTRAINT "certification_requirements_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."clients"
    ADD CONSTRAINT "clients_comuna_code_formato" CHECK ((("comuna_code" IS NULL) OR ("comuna_code" ~ '^\d{5}$'::"text"))) NOT VALID;



ALTER TABLE ONLY "public"."clients"
    ADD CONSTRAINT "clients_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."clients"
    ADD CONSTRAINT "clients_region_code_formato" CHECK ((("region_code" IS NULL) OR ("region_code" ~ '^\d{1,2}$'::"text"))) NOT VALID;



ALTER TABLE ONLY "public"."compensation_rates"
    ADD CONSTRAINT "compensation_rates_no_overlap" EXCLUDE USING "gist" ("employee_id" WITH =, "daterange"("effective_from", COALESCE("effective_to", '9999-12-31'::"date"), '[]'::"text") WITH &&);



COMMENT ON CONSTRAINT "compensation_rates_no_overlap" ON "public"."compensation_rates" IS 'Ensures no overlapping compensation periods for the same employee. Treats NULL effective_to as current rate.';



ALTER TABLE ONLY "public"."compensation_rates"
    ADD CONSTRAINT "compensation_rates_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."cost_catalog"
    ADD CONSTRAINT "cost_catalog_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."cost_variance_snapshots"
    ADD CONSTRAINT "cost_variance_snapshots_period_start_period_end_key" UNIQUE ("period_start", "period_end");



ALTER TABLE ONLY "public"."cost_variance_snapshots"
    ADD CONSTRAINT "cost_variance_snapshots_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."dies"
    ADD CONSTRAINT "dies_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."dies"
    ADD CONSTRAINT "dies_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."dispatch_guides"
    ADD CONSTRAINT "dispatch_guides_guide_number_key" UNIQUE ("guide_number");



ALTER TABLE ONLY "public"."dispatch_guides"
    ADD CONSTRAINT "dispatch_guides_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."domain_events"
    ADD CONSTRAINT "domain_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."employee_incentives"
    ADD CONSTRAINT "employee_incentives_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."employee_skills"
    ADD CONSTRAINT "employee_skills_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."employee_skills"
    ADD CONSTRAINT "employee_skills_unique" UNIQUE ("employee_id", "skill_id");



ALTER TABLE ONLY "public"."employees"
    ADD CONSTRAINT "employees_employee_code_key" UNIQUE ("employee_code");



ALTER TABLE ONLY "public"."employees"
    ADD CONSTRAINT "employees_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."employment_contracts"
    ADD CONSTRAINT "employment_contracts_no_overlap" EXCLUDE USING "gist" ("employee_id" WITH =, "daterange"("start_date", COALESCE("end_date", '9999-12-31'::"date"), '[]'::"text") WITH &&);



COMMENT ON CONSTRAINT "employment_contracts_no_overlap" ON "public"."employment_contracts" IS 'Ensures no overlapping contract periods for the same employee. Treats NULL end_date as open-ended (9999-12-31).';



ALTER TABLE ONLY "public"."employment_contracts"
    ADD CONSTRAINT "employment_contracts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."equipment_investments"
    ADD CONSTRAINT "equipment_investments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."estimator_calibration_proposals"
    ADD CONSTRAINT "estimator_calibration_proposals_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."purchase_invoices"
    ADD CONSTRAINT "facturas_diferencia_exige_motivo" CHECK ((("status" <> ALL (ARRAY['matched'::"public"."factura_compra_status", 'paid'::"public"."factura_compra_status"])) OR ("match_status" IS DISTINCT FROM 'con_diferencia'::"text") OR (("closure_reason" IS NOT NULL) AND ("btrim"("closure_reason") <> ''::"text")))) NOT VALID;



ALTER TABLE ONLY "public"."hr_compliance_access_logs"
    ADD CONSTRAINT "hr_compliance_access_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hr_data_retention_policies"
    ADD CONSTRAINT "hr_data_retention_policies_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hr_data_retention_policies"
    ADD CONSTRAINT "hr_data_retention_policies_table_name_key" UNIQUE ("table_name");



ALTER TABLE ONLY "public"."hr_documents"
    ADD CONSTRAINT "hr_documents_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."hr_sensitive_audit_log"
    ADD CONSTRAINT "hr_sensitive_audit_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."incentive_rules"
    ADD CONSTRAINT "incentive_rules_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."integration_connectors"
    ADD CONSTRAINT "integration_connectors_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."integration_connectors"
    ADD CONSTRAINT "integration_connectors_provider_name_key" UNIQUE ("provider", "name");



ALTER TABLE ONLY "public"."inventory_items"
    ADD CONSTRAINT "inventory_items_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."inventory_items"
    ADD CONSTRAINT "inventory_items_sku_key" UNIQUE ("sku");



ALTER TABLE ONLY "public"."inventory_lots"
    ADD CONSTRAINT "inventory_lots_item_id_lot_number_key" UNIQUE ("item_id", "lot_number");



ALTER TABLE ONLY "public"."inventory_lots"
    ADD CONSTRAINT "inventory_lots_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."inventory"
    ADD CONSTRAINT "inventory_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."inventory_reconciliation_alerts"
    ADD CONSTRAINT "inventory_reconciliation_alerts_pkey" PRIMARY KEY ("lot_id");



ALTER TABLE ONLY "public"."inventory_reservations"
    ADD CONSTRAINT "inventory_reservations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."inventory_stock_transactions"
    ADD CONSTRAINT "inventory_stock_transactions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."jobs"
    ADD CONSTRAINT "jobs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."leave_balances"
    ADD CONSTRAINT "leave_balances_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."leave_balances"
    ADD CONSTRAINT "leave_balances_unique_snapshot" UNIQUE ("employee_id", "leave_type", "as_of");



ALTER TABLE ONLY "public"."leave_policies"
    ADD CONSTRAINT "leave_policies_leave_type_key" UNIQUE ("leave_type");



ALTER TABLE ONLY "public"."leave_policies"
    ADD CONSTRAINT "leave_policies_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."leave_requests"
    ADD CONSTRAINT "leave_requests_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_costs"
    ADD CONSTRAINT "machine_costs_machine_id_month_key" UNIQUE ("machine_id", "month");



ALTER TABLE ONLY "public"."machine_costs"
    ADD CONSTRAINT "machine_costs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_downtime_logs"
    ADD CONSTRAINT "machine_downtime_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_parts"
    ADD CONSTRAINT "machine_parts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_shift_patterns"
    ADD CONSTRAINT "machine_shift_patterns_pkey" PRIMARY KEY ("machine_id", "shift_id");



ALTER TABLE ONLY "public"."machine_skill_requirements"
    ADD CONSTRAINT "machine_skill_requirements_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_skill_requirements"
    ADD CONSTRAINT "machine_skill_requirements_unique" UNIQUE ("machine_id", "skill_id");



ALTER TABLE ONLY "public"."machine_supply_requirements"
    ADD CONSTRAINT "machine_supply_requirements_machine_id_inventory_item_id_key" UNIQUE ("machine_id", "inventory_item_id");



ALTER TABLE ONLY "public"."machine_supply_requirements"
    ADD CONSTRAINT "machine_supply_requirements_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_systems"
    ADD CONSTRAINT "machine_systems_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."machine_systems"
    ADD CONSTRAINT "machine_systems_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_training_paths"
    ADD CONSTRAINT "machine_training_paths_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_training_progress"
    ADD CONSTRAINT "machine_training_progress_path_id_employee_id_key" UNIQUE ("path_id", "employee_id");



ALTER TABLE ONLY "public"."machine_training_progress"
    ADD CONSTRAINT "machine_training_progress_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machine_usage_readings"
    ADD CONSTRAINT "machine_usage_readings_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."machines"
    ADD CONSTRAINT "machines_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_alerts"
    ADD CONSTRAINT "maintenance_alerts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_checklists"
    ADD CONSTRAINT "maintenance_checklists_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_logs"
    ADD CONSTRAINT "maintenance_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_programs"
    ADD CONSTRAINT "maintenance_programs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_schedules"
    ADD CONSTRAINT "maintenance_schedules_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_task_completions"
    ADD CONSTRAINT "maintenance_task_completions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_tasks"
    ADD CONSTRAINT "maintenance_tasks_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."movement_types"
    ADD CONSTRAINT "movement_types_pkey" PRIMARY KEY ("code");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_approvals"
    ADD CONSTRAINT "ot_approvals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_approvals"
    ADD CONSTRAINT "ot_approvals_una_por_vuelta" UNIQUE ("ot_id", "round");



ALTER TABLE ONLY "public"."ot_attachments"
    ADD CONSTRAINT "ot_attachments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_cost_lines"
    ADD CONSTRAINT "ot_cost_lines_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_drafts"
    ADD CONSTRAINT "ot_drafts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_financials"
    ADD CONSTRAINT "ot_financials_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_machine_schedule"
    ADD CONSTRAINT "ot_machine_schedule_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_operations"
    ADD CONSTRAINT "ot_operations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_requirements"
    ADD CONSTRAINT "ot_requirements_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_role_transitions"
    ADD CONSTRAINT "ot_role_transitions_pkey" PRIMARY KEY ("role", "to_status");



ALTER TABLE ONLY "public"."ot_stage_reports"
    ADD CONSTRAINT "ot_stage_reports_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_state_transitions"
    ADD CONSTRAINT "ot_state_transitions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_status_history"
    ADD CONSTRAINT "ot_status_history_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ot_templates"
    ADD CONSTRAINT "ot_templates_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_ot_number_key" UNIQUE ("ot_number");



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."permission_templates"
    ADD CONSTRAINT "permission_templates_name_key" UNIQUE ("name");



ALTER TABLE ONLY "public"."permission_templates"
    ADD CONSTRAINT "permission_templates_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."skill_proficiency_levels"
    ADD CONSTRAINT "proficiency_levels_unique" UNIQUE ("skill_id", "level");



ALTER TABLE ONLY "public"."program_task_logs"
    ADD CONSTRAINT "program_task_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."program_task_logs"
    ADD CONSTRAINT "program_task_logs_task_id_week_start_day_of_week_key" UNIQUE ("task_id", "week_start", "day_of_week");



ALTER TABLE ONLY "public"."program_tasks"
    ADD CONSTRAINT "program_tasks_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."purchase_invoices"
    ADD CONSTRAINT "purchase_invoices_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."purchase_items"
    ADD CONSTRAINT "purchase_items_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."purchases"
    ADD CONSTRAINT "purchases_anular_exige_motivo" CHECK ((("status" <> 'cancelled'::"public"."oc_status") OR (("voided_reason" IS NOT NULL) AND ("btrim"("voided_reason") <> ''::"text")))) NOT VALID;



ALTER TABLE "public"."purchases"
    ADD CONSTRAINT "purchases_emitida_esta_completa" CHECK ((("status" = 'draft'::"public"."oc_status") OR (("oc_number" IS NOT NULL) AND ("issued_by" IS NOT NULL) AND ("issued_at" IS NOT NULL)))) NOT VALID;



ALTER TABLE ONLY "public"."purchases"
    ADD CONSTRAINT "purchases_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."reporting_exports"
    ADD CONSTRAINT "reporting_exports_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."reporting_snapshots"
    ADD CONSTRAINT "reporting_snapshots_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."reporting_snapshots"
    ADD CONSTRAINT "reporting_snapshots_snapshot_date_key" UNIQUE ("snapshot_date");



ALTER TABLE ONLY "public"."roster_workers"
    ADD CONSTRAINT "roster_workers_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rosters"
    ADD CONSTRAINT "rosters_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rotation_members"
    ADD CONSTRAINT "rotation_members_pkey" PRIMARY KEY ("team_id", "employee_id", "machine_id");



ALTER TABLE ONLY "public"."rotation_skips"
    ADD CONSTRAINT "rotation_skips_pkey" PRIMARY KEY ("rotation_id", "employee_id", "date");



ALTER TABLE ONLY "public"."rotation_teams"
    ADD CONSTRAINT "rotation_teams_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rotation_teams"
    ADD CONSTRAINT "rotation_teams_rotation_id_position_key" UNIQUE ("rotation_id", "position");



ALTER TABLE ONLY "public"."sales_invoices"
    ADD CONSTRAINT "sales_invoices_invoice_number_key" UNIQUE ("invoice_number");



ALTER TABLE ONLY "public"."sales_invoices"
    ADD CONSTRAINT "sales_invoices_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."saved_searches"
    ADD CONSTRAINT "saved_searches_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."scheduling_cost_models"
    ADD CONSTRAINT "scheduling_cost_models_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."shift_rotations"
    ADD CONSTRAINT "shift_rotations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."shifts"
    ADD CONSTRAINT "shifts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."skill_dependencies"
    ADD CONSTRAINT "skill_dependencies_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."skill_dependencies"
    ADD CONSTRAINT "skill_dependencies_unique" UNIQUE ("skill_id", "required_skill_id");



ALTER TABLE ONLY "public"."skill_proficiency_levels"
    ADD CONSTRAINT "skill_proficiency_levels_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."skills"
    ADD CONSTRAINT "skills_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."skills"
    ADD CONSTRAINT "skills_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."supplier_categories"
    ADD CONSTRAINT "supplier_categories_name_key" UNIQUE ("name");



ALTER TABLE ONLY "public"."supplier_categories"
    ADD CONSTRAINT "supplier_categories_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."supplier_profiles"
    ADD CONSTRAINT "supplier_profiles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."supplier_profiles"
    ADD CONSTRAINT "supplier_profiles_supplier_name_key" UNIQUE ("supplier_name");



ALTER TABLE ONLY "public"."task_logs"
    ADD CONSTRAINT "task_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."training_articles"
    ADD CONSTRAINT "training_articles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."training_articles"
    ADD CONSTRAINT "training_articles_slug_key" UNIQUE ("slug");



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_user_id_role_key" UNIQUE ("user_id", "role");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_email_unique" UNIQUE ("email");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."vistos_buenos"
    ADD CONSTRAINT "vistos_buenos_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."week_plan_snapshot_lines"
    ADD CONSTRAINT "week_plan_snapshot_lines_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."week_plan_snapshots"
    ADD CONSTRAINT "week_plan_snapshots_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."week_plan_snapshots"
    ADD CONSTRAINT "week_plan_snapshots_week_start_version_key" UNIQUE ("week_start", "version");



ALTER TABLE ONLY "public"."whatsapp_inbound_claims"
    ADD CONSTRAINT "whatsapp_inbound_claims_pkey" PRIMARY KEY ("channel", "wamid");



ALTER TABLE ONLY "public"."whatsapp_outbound_log"
    ADD CONSTRAINT "whatsapp_outbound_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."whatsapp_production_logs"
    ADD CONSTRAINT "whatsapp_production_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_pkey" PRIMARY KEY ("id");



CREATE UNIQUE INDEX "dispatch_guides_dte_folio_uq" ON "public"."dispatch_guides" USING "btree" ("dte_type", "dte_folio") WHERE ("dte_folio" IS NOT NULL);



CREATE UNIQUE INDEX "dispatch_guides_dte_idem_uq" ON "public"."dispatch_guides" USING "btree" ("dte_idempotency_key") WHERE ("dte_idempotency_key" IS NOT NULL);



CREATE UNIQUE INDEX "employees_badge_code_idx" ON "public"."employees" USING "btree" ("badge_code") WHERE ("badge_code" IS NOT NULL);



CREATE INDEX "idx_bulk_operation_jobs_requester" ON "public"."bulk_operation_jobs" USING "btree" ("requested_by", "created_at" DESC);



CREATE INDEX "idx_calibracion_status" ON "public"."estimator_calibration_proposals" USING "btree" ("status");



CREATE INDEX "idx_capture_events_applied" ON "public"."capture_events" USING "btree" ("applied");



CREATE INDEX "idx_capture_events_domain" ON "public"."capture_events" USING "btree" ("domain");



CREATE UNIQUE INDEX "idx_capture_events_legacy" ON "public"."capture_events" USING "btree" ("legacy_table", "legacy_id") WHERE ("legacy_id" IS NOT NULL);



CREATE INDEX "idx_capture_events_ot" ON "public"."capture_events" USING "btree" ("ot_id");



CREATE INDEX "idx_capture_events_status" ON "public"."capture_events" USING "btree" ("status");



CREATE INDEX "idx_clients_name" ON "public"."clients" USING "gin" ("name" "public"."gin_trgm_ops");



CREATE INDEX "idx_clients_name_btree" ON "public"."clients" USING "btree" ("lower"("name"));



CREATE UNIQUE INDEX "idx_clients_rut" ON "public"."clients" USING "btree" ("rut") WHERE (("rut" IS NOT NULL) AND ("rut" <> ''::"text"));



CREATE INDEX "idx_clients_salesman" ON "public"."clients" USING "btree" ("salesman_id");



CREATE INDEX "idx_compensation_rates_effective" ON "public"."compensation_rates" USING "btree" ("employee_id", "effective_from" DESC);



CREATE INDEX "idx_compensation_rates_employee_id" ON "public"."compensation_rates" USING "btree" ("employee_id");



CREATE INDEX "idx_cost_catalog_active" ON "public"."cost_catalog" USING "btree" ("is_active");



CREATE INDEX "idx_cost_catalog_category" ON "public"."cost_catalog" USING "btree" ("category");



CREATE UNIQUE INDEX "idx_cost_catalog_key" ON "public"."cost_catalog" USING "btree" ("catalog_key") WHERE ("catalog_key" IS NOT NULL);



CREATE INDEX "idx_dies_cliente" ON "public"."dies" USING "btree" ("client_id");



CREATE INDEX "idx_dies_medida" ON "public"."dies" USING "btree" ("width_cm", "height_cm") WHERE ("status" = 'activo'::"text");



CREATE INDEX "idx_dispatch_guides_invoice" ON "public"."dispatch_guides" USING "btree" ("invoice_id");



CREATE INDEX "idx_dispatch_guides_ot" ON "public"."dispatch_guides" USING "btree" ("ot_id");



CREATE INDEX "idx_dispatch_guides_status" ON "public"."dispatch_guides" USING "btree" ("status");



CREATE INDEX "idx_domain_events_ot_id" ON "public"."domain_events" USING "btree" ("ot_id");



CREATE INDEX "idx_domain_events_type_created" ON "public"."domain_events" USING "btree" ("event_type", "created_at" DESC);



CREATE INDEX "idx_employee_incentives_awarded_date" ON "public"."employee_incentives" USING "btree" ("awarded_date");



CREATE INDEX "idx_employee_incentives_employee_id" ON "public"."employee_incentives" USING "btree" ("employee_id");



CREATE INDEX "idx_employee_incentives_status" ON "public"."employee_incentives" USING "btree" ("status");



CREATE INDEX "idx_employee_skills_employee_id" ON "public"."employee_skills" USING "btree" ("employee_id");



CREATE INDEX "idx_employee_skills_skill_id" ON "public"."employee_skills" USING "btree" ("skill_id");



CREATE INDEX "idx_employees_department" ON "public"."employees" USING "btree" ("department");



CREATE INDEX "idx_employees_status" ON "public"."employees" USING "btree" ("status");



CREATE INDEX "idx_employees_user_id" ON "public"."employees" USING "btree" ("user_id");



CREATE INDEX "idx_employment_contracts_active" ON "public"."employment_contracts" USING "btree" ("employee_id", "is_active");



CREATE INDEX "idx_employment_contracts_dates" ON "public"."employment_contracts" USING "btree" ("start_date", "end_date");



CREATE INDEX "idx_employment_contracts_employee_id" ON "public"."employment_contracts" USING "btree" ("employee_id");



CREATE UNIQUE INDEX "idx_facturas_folio_por_emisor" ON "public"."purchase_invoices" USING "btree" ("issuer_rut", "invoice_number") WHERE (("issuer_rut" IS NOT NULL) AND ("invoice_number" IS NOT NULL));



CREATE INDEX "idx_hr_compliance_access_logs_accessed_at" ON "public"."hr_compliance_access_logs" USING "btree" ("accessed_at" DESC);



CREATE INDEX "idx_hr_compliance_access_logs_accessed_by" ON "public"."hr_compliance_access_logs" USING "btree" ("accessed_by");



CREATE INDEX "idx_hr_compliance_access_logs_employee_id" ON "public"."hr_compliance_access_logs" USING "btree" ("employee_id");



CREATE INDEX "idx_hr_compliance_access_logs_table_name" ON "public"."hr_compliance_access_logs" USING "btree" ("table_name");



CREATE INDEX "idx_hr_data_retention_policies_active" ON "public"."hr_data_retention_policies" USING "btree" ("is_active");



CREATE INDEX "idx_hr_documents_employee_id" ON "public"."hr_documents" USING "btree" ("employee_id");



CREATE INDEX "idx_hr_documents_expires_on" ON "public"."hr_documents" USING "btree" ("expires_on");



CREATE INDEX "idx_hr_documents_status" ON "public"."hr_documents" USING "btree" ("status");



CREATE INDEX "idx_hr_sensitive_audit_log_changed_at" ON "public"."hr_sensitive_audit_log" USING "btree" ("changed_at" DESC);



CREATE INDEX "idx_hr_sensitive_audit_log_changed_by" ON "public"."hr_sensitive_audit_log" USING "btree" ("changed_by");



CREATE INDEX "idx_hr_sensitive_audit_log_employee_id" ON "public"."hr_sensitive_audit_log" USING "btree" ("employee_id");



CREATE INDEX "idx_hr_sensitive_audit_log_table_name" ON "public"."hr_sensitive_audit_log" USING "btree" ("table_name");



CREATE INDEX "idx_incentive_rules_active" ON "public"."incentive_rules" USING "btree" ("is_active");



CREATE INDEX "idx_incentive_rules_effective_dates" ON "public"."incentive_rules" USING "btree" ("effective_from", "effective_to");



CREATE INDEX "idx_integration_connectors_provider" ON "public"."integration_connectors" USING "btree" ("provider", "status");



CREATE INDEX "idx_inventory_items_barcode" ON "public"."inventory_items" USING "btree" ("barcode_value");



CREATE INDEX "idx_inventory_items_category" ON "public"."inventory_items" USING "btree" ("category");



CREATE INDEX "idx_inventory_items_is_active" ON "public"."inventory_items" USING "btree" ("is_active");



CREATE INDEX "idx_inventory_items_material_kind" ON "public"."inventory_items" USING "btree" ("material_kind");



CREATE INDEX "idx_inventory_items_qr" ON "public"."inventory_items" USING "btree" ("qr_value");



CREATE INDEX "idx_inventory_lots_cert_expiry" ON "public"."inventory_lots" USING "btree" ("certification_expires_on");



CREATE INDEX "idx_inventory_lots_item_id" ON "public"."inventory_lots" USING "btree" ("item_id");



CREATE INDEX "idx_inventory_tx_created_at" ON "public"."inventory_stock_transactions" USING "btree" ("created_at" DESC);



CREATE INDEX "idx_inventory_tx_item_id" ON "public"."inventory_stock_transactions" USING "btree" ("item_id");



CREATE INDEX "idx_inventory_tx_lot_id" ON "public"."inventory_stock_transactions" USING "btree" ("lot_id");



CREATE INDEX "idx_inventory_tx_work_order_id" ON "public"."inventory_stock_transactions" USING "btree" ("work_order_id");



CREATE INDEX "idx_leave_balances_employee_id" ON "public"."leave_balances" USING "btree" ("employee_id");



CREATE INDEX "idx_leave_balances_employee_year" ON "public"."leave_balances" USING "btree" ("employee_id", "balance_year");



CREATE INDEX "idx_leave_balances_leave_type" ON "public"."leave_balances" USING "btree" ("leave_type");



CREATE INDEX "idx_leave_requests_dates" ON "public"."leave_requests" USING "btree" ("start_date", "end_date");



CREATE INDEX "idx_leave_requests_employee_id" ON "public"."leave_requests" USING "btree" ("employee_id");



CREATE INDEX "idx_leave_requests_status" ON "public"."leave_requests" USING "btree" ("status");



CREATE INDEX "idx_machine_parts_critica" ON "public"."machine_parts" USING "btree" ("criticality") WHERE ("criticality" = ANY (ARRAY['critica'::"text", 'alta'::"text"]));



CREATE INDEX "idx_machine_parts_item" ON "public"."machine_parts" USING "btree" ("inventory_item_id") WHERE ("inventory_item_id" IS NOT NULL);



CREATE INDEX "idx_machine_parts_machine" ON "public"."machine_parts" USING "btree" ("machine_id");



CREATE INDEX "idx_machine_parts_system" ON "public"."machine_parts" USING "btree" ("system_id");



CREATE INDEX "idx_machine_skill_requirements_machine_id" ON "public"."machine_skill_requirements" USING "btree" ("machine_id");



CREATE INDEX "idx_machine_skill_requirements_skill_id" ON "public"."machine_skill_requirements" USING "btree" ("skill_id");



CREATE INDEX "idx_machine_supply_item" ON "public"."machine_supply_requirements" USING "btree" ("inventory_item_id");



CREATE INDEX "idx_machine_supply_machine" ON "public"."machine_supply_requirements" USING "btree" ("machine_id");



CREATE INDEX "idx_machine_training_paths_machine" ON "public"."machine_training_paths" USING "btree" ("machine_id", "step_order");



CREATE INDEX "idx_machine_training_progress_emp" ON "public"."machine_training_progress" USING "btree" ("employee_id");



CREATE INDEX "idx_machine_usage_readings_machine" ON "public"."machine_usage_readings" USING "btree" ("machine_id", "read_at" DESC);



CREATE INDEX "idx_machines_active" ON "public"."machines" USING "btree" ("is_active");



CREATE INDEX "idx_machines_type" ON "public"."machines" USING "btree" ("type");



CREATE INDEX "idx_maint_programs_active" ON "public"."maintenance_programs" USING "btree" ("is_active");



CREATE INDEX "idx_maint_programs_machine_id" ON "public"."maintenance_programs" USING "btree" ("machine_id");



CREATE INDEX "idx_maintenance_task_completions_work_order" ON "public"."maintenance_task_completions" USING "btree" ("work_order_id");



CREATE INDEX "idx_maintenance_work_orders_assigned" ON "public"."maintenance_work_orders" USING "btree" ("assigned_to");



CREATE INDEX "idx_maintenance_work_orders_date" ON "public"."maintenance_work_orders" USING "btree" ("scheduled_date");



CREATE INDEX "idx_maintenance_work_orders_machine" ON "public"."maintenance_work_orders" USING "btree" ("machine_id");



CREATE INDEX "idx_maintenance_work_orders_status" ON "public"."maintenance_work_orders" USING "btree" ("status");



CREATE INDEX "idx_notifications_user_created" ON "public"."notifications" USING "btree" ("user_id", "created_at" DESC);



CREATE INDEX "idx_notifications_user_unread" ON "public"."notifications" USING "btree" ("user_id", "is_read") WHERE ("is_read" = false);



CREATE INDEX "idx_ot_approvals_decision" ON "public"."ot_approvals" USING "btree" ("ot_id", "decision") WHERE ("decision" IS NOT NULL);



CREATE INDEX "idx_ot_approvals_ot" ON "public"."ot_approvals" USING "btree" ("ot_id");



CREATE INDEX "idx_ot_approvals_status" ON "public"."ot_approvals" USING "btree" ("status") WHERE ("status" = 'pending'::"public"."ot_approval_status");



CREATE INDEX "idx_ot_attachments_draft" ON "public"."ot_attachments" USING "btree" ("draft_id") WHERE ("draft_id" IS NOT NULL);



CREATE INDEX "idx_ot_attachments_ot" ON "public"."ot_attachments" USING "btree" ("ot_id") WHERE ("ot_id" IS NOT NULL);



CREATE INDEX "idx_ot_attachments_vb_id" ON "public"."ot_attachments" USING "btree" ("vb_id") WHERE ("vb_id" IS NOT NULL);



CREATE INDEX "idx_ot_cost_lines_kind" ON "public"."ot_cost_lines" USING "btree" ("ot_id", "kind");



CREATE INDEX "idx_ot_cost_lines_ot" ON "public"."ot_cost_lines" USING "btree" ("ot_id");



CREATE INDEX "idx_ot_cost_lines_ref" ON "public"."ot_cost_lines" USING "btree" ("ref_type", "ref_id");



CREATE INDEX "idx_ot_drafts_user" ON "public"."ot_drafts" USING "btree" ("user_id", "updated_at" DESC);



CREATE INDEX "idx_ot_operations_ot_id" ON "public"."ot_operations" USING "btree" ("ot_id");



CREATE INDEX "idx_ot_requirements_ot" ON "public"."ot_requirements" USING "btree" ("ot_id");



CREATE INDEX "idx_ot_requirements_pendientes" ON "public"."ot_requirements" USING "btree" ("ot_id") WHERE ("status" = ANY (ARRAY['pendiente'::"text", 'en_curso'::"text"]));



CREATE INDEX "idx_ot_schedule_machine_date" ON "public"."ot_machine_schedule" USING "btree" ("machine_id", "scheduled_start") WHERE ("scheduled_start" IS NOT NULL);



CREATE INDEX "idx_ot_schedule_ot_id" ON "public"."ot_machine_schedule" USING "btree" ("ot_id");



CREATE INDEX "idx_ot_stage_reports_abiertas" ON "public"."ot_stage_reports" USING "btree" ("ot_id") WHERE ("hours" IS NULL);



CREATE INDEX "idx_ot_stage_reports_etapa" ON "public"."ot_stage_reports" USING "btree" ("workflow_step", "created_at" DESC);



CREATE INDEX "idx_ot_stage_reports_ot" ON "public"."ot_stage_reports" USING "btree" ("ot_id", "created_at" DESC);



CREATE INDEX "idx_ot_state_transitions_ot_created" ON "public"."ot_state_transitions" USING "btree" ("ot_id", "created_at" DESC);



CREATE INDEX "idx_ot_status_history_ot" ON "public"."ot_status_history" USING "btree" ("ot_id", "created_at" DESC);



CREATE INDEX "idx_ot_templates_active" ON "public"."ot_templates" USING "btree" ("is_active") WHERE ("is_active" = true);



CREATE INDEX "idx_ots_assigned_machine" ON "public"."ots" USING "btree" ("assigned_machine_id") WHERE ("assigned_machine_id" IS NOT NULL);



CREATE INDEX "idx_ots_cancelled_at" ON "public"."ots" USING "btree" ("cancelled_at") WHERE ("cancelled_at" IS NOT NULL);



CREATE INDEX "idx_ots_client_id" ON "public"."ots" USING "btree" ("client_id");



CREATE INDEX "idx_ots_die" ON "public"."ots" USING "btree" ("die_id") WHERE ("die_id" IS NOT NULL);



CREATE INDEX "idx_ots_salesman" ON "public"."ots" USING "btree" ("salesman_id");



CREATE UNIQUE INDEX "idx_ots_share_token" ON "public"."ots" USING "btree" ("share_token");



CREATE INDEX "idx_ots_split_group" ON "public"."ots" USING "btree" ("split_group_id") WHERE ("split_group_id" IS NOT NULL);



CREATE INDEX "idx_ots_vb" ON "public"."ots" USING "btree" ("vb_id");



CREATE INDEX "idx_permission_templates_role_dept" ON "public"."permission_templates" USING "btree" ("role", "department") WHERE ("is_active" = true);



CREATE INDEX "idx_proficiency_levels_level" ON "public"."skill_proficiency_levels" USING "btree" ("level");



CREATE INDEX "idx_proficiency_levels_skill_id" ON "public"."skill_proficiency_levels" USING "btree" ("skill_id");



CREATE INDEX "idx_program_tasks_active" ON "public"."program_tasks" USING "btree" ("is_active");



CREATE INDEX "idx_program_tasks_frequency" ON "public"."program_tasks" USING "btree" ("frequency");



CREATE INDEX "idx_program_tasks_program_id" ON "public"."program_tasks" USING "btree" ("program_id");



CREATE INDEX "idx_ptlogs_program_week" ON "public"."program_task_logs" USING "btree" ("program_id", "week_start");



CREATE INDEX "idx_ptlogs_task_id" ON "public"."program_task_logs" USING "btree" ("task_id");



CREATE INDEX "idx_ptlogs_week_start" ON "public"."program_task_logs" USING "btree" ("week_start");



CREATE INDEX "idx_purchase_invoices_purchase" ON "public"."purchase_invoices" USING "btree" ("purchase_id");



CREATE INDEX "idx_purchase_invoices_status" ON "public"."purchase_invoices" USING "btree" ("status");



CREATE INDEX "idx_purchase_items_machine_part" ON "public"."purchase_items" USING "btree" ("machine_part_id") WHERE ("machine_part_id" IS NOT NULL);



CREATE UNIQUE INDEX "idx_purchases_oc_number" ON "public"."purchases" USING "btree" ("oc_number");



CREATE INDEX "idx_purchases_ot" ON "public"."purchases" USING "btree" ("ot_id");



CREATE INDEX "idx_purchases_status" ON "public"."purchases" USING "btree" ("status");



CREATE INDEX "idx_reporting_exports_requester" ON "public"."reporting_exports" USING "btree" ("requested_by", "created_at" DESC);



CREATE INDEX "idx_reporting_snapshots_date" ON "public"."reporting_snapshots" USING "btree" ("snapshot_date" DESC);



CREATE INDEX "idx_reservas_lote_activas" ON "public"."inventory_reservations" USING "btree" ("lot_id") WHERE ("status" = 'activa'::"text");



CREATE UNIQUE INDEX "idx_reservas_una_por_ot_y_lote" ON "public"."inventory_reservations" USING "btree" ("ot_id", "lot_id") WHERE ("status" = 'activa'::"text");



CREATE INDEX "idx_roster_workers_employee_id" ON "public"."roster_workers" USING "btree" ("employee_id");



CREATE INDEX "idx_sales_invoices_client" ON "public"."sales_invoices" USING "btree" ("client_id");



CREATE INDEX "idx_sales_invoices_ot" ON "public"."sales_invoices" USING "btree" ("ot_id");



CREATE INDEX "idx_sales_invoices_status" ON "public"."sales_invoices" USING "btree" ("status");



CREATE INDEX "idx_saved_searches_user_domain" ON "public"."saved_searches" USING "btree" ("user_id", "domain", "created_at" DESC);



CREATE INDEX "idx_skill_dependencies_required_skill_id" ON "public"."skill_dependencies" USING "btree" ("required_skill_id");



CREATE INDEX "idx_skill_dependencies_skill_id" ON "public"."skill_dependencies" USING "btree" ("skill_id");



CREATE INDEX "idx_skills_active" ON "public"."skills" USING "btree" ("is_active");



CREATE INDEX "idx_skills_category" ON "public"."skills" USING "btree" ("category");



CREATE UNIQUE INDEX "idx_skills_code" ON "public"."skills" USING "btree" ("code");



CREATE INDEX "idx_skills_display_order" ON "public"."skills" USING "btree" ("display_order");



CREATE INDEX "idx_skills_parent_skill_id" ON "public"."skills" USING "btree" ("parent_skill_id");



CREATE INDEX "idx_skills_tree_type" ON "public"."skills" USING "btree" ("skill_tree_type");



CREATE INDEX "idx_supplier_profiles_name" ON "public"."supplier_profiles" USING "btree" ("supplier_name");



CREATE INDEX "idx_task_logs_employee_id" ON "public"."task_logs" USING "btree" ("employee_id");



CREATE INDEX "idx_training_articles_published" ON "public"."training_articles" USING "btree" ("is_published", "created_at" DESC);



CREATE INDEX "idx_vb_client" ON "public"."vistos_buenos" USING "btree" ("client_id");



CREATE INDEX "idx_vb_salesman" ON "public"."vistos_buenos" USING "btree" ("salesman_id");



CREATE INDEX "idx_vb_status" ON "public"."vistos_buenos" USING "btree" ("status");



CREATE INDEX "idx_wa_logs_created_at" ON "public"."whatsapp_production_logs" USING "btree" ("created_at" DESC);



CREATE UNIQUE INDEX "idx_wa_logs_external_message_id" ON "public"."whatsapp_production_logs" USING "btree" ("external_message_id") WHERE ("external_message_id" IS NOT NULL);



CREATE INDEX "idx_wa_logs_message_type" ON "public"."whatsapp_production_logs" USING "btree" ("message_type");



CREATE INDEX "idx_wa_logs_operator_phone" ON "public"."whatsapp_production_logs" USING "btree" ("operator_phone");



CREATE INDEX "idx_wa_logs_ot_id" ON "public"."whatsapp_production_logs" USING "btree" ("ot_id");



CREATE INDEX "idx_wa_logs_ot_number" ON "public"."whatsapp_production_logs" USING "btree" ("ot_number");



CREATE INDEX "idx_wa_logs_review_status" ON "public"."whatsapp_production_logs" USING "btree" ("review_status");



CREATE INDEX "idx_wa_logs_start_log" ON "public"."whatsapp_production_logs" USING "btree" ("start_log_id") WHERE ("start_log_id" IS NOT NULL);



CREATE UNIQUE INDEX "idx_wa_warehouse_logs_external_message_id" ON "public"."whatsapp_warehouse_logs" USING "btree" ("external_message_id") WHERE ("external_message_id" IS NOT NULL);



CREATE INDEX "idx_week_plan_lines_snapshot" ON "public"."week_plan_snapshot_lines" USING "btree" ("snapshot_id", "machine_id", "scheduled_date", "sort_order");



CREATE INDEX "idx_week_plan_snapshots_week" ON "public"."week_plan_snapshots" USING "btree" ("week_start", "status", "version" DESC);



CREATE INDEX "idx_wh_logs_action_type" ON "public"."whatsapp_warehouse_logs" USING "btree" ("action_type");



CREATE INDEX "idx_wh_logs_created_at" ON "public"."whatsapp_warehouse_logs" USING "btree" ("created_at" DESC);



CREATE INDEX "idx_wh_logs_item_id" ON "public"."whatsapp_warehouse_logs" USING "btree" ("item_id");



CREATE INDEX "idx_wh_logs_operator_phone" ON "public"."whatsapp_warehouse_logs" USING "btree" ("operator_phone");



CREATE INDEX "idx_wh_logs_ot_number" ON "public"."whatsapp_warehouse_logs" USING "btree" ("ot_number") WHERE ("ot_number" IS NOT NULL);



CREATE INDEX "idx_wh_logs_pending" ON "public"."whatsapp_warehouse_logs" USING "btree" ("review_status", "created_at" DESC) WHERE ("review_status" = 'pending'::"public"."warehouse_review_status");



CREATE INDEX "idx_wh_logs_review_status" ON "public"."whatsapp_warehouse_logs" USING "btree" ("review_status");



CREATE INDEX "idx_wh_logs_today" ON "public"."whatsapp_warehouse_logs" USING "btree" ("action_type", "created_at");



CREATE INDEX "idx_whatsapp_outbound_log_created" ON "public"."whatsapp_outbound_log" USING "btree" ("created_at" DESC);



CREATE INDEX "idx_work_orders_abiertas" ON "public"."maintenance_work_orders" USING "btree" ("machine_id", "status") WHERE ("status" = ANY (ARRAY['pending'::"text", 'in_progress'::"text"]));



CREATE INDEX "idx_work_orders_assigned" ON "public"."maintenance_work_orders" USING "btree" ("assigned_to") WHERE ("assigned_to" IS NOT NULL);



CREATE INDEX "idx_work_orders_part" ON "public"."maintenance_work_orders" USING "btree" ("part_id") WHERE ("part_id" IS NOT NULL);



CREATE INDEX "idx_work_orders_schedule" ON "public"."maintenance_work_orders" USING "btree" ("schedule_id") WHERE ("schedule_id" IS NOT NULL);



CREATE INDEX "idx_worker_assignments_employee_id" ON "public"."worker_assignments" USING "btree" ("employee_id");



CREATE INDEX "idx_worker_assignments_ot_id" ON "public"."worker_assignments" USING "btree" ("ot_id") WHERE ("ot_id" IS NOT NULL);



CREATE INDEX "inventory_lots_purchase_id_idx" ON "public"."inventory_lots" USING "btree" ("purchase_id");



CREATE UNIQUE INDEX "machines_qr_token_idx" ON "public"."machines" USING "btree" ("qr_token");



CREATE INDEX "maintenance_work_orders_avance_pendiente_idx" ON "public"."maintenance_work_orders" USING "btree" ("machine_id") WHERE "avance_pendiente";



CREATE INDEX "ot_cost_lines_employee_id_idx" ON "public"."ot_cost_lines" USING "btree" ("employee_id") WHERE ("employee_id" IS NOT NULL);



CREATE UNIQUE INDEX "ot_cost_lines_una_anulacion_por_correccion" ON "public"."ot_cost_lines" USING "btree" ("ref_id") WHERE ("source" = 'anulacion'::"text");



CREATE INDEX "purchase_items_lot_id_idx" ON "public"."purchase_items" USING "btree" ("lot_id");



CREATE INDEX "purchase_items_purchase_id_idx" ON "public"."purchase_items" USING "btree" ("purchase_id");



CREATE UNIQUE INDEX "roster_workers_employee_unique" ON "public"."roster_workers" USING "btree" ("roster_id", "employee_id") WHERE ("employee_id" IS NOT NULL);



CREATE UNIQUE INDEX "sales_invoices_dte_folio_uq" ON "public"."sales_invoices" USING "btree" ("dte_type", "dte_folio") WHERE ("dte_folio" IS NOT NULL);



CREATE UNIQUE INDEX "sales_invoices_dte_idem_uq" ON "public"."sales_invoices" USING "btree" ("dte_idempotency_key") WHERE ("dte_idempotency_key" IS NOT NULL);



CREATE UNIQUE INDEX "scheduling_cost_models_active_unique" ON "public"."scheduling_cost_models" USING "btree" ("is_active") WHERE ("is_active" = true);



CREATE UNIQUE INDEX "shifts_code_vigente" ON "public"."shifts" USING "btree" ("code") WHERE (("code" IS NOT NULL) AND ("archived_at" IS NULL));



CREATE UNIQUE INDEX "uq_machine_skill_requirement" ON "public"."machine_skill_requirements" USING "btree" ("machine_id", "skill_id");



CREATE UNIQUE INDEX "uq_wh_logs_dedup" ON "public"."whatsapp_warehouse_logs" USING "btree" ("item_id", "operator_phone", "action_type", "message_timestamp") WHERE ("item_id" IS NOT NULL);



CREATE INDEX "whatsapp_inbound_claims_claimed_at" ON "public"."whatsapp_inbound_claims" USING "btree" ("claimed_at");



CREATE INDEX "worker_assignments_employee_id_idx" ON "public"."worker_assignments" USING "btree" ("employee_id");



CREATE INDEX "worker_assignments_machine_date_idx" ON "public"."worker_assignments" USING "btree" ("machine_id", "date");



CREATE INDEX "worker_assignments_machine_id_idx" ON "public"."worker_assignments" USING "btree" ("machine_id");



CREATE INDEX "worker_assignments_rotation_date" ON "public"."worker_assignments" USING "btree" ("rotation_id", "date") WHERE ("rotation_id" IS NOT NULL);



CREATE OR REPLACE VIEW "public"."inventory_items_stock_v" WITH ("security_invoker"='true') AS
 SELECT "i"."id",
    "i"."sku",
    "i"."barcode_value",
    "i"."qr_value",
    "i"."name",
    "i"."category",
    "i"."unit",
    "i"."min_stock",
    "i"."estimated_unit_cost",
    "i"."is_certification_required",
    "i"."is_active",
    "i"."notes",
    "i"."created_at",
    "i"."updated_at",
    (COALESCE("sum"("l"."quantity_available"), (0)::numeric))::numeric(12,3) AS "current_stock",
    (COALESCE(("sum"(("l"."quantity_available" * "l"."unit_cost")) / NULLIF("sum"("l"."quantity_available"), (0)::numeric)), "i"."estimated_unit_cost"))::numeric(12,4) AS "weighted_unit_cost",
    "i"."material_kind"
   FROM ("public"."inventory_items" "i"
     LEFT JOIN "public"."inventory_lots" "l" ON (("l"."item_id" = "i"."id")))
  GROUP BY "i"."id";



CREATE OR REPLACE TRIGGER "apply_leave_request_balance" AFTER INSERT OR UPDATE ON "public"."leave_requests" FOR EACH ROW EXECUTE FUNCTION "public"."apply_leave_request_balance"();



CREATE OR REPLACE TRIGGER "audit_compensation_rates_changes" AFTER INSERT OR DELETE OR UPDATE ON "public"."compensation_rates" FOR EACH ROW EXECUTE FUNCTION "public"."trg_audit_hr_sensitive_table_changes"();



CREATE OR REPLACE TRIGGER "audit_employee_incentives_changes" AFTER INSERT OR DELETE OR UPDATE ON "public"."employee_incentives" FOR EACH ROW EXECUTE FUNCTION "public"."trg_audit_hr_sensitive_table_changes"();



CREATE OR REPLACE TRIGGER "audit_employment_contracts_changes" AFTER INSERT OR DELETE OR UPDATE ON "public"."employment_contracts" FOR EACH ROW EXECUTE FUNCTION "public"."trg_audit_hr_sensitive_table_changes"();



CREATE OR REPLACE TRIGGER "audit_incentive_rules_changes" AFTER INSERT OR DELETE OR UPDATE ON "public"."incentive_rules" FOR EACH ROW EXECUTE FUNCTION "public"."trg_audit_hr_sensitive_table_changes"();



CREATE OR REPLACE TRIGGER "audit_leave_approval_changes" AFTER UPDATE ON "public"."leave_requests" FOR EACH ROW EXECUTE FUNCTION "public"."trg_audit_leave_approval_changes"();



CREATE OR REPLACE TRIGGER "check_compensation_contract_alignment" BEFORE INSERT OR UPDATE ON "public"."compensation_rates" FOR EACH ROW EXECUTE FUNCTION "public"."validate_compensation_contract_alignment"();



CREATE OR REPLACE TRIGGER "init_leave_balances_on_employee" AFTER INSERT ON "public"."employees" FOR EACH ROW EXECUTE FUNCTION "public"."initialize_leave_balances_on_employee"();



CREATE OR REPLACE TRIGGER "machine_supply_requirements_updated_at" BEFORE UPDATE ON "public"."machine_supply_requirements" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "mirror_production_to_capture" AFTER INSERT OR UPDATE ON "public"."whatsapp_production_logs" FOR EACH ROW EXECUTE FUNCTION "public"."mirror_legacy_capture"();



CREATE OR REPLACE TRIGGER "mirror_warehouse_to_capture" AFTER INSERT OR UPDATE ON "public"."whatsapp_warehouse_logs" FOR EACH ROW EXECUTE FUNCTION "public"."mirror_legacy_capture"();



CREATE OR REPLACE TRIGGER "ot_financials_set_updated_at" BEFORE UPDATE ON "public"."ot_financials" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "prevent_hr_compliance_access_logs_mutation" BEFORE DELETE OR UPDATE ON "public"."hr_compliance_access_logs" FOR EACH ROW EXECUTE FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"();



CREATE OR REPLACE TRIGGER "prevent_hr_sensitive_audit_log_mutations" BEFORE DELETE OR UPDATE ON "public"."hr_sensitive_audit_log" FOR EACH ROW EXECUTE FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"();



CREATE OR REPLACE TRIGGER "set_hr_document_remind_on" BEFORE INSERT OR UPDATE ON "public"."hr_documents" FOR EACH ROW EXECUTE FUNCTION "public"."set_hr_document_remind_on"();



CREATE OR REPLACE TRIGGER "set_leave_request_audit" BEFORE INSERT OR UPDATE ON "public"."leave_requests" FOR EACH ROW EXECUTE FUNCTION "public"."set_leave_request_audit_fields"();



CREATE OR REPLACE TRIGGER "trg_actual_cost_only_when_consumed" BEFORE INSERT ON "public"."ot_cost_lines" FOR EACH ROW EXECUTE FUNCTION "public"."actual_cost_only_when_consumed"();



CREATE OR REPLACE TRIGGER "trg_clients_updated_at" BEFORE UPDATE ON "public"."clients" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_cost_ot_material_movement" AFTER INSERT OR DELETE OR UPDATE OF "work_order_id", "tx_type", "quantity", "unit_cost", "lot_id" ON "public"."inventory_stock_transactions" FOR EACH ROW EXECUTE FUNCTION "public"."cost_ot_material_movement"();



CREATE OR REPLACE TRIGGER "trg_fragment_inherits_route" BEFORE INSERT ON "public"."ots" FOR EACH ROW EXECUTE FUNCTION "public"."fragment_inherits_route"();



CREATE OR REPLACE TRIGGER "trg_integration_connectors_updated_at" BEFORE UPDATE ON "public"."integration_connectors" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_lineas_oc_emitida" BEFORE INSERT OR DELETE OR UPDATE ON "public"."purchase_items" FOR EACH ROW EXECUTE FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"();



CREATE OR REPLACE TRIGGER "trg_log_ot_status_transition" AFTER UPDATE ON "public"."ots" FOR EACH ROW EXECUTE FUNCTION "public"."log_ot_status_transition"();



CREATE OR REPLACE TRIGGER "trg_marcar_uso_de_troquel" AFTER UPDATE OF "die_id" ON "public"."ots" FOR EACH ROW EXECUTE FUNCTION "public"."marcar_uso_de_troquel"();



CREATE OR REPLACE TRIGGER "trg_oc_emitida_no_se_edita" BEFORE UPDATE ON "public"."purchases" FOR EACH ROW EXECUTE FUNCTION "public"."oc_emitida_no_se_edita"();



CREATE OR REPLACE TRIGGER "trg_ot_drafts_updated_at" BEFORE UPDATE ON "public"."ot_drafts" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_ot_templates_updated_at" BEFORE UPDATE ON "public"."ot_templates" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_permission_templates_updated_at" BEFORE UPDATE ON "public"."permission_templates" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_reflejar_aprobacion" AFTER INSERT OR UPDATE OF "decision" ON "public"."ot_approvals" FOR EACH ROW EXECUTE FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"();



CREATE OR REPLACE TRIGGER "trg_saved_searches_updated_at" BEFORE UPDATE ON "public"."saved_searches" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "trg_sync_inventory_lot_quantities" BEFORE INSERT ON "public"."inventory_stock_transactions" FOR EACH ROW EXECUTE FUNCTION "public"."sync_inventory_lot_quantities"();



CREATE OR REPLACE TRIGGER "trg_sync_machine_usage_counter" AFTER INSERT ON "public"."machine_usage_readings" FOR EACH ROW EXECUTE FUNCTION "public"."sync_machine_usage_counter"();



CREATE OR REPLACE TRIGGER "trg_sync_ot_completed_at" BEFORE UPDATE OF "status" ON "public"."ots" FOR EACH ROW EXECUTE FUNCTION "public"."sync_ot_completed_at"();



CREATE OR REPLACE TRIGGER "trg_training_articles_updated_at" BEFORE UPDATE ON "public"."training_articles" FOR EACH ROW EXECUTE FUNCTION "public"."set_updated_at"();



CREATE OR REPLACE TRIGGER "update_app_settings_updated_at" BEFORE UPDATE ON "public"."app_settings" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_capture_events_updated_at" BEFORE UPDATE ON "public"."capture_events" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_compensation_rates_updated_at" BEFORE UPDATE ON "public"."compensation_rates" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_cost_catalog_updated_at" BEFORE UPDATE ON "public"."cost_catalog" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_dispatch_guides_updated_at" BEFORE UPDATE ON "public"."dispatch_guides" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_employee_incentives_updated_at" BEFORE UPDATE ON "public"."employee_incentives" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_employee_skills_updated_at" BEFORE UPDATE ON "public"."employee_skills" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_employees_updated_at" BEFORE UPDATE ON "public"."employees" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_employment_contracts_updated_at" BEFORE UPDATE ON "public"."employment_contracts" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_equipment_investments_updated_at" BEFORE UPDATE ON "public"."equipment_investments" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_hr_data_retention_policies_updated_at" BEFORE UPDATE ON "public"."hr_data_retention_policies" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_hr_documents_updated_at" BEFORE UPDATE ON "public"."hr_documents" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_incentive_rules_updated_at" BEFORE UPDATE ON "public"."incentive_rules" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_inventory_items_updated_at" BEFORE UPDATE ON "public"."inventory_items" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_jobs_updated_at" BEFORE UPDATE ON "public"."jobs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_leave_balances_updated_at" BEFORE UPDATE ON "public"."leave_balances" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_leave_policies_updated_at" BEFORE UPDATE ON "public"."leave_policies" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_leave_requests_updated_at" BEFORE UPDATE ON "public"."leave_requests" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_machine_costs_updated_at" BEFORE UPDATE ON "public"."machine_costs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_machine_downtime_logs_updated_at" BEFORE UPDATE ON "public"."machine_downtime_logs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_machine_shift_patterns_updated_at" BEFORE UPDATE ON "public"."machine_shift_patterns" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_machines_updated_at" BEFORE UPDATE ON "public"."machines" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_maintenance_alerts_updated_at" BEFORE UPDATE ON "public"."maintenance_alerts" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_maintenance_checklists_updated_at" BEFORE UPDATE ON "public"."maintenance_checklists" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_maintenance_logs_updated_at" BEFORE UPDATE ON "public"."maintenance_logs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_maintenance_programs_updated_at" BEFORE UPDATE ON "public"."maintenance_programs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_maintenance_schedules_updated_at" BEFORE UPDATE ON "public"."maintenance_schedules" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_ot_financials_updated_at" BEFORE UPDATE ON "public"."ot_financials" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_ot_machine_schedule_updated_at" BEFORE UPDATE ON "public"."ot_machine_schedule" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_ot_operations_updated_at" BEFORE UPDATE ON "public"."ot_operations" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_ots_updated_at" BEFORE UPDATE ON "public"."ots" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_purchase_invoices_updated_at" BEFORE UPDATE ON "public"."purchase_invoices" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_rosters_updated_at" BEFORE UPDATE ON "public"."rosters" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_sales_invoices_updated_at" BEFORE UPDATE ON "public"."sales_invoices" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_scheduling_cost_models_updated_at" BEFORE UPDATE ON "public"."scheduling_cost_models" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_shift_rotations_updated_at" BEFORE UPDATE ON "public"."shift_rotations" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_skills_updated_at" BEFORE UPDATE ON "public"."skills" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_supplier_profiles_updated_at" BEFORE UPDATE ON "public"."supplier_profiles" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_vistos_buenos_updated_at" BEFORE UPDATE ON "public"."vistos_buenos" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_wa_logs_updated_at" BEFORE UPDATE ON "public"."whatsapp_production_logs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_wh_logs_updated_at" BEFORE UPDATE ON "public"."whatsapp_warehouse_logs" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "update_worker_assignments_updated_at" BEFORE UPDATE ON "public"."worker_assignments" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at_column"();



CREATE OR REPLACE TRIGGER "validate_worker_assignment_compliance" BEFORE INSERT OR UPDATE ON "public"."worker_assignments" FOR EACH ROW EXECUTE FUNCTION "public"."validate_worker_assignment_compliance"();



ALTER TABLE ONLY "public"."capture_events"
    ADD CONSTRAINT "capture_events_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."capture_events"
    ADD CONSTRAINT "capture_events_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."capture_events"
    ADD CONSTRAINT "capture_events_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."capture_events"
    ADD CONSTRAINT "capture_events_purchase_id_fkey" FOREIGN KEY ("purchase_id") REFERENCES "public"."purchases"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."clients"
    ADD CONSTRAINT "clients_salesman_id_fkey" FOREIGN KEY ("salesman_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."compensation_rates"
    ADD CONSTRAINT "compensation_rates_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."compensation_rates"
    ADD CONSTRAINT "compensation_rates_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."dies"
    ADD CONSTRAINT "dies_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "public"."clients"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."dispatch_guides"
    ADD CONSTRAINT "dispatch_guides_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "public"."clients"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."dispatch_guides"
    ADD CONSTRAINT "dispatch_guides_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "public"."sales_invoices"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."dispatch_guides"
    ADD CONSTRAINT "dispatch_guides_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."domain_events"
    ADD CONSTRAINT "domain_events_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."domain_events"
    ADD CONSTRAINT "domain_events_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employee_incentives"
    ADD CONSTRAINT "employee_incentives_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employee_incentives"
    ADD CONSTRAINT "employee_incentives_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."employee_incentives"
    ADD CONSTRAINT "employee_incentives_incentive_rule_id_fkey" FOREIGN KEY ("incentive_rule_id") REFERENCES "public"."incentive_rules"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employee_skills"
    ADD CONSTRAINT "employee_skills_assessor_id_fkey" FOREIGN KEY ("assessor_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employee_skills"
    ADD CONSTRAINT "employee_skills_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."employee_skills"
    ADD CONSTRAINT "employee_skills_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "public"."skills"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."employees"
    ADD CONSTRAINT "employees_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employment_contracts"
    ADD CONSTRAINT "employment_contracts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."employment_contracts"
    ADD CONSTRAINT "employment_contracts_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."equipment_investments"
    ADD CONSTRAINT "equipment_investments_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."estimator_calibration_proposals"
    ADD CONSTRAINT "estimator_calibration_proposals_applied_by_fkey" FOREIGN KEY ("applied_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."estimator_calibration_proposals"
    ADD CONSTRAINT "estimator_calibration_proposals_proposed_by_fkey" FOREIGN KEY ("proposed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hr_compliance_access_logs"
    ADD CONSTRAINT "hr_compliance_access_logs_accessed_by_fkey" FOREIGN KEY ("accessed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hr_compliance_access_logs"
    ADD CONSTRAINT "hr_compliance_access_logs_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hr_documents"
    ADD CONSTRAINT "hr_documents_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hr_documents"
    ADD CONSTRAINT "hr_documents_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."hr_sensitive_audit_log"
    ADD CONSTRAINT "hr_sensitive_audit_log_changed_by_fkey" FOREIGN KEY ("changed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."hr_sensitive_audit_log"
    ADD CONSTRAINT "hr_sensitive_audit_log_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."incentive_rules"
    ADD CONSTRAINT "incentive_rules_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."inventory_lots"
    ADD CONSTRAINT "inventory_lots_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."inventory_lots"
    ADD CONSTRAINT "inventory_lots_purchase_id_fkey" FOREIGN KEY ("purchase_id") REFERENCES "public"."purchases"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."inventory_reconciliation_alerts"
    ADD CONSTRAINT "inventory_reconciliation_alerts_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."inventory_reconciliation_alerts"
    ADD CONSTRAINT "inventory_reconciliation_alerts_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."inventory_reservations"
    ADD CONSTRAINT "inventory_reservations_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."inventory_reservations"
    ADD CONSTRAINT "inventory_reservations_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."inventory_stock_transactions"
    ADD CONSTRAINT "inventory_stock_transactions_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."inventory_stock_transactions"
    ADD CONSTRAINT "inventory_stock_transactions_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."inventory_stock_transactions"
    ADD CONSTRAINT "inventory_stock_transactions_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."inventory_stock_transactions"
    ADD CONSTRAINT "inventory_stock_transactions_work_order_id_fkey" FOREIGN KEY ("work_order_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."jobs"
    ADD CONSTRAINT "jobs_assigned_employee_id_fkey" FOREIGN KEY ("assigned_employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."jobs"
    ADD CONSTRAINT "jobs_assigned_machine_id_fkey" FOREIGN KEY ("assigned_machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."jobs"
    ADD CONSTRAINT "jobs_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."leave_balances"
    ADD CONSTRAINT "leave_balances_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."leave_requests"
    ADD CONSTRAINT "leave_requests_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."leave_requests"
    ADD CONSTRAINT "leave_requests_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."leave_requests"
    ADD CONSTRAINT "leave_requests_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_costs"
    ADD CONSTRAINT "machine_costs_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_downtime_logs"
    ADD CONSTRAINT "machine_downtime_logs_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_downtime_logs"
    ADD CONSTRAINT "machine_downtime_logs_work_order_id_fkey" FOREIGN KEY ("work_order_id") REFERENCES "public"."maintenance_work_orders"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_parts"
    ADD CONSTRAINT "machine_parts_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_parts"
    ADD CONSTRAINT "machine_parts_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_parts"
    ADD CONSTRAINT "machine_parts_system_id_fkey" FOREIGN KEY ("system_id") REFERENCES "public"."machine_systems"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."machine_shift_patterns"
    ADD CONSTRAINT "machine_shift_patterns_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_shift_patterns"
    ADD CONSTRAINT "machine_shift_patterns_shift_id_fkey" FOREIGN KEY ("shift_id") REFERENCES "public"."shifts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_skill_requirements"
    ADD CONSTRAINT "machine_skill_requirements_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_skill_requirements"
    ADD CONSTRAINT "machine_skill_requirements_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "public"."skills"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_supply_requirements"
    ADD CONSTRAINT "machine_supply_requirements_inventory_item_id_fkey" FOREIGN KEY ("inventory_item_id") REFERENCES "public"."inventory_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_supply_requirements"
    ADD CONSTRAINT "machine_supply_requirements_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_training_paths"
    ADD CONSTRAINT "machine_training_paths_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_training_paths"
    ADD CONSTRAINT "machine_training_paths_mentor_employee_id_fkey" FOREIGN KEY ("mentor_employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_training_paths"
    ADD CONSTRAINT "machine_training_paths_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "public"."skills"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_training_paths"
    ADD CONSTRAINT "machine_training_paths_training_article_id_fkey" FOREIGN KEY ("training_article_id") REFERENCES "public"."training_articles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_training_progress"
    ADD CONSTRAINT "machine_training_progress_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_training_progress"
    ADD CONSTRAINT "machine_training_progress_path_id_fkey" FOREIGN KEY ("path_id") REFERENCES "public"."machine_training_paths"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_training_progress"
    ADD CONSTRAINT "machine_training_progress_validated_by_fkey" FOREIGN KEY ("validated_by") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."machine_usage_readings"
    ADD CONSTRAINT "machine_usage_readings_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."machine_usage_readings"
    ADD CONSTRAINT "machine_usage_readings_recorded_by_fkey" FOREIGN KEY ("recorded_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_alerts"
    ADD CONSTRAINT "maintenance_alerts_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_checklists"
    ADD CONSTRAINT "maintenance_checklists_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."maintenance_checklists"
    ADD CONSTRAINT "maintenance_checklists_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_logs"
    ADD CONSTRAINT "maintenance_logs_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_logs"
    ADD CONSTRAINT "maintenance_logs_schedule_id_fkey" FOREIGN KEY ("schedule_id") REFERENCES "public"."maintenance_schedules"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_programs"
    ADD CONSTRAINT "maintenance_programs_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_schedules"
    ADD CONSTRAINT "maintenance_schedules_checklist_id_fkey" FOREIGN KEY ("checklist_id") REFERENCES "public"."maintenance_checklists"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_schedules"
    ADD CONSTRAINT "maintenance_schedules_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_schedules"
    ADD CONSTRAINT "maintenance_schedules_system_id_fkey" FOREIGN KEY ("system_id") REFERENCES "public"."machine_systems"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_task_completions"
    ADD CONSTRAINT "maintenance_task_completions_completed_by_fkey" FOREIGN KEY ("completed_by") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."maintenance_task_completions"
    ADD CONSTRAINT "maintenance_task_completions_task_id_fkey" FOREIGN KEY ("task_id") REFERENCES "public"."maintenance_tasks"("id");



ALTER TABLE ONLY "public"."maintenance_task_completions"
    ADD CONSTRAINT "maintenance_task_completions_work_order_id_fkey" FOREIGN KEY ("work_order_id") REFERENCES "public"."maintenance_work_orders"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_tasks"
    ADD CONSTRAINT "maintenance_tasks_checklist_id_fkey" FOREIGN KEY ("checklist_id") REFERENCES "public"."maintenance_checklists"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_assigned_to_fkey" FOREIGN KEY ("assigned_to") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_checklist_id_fkey" FOREIGN KEY ("checklist_id") REFERENCES "public"."maintenance_checklists"("id");



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id");



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id");



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_part_id_fkey" FOREIGN KEY ("part_id") REFERENCES "public"."machine_parts"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_schedule_id_fkey" FOREIGN KEY ("schedule_id") REFERENCES "public"."maintenance_schedules"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."maintenance_work_orders"
    ADD CONSTRAINT "maintenance_work_orders_system_id_fkey" FOREIGN KEY ("system_id") REFERENCES "public"."machine_systems"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_approvals"
    ADD CONSTRAINT "ot_approvals_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_approvals"
    ADD CONSTRAINT "ot_approvals_vb_id_fkey" FOREIGN KEY ("vb_id") REFERENCES "public"."vistos_buenos"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_attachments"
    ADD CONSTRAINT "ot_attachments_draft_id_fkey" FOREIGN KEY ("draft_id") REFERENCES "public"."ot_drafts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_attachments"
    ADD CONSTRAINT "ot_attachments_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_attachments"
    ADD CONSTRAINT "ot_attachments_vb_id_fkey" FOREIGN KEY ("vb_id") REFERENCES "public"."vistos_buenos"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_cost_lines"
    ADD CONSTRAINT "ot_cost_lines_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_cost_lines"
    ADD CONSTRAINT "ot_cost_lines_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_cost_lines"
    ADD CONSTRAINT "ot_cost_lines_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_cost_lines"
    ADD CONSTRAINT "ot_cost_lines_recorded_by_fkey" FOREIGN KEY ("recorded_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_financials"
    ADD CONSTRAINT "ot_financials_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_machine_schedule"
    ADD CONSTRAINT "ot_machine_schedule_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_machine_schedule"
    ADD CONSTRAINT "ot_machine_schedule_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_machine_schedule"
    ADD CONSTRAINT "ot_machine_schedule_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_operations"
    ADD CONSTRAINT "ot_operations_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_requirements"
    ADD CONSTRAINT "ot_requirements_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_requirements"
    ADD CONSTRAINT "ot_requirements_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_requirements"
    ADD CONSTRAINT "ot_requirements_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_requirements"
    ADD CONSTRAINT "ot_requirements_purchase_id_fkey" FOREIGN KEY ("purchase_id") REFERENCES "public"."purchases"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_stage_reports"
    ADD CONSTRAINT "ot_stage_reports_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_stage_reports"
    ADD CONSTRAINT "ot_stage_reports_operator_employee_id_fkey" FOREIGN KEY ("operator_employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ot_stage_reports"
    ADD CONSTRAINT "ot_stage_reports_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_state_transitions"
    ADD CONSTRAINT "ot_state_transitions_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ot_status_history"
    ADD CONSTRAINT "ot_status_history_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_assigned_machine_id_fkey" FOREIGN KEY ("assigned_machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "public"."clients"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_die_id_fkey" FOREIGN KEY ("die_id") REFERENCES "public"."dies"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_salesman_id_fkey" FOREIGN KEY ("salesman_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_template_id_fkey" FOREIGN KEY ("template_id") REFERENCES "public"."ot_templates"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."ots"
    ADD CONSTRAINT "ots_vb_id_fkey" FOREIGN KEY ("vb_id") REFERENCES "public"."vistos_buenos"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."program_task_logs"
    ADD CONSTRAINT "program_task_logs_completed_by_fkey" FOREIGN KEY ("completed_by") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."program_task_logs"
    ADD CONSTRAINT "program_task_logs_program_id_fkey" FOREIGN KEY ("program_id") REFERENCES "public"."maintenance_programs"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."program_task_logs"
    ADD CONSTRAINT "program_task_logs_task_id_fkey" FOREIGN KEY ("task_id") REFERENCES "public"."program_tasks"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."program_tasks"
    ADD CONSTRAINT "program_tasks_program_id_fkey" FOREIGN KEY ("program_id") REFERENCES "public"."maintenance_programs"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."purchase_invoices"
    ADD CONSTRAINT "purchase_invoices_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."purchase_invoices"
    ADD CONSTRAINT "purchase_invoices_purchase_id_fkey" FOREIGN KEY ("purchase_id") REFERENCES "public"."purchases"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."purchase_items"
    ADD CONSTRAINT "purchase_items_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."purchase_items"
    ADD CONSTRAINT "purchase_items_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."purchase_items"
    ADD CONSTRAINT "purchase_items_machine_part_id_fkey" FOREIGN KEY ("machine_part_id") REFERENCES "public"."machine_parts"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."purchase_items"
    ADD CONSTRAINT "purchase_items_purchase_id_fkey" FOREIGN KEY ("purchase_id") REFERENCES "public"."purchases"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."purchases"
    ADD CONSTRAINT "purchases_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."purchases"
    ADD CONSTRAINT "purchases_supplier_override_by_fkey" FOREIGN KEY ("supplier_override_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."roster_workers"
    ADD CONSTRAINT "roster_workers_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."roster_workers"
    ADD CONSTRAINT "roster_workers_roster_id_fkey" FOREIGN KEY ("roster_id") REFERENCES "public"."rosters"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rosters"
    ADD CONSTRAINT "rosters_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."rotation_members"
    ADD CONSTRAINT "rotation_members_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rotation_members"
    ADD CONSTRAINT "rotation_members_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rotation_members"
    ADD CONSTRAINT "rotation_members_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "public"."rotation_teams"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rotation_skips"
    ADD CONSTRAINT "rotation_skips_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rotation_skips"
    ADD CONSTRAINT "rotation_skips_rotation_id_fkey" FOREIGN KEY ("rotation_id") REFERENCES "public"."shift_rotations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rotation_teams"
    ADD CONSTRAINT "rotation_teams_rotation_id_fkey" FOREIGN KEY ("rotation_id") REFERENCES "public"."shift_rotations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."sales_invoices"
    ADD CONSTRAINT "sales_invoices_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "public"."clients"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."sales_invoices"
    ADD CONSTRAINT "sales_invoices_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."shift_rotations"
    ADD CONSTRAINT "shift_rotations_saturday_shift_id_fkey" FOREIGN KEY ("saturday_shift_id") REFERENCES "public"."shifts"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."skill_dependencies"
    ADD CONSTRAINT "skill_dependencies_not_self" FOREIGN KEY ("required_skill_id") REFERENCES "public"."skills"("id");



ALTER TABLE ONLY "public"."skill_dependencies"
    ADD CONSTRAINT "skill_dependencies_required_skill_id_fkey" FOREIGN KEY ("required_skill_id") REFERENCES "public"."skills"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."skill_dependencies"
    ADD CONSTRAINT "skill_dependencies_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "public"."skills"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."skill_proficiency_levels"
    ADD CONSTRAINT "skill_proficiency_levels_skill_id_fkey" FOREIGN KEY ("skill_id") REFERENCES "public"."skills"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."skills"
    ADD CONSTRAINT "skills_parent_skill_id_fkey" FOREIGN KEY ("parent_skill_id") REFERENCES "public"."skills"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."supplier_profiles"
    ADD CONSTRAINT "supplier_profiles_status_updated_by_fkey" FOREIGN KEY ("status_updated_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."task_logs"
    ADD CONSTRAINT "task_logs_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."task_logs"
    ADD CONSTRAINT "task_logs_job_id_fkey" FOREIGN KEY ("job_id") REFERENCES "public"."jobs"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."vistos_buenos"
    ADD CONSTRAINT "vistos_buenos_client_id_fkey" FOREIGN KEY ("client_id") REFERENCES "public"."clients"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."vistos_buenos"
    ADD CONSTRAINT "vistos_buenos_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."vistos_buenos"
    ADD CONSTRAINT "vistos_buenos_press_id_fkey" FOREIGN KEY ("press_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."vistos_buenos"
    ADD CONSTRAINT "vistos_buenos_salesman_id_fkey" FOREIGN KEY ("salesman_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."week_plan_snapshot_lines"
    ADD CONSTRAINT "week_plan_snapshot_lines_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."week_plan_snapshot_lines"
    ADD CONSTRAINT "week_plan_snapshot_lines_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."week_plan_snapshot_lines"
    ADD CONSTRAINT "week_plan_snapshot_lines_slot_id_fkey" FOREIGN KEY ("slot_id") REFERENCES "public"."ot_machine_schedule"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."week_plan_snapshot_lines"
    ADD CONSTRAINT "week_plan_snapshot_lines_snapshot_id_fkey" FOREIGN KEY ("snapshot_id") REFERENCES "public"."week_plan_snapshots"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."week_plan_snapshots"
    ADD CONSTRAINT "week_plan_snapshots_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."week_plan_snapshots"
    ADD CONSTRAINT "week_plan_snapshots_published_by_fkey" FOREIGN KEY ("published_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_production_logs"
    ADD CONSTRAINT "whatsapp_production_logs_operator_employee_id_fkey" FOREIGN KEY ("operator_employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_production_logs"
    ADD CONSTRAINT "whatsapp_production_logs_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_production_logs"
    ADD CONSTRAINT "whatsapp_production_logs_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_production_logs"
    ADD CONSTRAINT "whatsapp_production_logs_start_log_id_fkey" FOREIGN KEY ("start_log_id") REFERENCES "public"."whatsapp_production_logs"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_inventory_tx_id_fkey" FOREIGN KEY ("inventory_tx_id") REFERENCES "public"."inventory_stock_transactions"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."inventory_items"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_lot_id_fkey" FOREIGN KEY ("lot_id") REFERENCES "public"."inventory_lots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_operator_employee_id_fkey" FOREIGN KEY ("operator_employee_id") REFERENCES "public"."employees"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."whatsapp_warehouse_logs"
    ADD CONSTRAINT "whatsapp_warehouse_logs_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_employee_id_fkey" FOREIGN KEY ("employee_id") REFERENCES "public"."employees"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_machine_id_fkey" FOREIGN KEY ("machine_id") REFERENCES "public"."machines"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_ot_id_fkey" FOREIGN KEY ("ot_id") REFERENCES "public"."ots"("id") ON DELETE SET NULL;



COMMENT ON CONSTRAINT "worker_assignments_ot_id_fkey" ON "public"."worker_assignments" IS 'Points at ots(id). Was mistakenly created against the legacy rosters table, which silently forced every assignment ot_id to NULL and broke labour attribution (2026-07 audit).';



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_rotation_id_fkey" FOREIGN KEY ("rotation_id") REFERENCES "public"."shift_rotations"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."worker_assignments"
    ADD CONSTRAINT "worker_assignments_shift_id_fkey" FOREIGN KEY ("shift_id") REFERENCES "public"."shifts"("id") ON DELETE CASCADE;



CREATE POLICY "Admins and HR managers can manage HR documents" ON "public"."hr_documents" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage compensation rates" ON "public"."compensation_rates" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage contracts" ON "public"."employment_contracts" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage employee incentives" ON "public"."employee_incentives" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage incentive rules" ON "public"."incentive_rules" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage leave balances" ON "public"."leave_balances" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage leave policies" ON "public"."leave_policies" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage leave requests" ON "public"."leave_requests" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can manage retention policies" ON "public"."hr_data_retention_policies" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can view HR compliance access logs" ON "public"."hr_compliance_access_logs" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can view HR sensitive audit log" ON "public"."hr_sensitive_audit_log" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and HR managers can view retention policies" ON "public"."hr_data_retention_policies" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text")));



CREATE POLICY "Admins and supervisors can delete machines" ON "public"."machines" FOR DELETE TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Admins and supervisors can insert machines" ON "public"."machines" FOR INSERT TO "authenticated" WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Admins and supervisors can manage tasks" ON "public"."maintenance_tasks" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Admins can manage cost models" ON "public"."scheduling_cost_models" USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



CREATE POLICY "Admins can manage shifts" ON "public"."shifts" USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



CREATE POLICY "Admins manage app settings" ON "public"."app_settings" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "All authenticated users can manage checklists" ON "public"."maintenance_checklists" TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view completions" ON "public"."maintenance_task_completions" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view machine downtime logs" ON "public"."machine_downtime_logs" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view maintenance alerts" ON "public"."maintenance_alerts" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view maintenance logs" ON "public"."maintenance_logs" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view maintenance schedules" ON "public"."maintenance_schedules" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view roster workers" ON "public"."roster_workers" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view rosters" ON "public"."rosters" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "All authenticated users can view work orders" ON "public"."maintenance_work_orders" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Allow authenticated users to read inventory" ON "public"."inventory" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Allow authenticated users to read purchases" ON "public"."purchases" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view VBs" ON "public"."vistos_buenos" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view app settings" ON "public"."app_settings" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view calibration proposals" ON "public"."estimator_calibration_proposals" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view captures" ON "public"."capture_events" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view facturas compra" ON "public"."purchase_invoices" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view facturas venta" ON "public"."sales_invoices" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view guias" ON "public"."dispatch_guides" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view supplier categories" ON "public"."supplier_categories" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated can view supplier profiles" ON "public"."supplier_profiles" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view OT operations" ON "public"."ot_operations" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view WA logs" ON "public"."whatsapp_production_logs" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view WH logs" ON "public"."whatsapp_warehouse_logs" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view checklists" ON "public"."maintenance_checklists" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Authenticated users can view clients" ON "public"."clients" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view employee skills" ON "public"."employee_skills" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view employees" ON "public"."employees" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view inventory items" ON "public"."inventory_items" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view inventory lots" ON "public"."inventory_lots" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view inventory transactions" ON "public"."inventory_stock_transactions" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view jobs" ON "public"."jobs" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Authenticated users can view machines" ON "public"."machines" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Authenticated users can view schedule" ON "public"."ot_machine_schedule" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view skills" ON "public"."skills" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view tasks" ON "public"."maintenance_tasks" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Authenticated users can view week plan snapshot lines" ON "public"."week_plan_snapshot_lines" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Authenticated users can view week plan snapshots" ON "public"."week_plan_snapshots" FOR SELECT USING (("auth"."uid"() IS NOT NULL));



CREATE POLICY "Managers and admins can manage OT financials" ON "public"."ot_financials" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage equipment investments" ON "public"."equipment_investments" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage machine costs" ON "public"."machine_costs" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage machine downtime logs" ON "public"."machine_downtime_logs" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage maintenance alerts" ON "public"."maintenance_alerts" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage maintenance logs" ON "public"."maintenance_logs" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage maintenance schedules" ON "public"."maintenance_schedules" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can manage skills" ON "public"."skills" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can view OT financials" ON "public"."ot_financials" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can view equipment investments" ON "public"."equipment_investments" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and admins can view machine costs" ON "public"."machine_costs" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Managers and supervisors can manage week plan snapshot lines" ON "public"."week_plan_snapshot_lines" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Managers and supervisors can manage week plan snapshots" ON "public"."week_plan_snapshots" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Managers can manage inventory items" ON "public"."inventory_items" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Managers can manage inventory lots" ON "public"."inventory_lots" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Managers can manage inventory transactions" ON "public"."inventory_stock_transactions" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage VBs" ON "public"."vistos_buenos" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage calibration proposals" ON "public"."estimator_calibration_proposals" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage captures" ON "public"."capture_events" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage facturas compra" ON "public"."purchase_invoices" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage facturas venta" ON "public"."sales_invoices" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage guias" ON "public"."dispatch_guides" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage supplier categories" ON "public"."supplier_categories" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Ops roles manage supplier profiles" ON "public"."supplier_profiles" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "Supervisors HR managers and admins can view leave policies" ON "public"."leave_policies" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role_name"("auth"."uid"(), 'hr_manager'::"text") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors and admins can create work orders" ON "public"."maintenance_work_orders" FOR INSERT TO "authenticated" WITH CHECK (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors and admins can manage employees" ON "public"."employees" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors and admins can manage schedule" ON "public"."ot_machine_schedule" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors and admins can view all task logs" ON "public"."task_logs" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors can insert jobs" ON "public"."jobs" FOR INSERT TO "authenticated" WITH CHECK ("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"));



CREATE POLICY "Supervisors can insert task logs" ON "public"."task_logs" FOR INSERT TO "authenticated" WITH CHECK (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors can manage OT operations" ON "public"."ot_operations" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors can manage OTs" ON "public"."ots" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors can manage WA logs" ON "public"."whatsapp_production_logs" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors can manage WH logs" ON "public"."whatsapp_warehouse_logs" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors can manage clients" ON "public"."clients" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors can manage roster workers" ON "public"."roster_workers" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors can manage rosters" ON "public"."rosters" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors can manage worker assignments" ON "public"."worker_assignments" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors can update jobs" ON "public"."jobs" FOR UPDATE TO "authenticated" USING ("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"));



CREATE POLICY "Supervisors can update machines" ON "public"."machines" FOR UPDATE TO "authenticated" USING ("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"));



CREATE POLICY "Supervisors can view HR documents in their department" ON "public"."hr_documents" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors can view compensation rates in their department" ON "public"."compensation_rates" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors can view contracts in their department" ON "public"."employment_contracts" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors can view employee incentives in their department" ON "public"."employee_incentives" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors can view incentive rules" ON "public"."incentive_rules" FOR SELECT USING ("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"));



CREATE POLICY "Supervisors can view leave balances in their department" ON "public"."leave_balances" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors can view leave requests in their department" ON "public"."leave_requests" FOR SELECT USING ("public"."can_supervisor_view_employee"("auth"."uid"(), "employee_id"));



CREATE POLICY "Supervisors manage cost lines" ON "public"."ot_cost_lines" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Supervisors managers and admins can manage employee skills" ON "public"."employee_skills" USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Supervisors, admins, and assigned technicians can update work o" ON "public"."maintenance_work_orders" FOR UPDATE TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'technician'::"public"."app_role")));



CREATE POLICY "Supervisors, managers, and admins can view OTs" ON "public"."ots" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "Sólo manager o admin escriben finanzas de OT" ON "public"."ot_financials" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Technicians can insert completions" ON "public"."maintenance_task_completions" FOR INSERT TO "authenticated" WITH CHECK (("public"."has_role"("auth"."uid"(), 'technician'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Technicians can update completions" ON "public"."maintenance_task_completions" FOR UPDATE TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'technician'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "Users can view their own roles" ON "public"."user_roles" FOR SELECT TO "authenticated" USING (("auth"."uid"() = "user_id"));



CREATE POLICY "Usuarios con sesión ven las asignaciones" ON "public"."worker_assignments" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."app_settings" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."bulk_operation_jobs" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "bulk_operation_jobs_insert_ops" ON "public"."bulk_operation_jobs" FOR INSERT WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "bulk_operation_jobs_read_own_or_admin" ON "public"."bulk_operation_jobs" FOR SELECT USING ((("auth"."uid"() = "requested_by") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "bulk_operation_jobs_update_admin" ON "public"."bulk_operation_jobs" FOR UPDATE USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")) WITH CHECK ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



ALTER TABLE "public"."capture_events" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."certification_requirements" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."clients" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."compensation_rates" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."cost_catalog" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "cost_catalog_gestion" ON "public"."cost_catalog" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



ALTER TABLE "public"."cost_variance_snapshots" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "cost_variance_snapshots_select_management" ON "public"."cost_variance_snapshots" FOR SELECT TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



ALTER TABLE "public"."dies" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."dispatch_guides" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."domain_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "domain_events_select_management" ON "public"."domain_events" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."employee_incentives" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."employee_skills" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."employees" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."employment_contracts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."equipment_investments" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."estimator_calibration_proposals" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hr_compliance_access_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hr_data_retention_policies" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hr_documents" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."hr_sensitive_audit_log" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."incentive_rules" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."integration_connectors" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "integration_connectors_read_ops" ON "public"."integration_connectors" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "integration_connectors_write_admin" ON "public"."integration_connectors" USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")) WITH CHECK ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



ALTER TABLE "public"."inventory" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "inventory_gestion" ON "public"."inventory" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



ALTER TABLE "public"."inventory_items" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."inventory_lots" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."inventory_reconciliation_alerts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "inventory_reconciliation_alerts_select" ON "public"."inventory_reconciliation_alerts" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."inventory_reservations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."inventory_stock_transactions" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."jobs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."leave_balances" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."leave_policies" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."leave_requests" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "lectura autenticada" ON "public"."machine_parts" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "lectura autenticada" ON "public"."machine_systems" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "lectura autenticada" ON "public"."machine_training_paths" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "lectura autenticada" ON "public"."machine_training_progress" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "lectura autenticada" ON "public"."machine_usage_readings" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."machine_costs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_downtime_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_parts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_shift_patterns" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_skill_requirements" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "machine_skill_requirements_manage" ON "public"."machine_skill_requirements" USING (("auth"."role"() = 'authenticated'::"text")) WITH CHECK (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "machine_skill_requirements_select" ON "public"."machine_skill_requirements" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "machine_supply_all" ON "public"."machine_supply_requirements" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



ALTER TABLE "public"."machine_supply_requirements" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "machine_supply_select" ON "public"."machine_supply_requirements" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."machine_systems" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_training_paths" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_training_progress" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machine_usage_readings" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."machines" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_alerts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_checklists" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_programs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_schedules" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_task_completions" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_tasks" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."maintenance_work_orders" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."movement_types" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "movement_types_select_authenticated" ON "public"."movement_types" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."notifications" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notifications_insert_admin" ON "public"."notifications" FOR INSERT WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "notifications_select_own" ON "public"."notifications" FOR SELECT USING (("auth"."uid"() = "user_id"));



CREATE POLICY "notifications_update_own" ON "public"."notifications" FOR UPDATE USING (("auth"."uid"() = "user_id")) WITH CHECK (("auth"."uid"() = "user_id"));



ALTER TABLE "public"."ot_approvals" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_attachments" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_cost_lines" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_drafts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_financials" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_machine_schedule" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_operations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_requirements" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ot_role_transitions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ot_role_transitions_select_authenticated" ON "public"."ot_role_transitions" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."ot_stage_reports" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ot_stage_reports_select_taller" ON "public"."ot_stage_reports" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'technician'::"public"."app_role")));



ALTER TABLE "public"."ot_state_transitions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ot_state_transitions_insert_ops" ON "public"."ot_state_transitions" FOR INSERT WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



CREATE POLICY "ot_state_transitions_read_ops" ON "public"."ot_state_transitions" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



ALTER TABLE "public"."ot_status_history" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ot_status_history_select_approvers" ON "public"."ot_status_history" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



ALTER TABLE "public"."ot_templates" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."ots" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."permission_templates" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "permission_templates_read_ops" ON "public"."permission_templates" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role")));



CREATE POLICY "permission_templates_write_admin_hr" ON "public"."permission_templates" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role")));



CREATE POLICY "proficiency_levels_manage_hr" ON "public"."skill_proficiency_levels" USING (("auth"."role"() = 'authenticated'::"text")) WITH CHECK (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "proficiency_levels_select" ON "public"."skill_proficiency_levels" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



ALTER TABLE "public"."program_task_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."program_tasks" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "programs_all" ON "public"."maintenance_programs" TO "authenticated" USING (true);



CREATE POLICY "programs_select" ON "public"."maintenance_programs" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "ptasks_all" ON "public"."program_tasks" TO "authenticated" USING (true);



CREATE POLICY "ptasks_select" ON "public"."program_tasks" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "ptlogs_all" ON "public"."program_task_logs" TO "authenticated" USING (true);



ALTER TABLE "public"."purchase_invoices" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."purchase_items" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."purchases" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "purchases_gestion" ON "public"."purchases" TO "authenticated" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role")));



ALTER TABLE "public"."reporting_exports" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "reporting_exports_insert_ops" ON "public"."reporting_exports" FOR INSERT WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "reporting_exports_read_own_or_admin" ON "public"."reporting_exports" FOR SELECT USING ((("auth"."uid"() = "requested_by") OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")));



CREATE POLICY "reporting_exports_update_admin" ON "public"."reporting_exports" FOR UPDATE USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")) WITH CHECK ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



ALTER TABLE "public"."reporting_snapshots" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "reporting_snapshots_read_ops" ON "public"."reporting_snapshots" FOR SELECT USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'supervisor'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role")));



CREATE POLICY "reporting_snapshots_write_admin" ON "public"."reporting_snapshots" USING ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role")) WITH CHECK ("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role"));



ALTER TABLE "public"."roster_workers" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rosters" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rotation_members" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rotation_skips" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rotation_teams" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."sales_invoices" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."saved_searches" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "saved_searches_delete_own" ON "public"."saved_searches" FOR DELETE USING (("auth"."uid"() = "user_id"));



CREATE POLICY "saved_searches_insert_own" ON "public"."saved_searches" FOR INSERT WITH CHECK (("auth"."uid"() = "user_id"));



CREATE POLICY "saved_searches_select_own" ON "public"."saved_searches" FOR SELECT USING (("auth"."uid"() = "user_id"));



CREATE POLICY "saved_searches_update_own" ON "public"."saved_searches" FOR UPDATE USING (("auth"."uid"() = "user_id")) WITH CHECK (("auth"."uid"() = "user_id"));



ALTER TABLE "public"."scheduling_cost_models" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."shift_rotations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."shifts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."skill_dependencies" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "skill_dependencies_manage_hr" ON "public"."skill_dependencies" USING (("auth"."role"() = 'authenticated'::"text")) WITH CHECK (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "skill_dependencies_select" ON "public"."skill_dependencies" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



ALTER TABLE "public"."skill_proficiency_levels" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."skills" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "skills_manage_hr" ON "public"."skills" USING ((("auth"."role"() = 'authenticated'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."employees" "e"
  WHERE (("e"."user_id" = "auth"."uid"()) AND ("e"."id" IN ( SELECT "employees"."id"
           FROM "public"."employees"
          WHERE ("employees"."user_id" = "auth"."uid"())))))))) WITH CHECK (true);



CREATE POLICY "skills_select_authenticated" ON "public"."skills" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



ALTER TABLE "public"."supplier_categories" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."supplier_profiles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."task_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."training_articles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "training_articles_read_published_or_ops" ON "public"."training_articles" FOR SELECT USING ((("is_published" = true) OR "public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role")));



CREATE POLICY "training_articles_write_ops" ON "public"."training_articles" USING (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role"))) WITH CHECK (("public"."has_role"("auth"."uid"(), 'admin'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'manager'::"public"."app_role") OR "public"."has_role"("auth"."uid"(), 'hr_manager'::"public"."app_role")));



ALTER TABLE "public"."user_roles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."users" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."vistos_buenos" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."week_plan_snapshot_lines" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."week_plan_snapshots" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."whatsapp_inbound_claims" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."whatsapp_outbound_log" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "whatsapp_outbound_log_select_management" ON "public"."whatsapp_outbound_log" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."whatsapp_production_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."whatsapp_warehouse_logs" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."worker_assignments" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";






ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."compensation_rates";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."employee_incentives";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."employees";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."employment_contracts";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."hr_documents";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."leave_requests";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."machines";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."ot_cost_lines";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."ot_machine_schedule";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."ot_stage_reports";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."ots";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."shifts";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."worker_assignments";






GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey16_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey16_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey16_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey16_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey16_out"("public"."gbtreekey16") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey16_out"("public"."gbtreekey16") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey16_out"("public"."gbtreekey16") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey16_out"("public"."gbtreekey16") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey2_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey2_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey2_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey2_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey2_out"("public"."gbtreekey2") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey2_out"("public"."gbtreekey2") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey2_out"("public"."gbtreekey2") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey2_out"("public"."gbtreekey2") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey32_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey32_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey32_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey32_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey32_out"("public"."gbtreekey32") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey32_out"("public"."gbtreekey32") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey32_out"("public"."gbtreekey32") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey32_out"("public"."gbtreekey32") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey4_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey4_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey4_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey4_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey4_out"("public"."gbtreekey4") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey4_out"("public"."gbtreekey4") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey4_out"("public"."gbtreekey4") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey4_out"("public"."gbtreekey4") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey8_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey8_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey8_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey8_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey8_out"("public"."gbtreekey8") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey8_out"("public"."gbtreekey8") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey8_out"("public"."gbtreekey8") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey8_out"("public"."gbtreekey8") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey_var_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbtreekey_var_out"("public"."gbtreekey_var") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_out"("public"."gbtreekey_var") TO "anon";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_out"("public"."gbtreekey_var") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbtreekey_var_out"("public"."gbtreekey_var") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_in"("cstring") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_in"("cstring") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_in"("cstring") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_in"("cstring") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_out"("public"."gtrgm") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_out"("public"."gtrgm") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_out"("public"."gtrgm") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_out"("public"."gtrgm") TO "service_role";











































































































































































REVOKE ALL ON FUNCTION "public"."accrue_leave_balances"("target_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."accrue_leave_balances"("target_date" "date") TO "service_role";



GRANT ALL ON FUNCTION "public"."actual_cost_only_when_consumed"() TO "anon";
GRANT ALL ON FUNCTION "public"."actual_cost_only_when_consumed"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."actual_cost_only_when_consumed"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."apply_capture_event"("p_event_id" "uuid", "p_actor" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."apply_capture_event"("p_event_id" "uuid", "p_actor" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."apply_leave_request_balance"() TO "anon";
GRANT ALL ON FUNCTION "public"."apply_leave_request_balance"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."apply_leave_request_balance"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."calculate_monthly_payroll"("p_year" integer, "p_month" integer, "p_employee_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calculate_monthly_payroll"("p_year" integer, "p_month" integer, "p_employee_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."calculate_payroll_for_assignment"("p_employee_id" "uuid", "p_assignment_date" "date", "p_regular_hours" numeric, "p_overtime_50_hours" numeric, "p_overtime_100_hours" numeric, "p_night_hours" numeric, "p_weekend_hours" numeric) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calculate_payroll_for_assignment"("p_employee_id" "uuid", "p_assignment_date" "date", "p_regular_hours" numeric, "p_overtime_50_hours" numeric, "p_overtime_100_hours" numeric, "p_night_hours" numeric, "p_weekend_hours" numeric) TO "service_role";



REVOKE ALL ON FUNCTION "public"."calculate_payroll_for_period"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."calculate_payroll_for_period"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date") TO "service_role";



GRANT ALL ON FUNCTION "public"."can_supervisor_view_employee"("p_user_id" "uuid", "p_employee_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."can_supervisor_view_employee"("p_user_id" "uuid", "p_employee_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_supervisor_view_employee"("p_user_id" "uuid", "p_employee_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."cash_dist"("money", "money") TO "postgres";
GRANT ALL ON FUNCTION "public"."cash_dist"("money", "money") TO "anon";
GRANT ALL ON FUNCTION "public"."cash_dist"("money", "money") TO "authenticated";
GRANT ALL ON FUNCTION "public"."cash_dist"("money", "money") TO "service_role";



REVOKE ALL ON FUNCTION "public"."catalogo_para_auditoria"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."catalogo_para_auditoria"() TO "service_role";



GRANT ALL ON TABLE "public"."cost_variance_snapshots" TO "anon";
GRANT ALL ON TABLE "public"."cost_variance_snapshots" TO "authenticated";
GRANT ALL ON TABLE "public"."cost_variance_snapshots" TO "service_role";



REVOKE ALL ON FUNCTION "public"."compute_cost_variance_snapshot"("p_start" "date", "p_end" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."compute_cost_variance_snapshot"("p_start" "date", "p_end" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."consumir_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid", "p_stage" "text", "p_override_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."consumir_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid", "p_stage" "text", "p_override_reason" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."convert_vb_to_ot"("p_vb_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."convert_vb_to_ot"("p_vb_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."cost_ot_material_movement"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cost_ot_material_movement"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."cron_status"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cron_status"() TO "service_role";



GRANT ALL ON FUNCTION "public"."date_dist"("date", "date") TO "postgres";
GRANT ALL ON FUNCTION "public"."date_dist"("date", "date") TO "anon";
GRANT ALL ON FUNCTION "public"."date_dist"("date", "date") TO "authenticated";
GRANT ALL ON FUNCTION "public"."date_dist"("date", "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."devolver_salida_papel"("p_tx_ids" "uuid"[], "p_by" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."devolver_salida_papel"("p_tx_ids" "uuid"[], "p_by" "uuid") TO "service_role";



GRANT ALL ON TABLE "public"."purchases" TO "anon";
GRANT ALL ON TABLE "public"."purchases" TO "authenticated";
GRANT ALL ON TABLE "public"."purchases" TO "service_role";



REVOKE ALL ON FUNCTION "public"."emitir_oc"("p_purchase_id" "uuid", "p_issued_by" "uuid", "p_supplier_override_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."emitir_oc"("p_purchase_id" "uuid", "p_issued_by" "uuid", "p_supplier_override_reason" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."emitir_papel"("p_ot_id" "uuid", "p_lines" "jsonb", "p_by" "uuid", "p_stage" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."emitir_papel"("p_ot_id" "uuid", "p_lines" "jsonb", "p_by" "uuid", "p_stage" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."enforce_hr_data_retention"("p_dry_run" boolean, "p_reference_time" timestamp with time zone) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."enforce_hr_data_retention"("p_dry_run" boolean, "p_reference_time" timestamp with time zone) TO "service_role";



REVOKE ALL ON FUNCTION "public"."ensure_leave_balances_for_employee"("p_employee_id" "uuid", "p_year" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."ensure_leave_balances_for_employee"("p_employee_id" "uuid", "p_year" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."estimate_ot_hours"("p_ot_id" "uuid", "p_machine_type" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."estimate_ot_hours"("p_ot_id" "uuid", "p_machine_type" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."float4_dist"(real, real) TO "postgres";
GRANT ALL ON FUNCTION "public"."float4_dist"(real, real) TO "anon";
GRANT ALL ON FUNCTION "public"."float4_dist"(real, real) TO "authenticated";
GRANT ALL ON FUNCTION "public"."float4_dist"(real, real) TO "service_role";



GRANT ALL ON FUNCTION "public"."float8_dist"(double precision, double precision) TO "postgres";
GRANT ALL ON FUNCTION "public"."float8_dist"(double precision, double precision) TO "anon";
GRANT ALL ON FUNCTION "public"."float8_dist"(double precision, double precision) TO "authenticated";
GRANT ALL ON FUNCTION "public"."float8_dist"(double precision, double precision) TO "service_role";



GRANT ALL ON FUNCTION "public"."fragment_inherits_route"() TO "anon";
GRANT ALL ON FUNCTION "public"."fragment_inherits_route"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."fragment_inherits_route"() TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_consistent"("internal", bit, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_consistent"("internal", bit, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_consistent"("internal", bit, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_consistent"("internal", bit, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bit_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bit_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bit_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bit_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_consistent"("internal", boolean, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_consistent"("internal", boolean, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_consistent"("internal", boolean, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_consistent"("internal", boolean, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_same"("public"."gbtreekey2", "public"."gbtreekey2", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_same"("public"."gbtreekey2", "public"."gbtreekey2", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_same"("public"."gbtreekey2", "public"."gbtreekey2", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_same"("public"."gbtreekey2", "public"."gbtreekey2", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bool_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bool_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bool_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bool_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bpchar_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bpchar_consistent"("internal", character, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_consistent"("internal", character, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_consistent"("internal", character, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bpchar_consistent"("internal", character, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_consistent"("internal", "bytea", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_consistent"("internal", "bytea", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_consistent"("internal", "bytea", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_consistent"("internal", "bytea", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_bytea_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_bytea_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_bytea_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_bytea_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_consistent"("internal", "money", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_consistent"("internal", "money", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_consistent"("internal", "money", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_consistent"("internal", "money", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_distance"("internal", "money", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_distance"("internal", "money", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_distance"("internal", "money", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_distance"("internal", "money", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_cash_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_cash_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_cash_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_cash_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_consistent"("internal", "date", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_consistent"("internal", "date", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_consistent"("internal", "date", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_consistent"("internal", "date", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_distance"("internal", "date", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_distance"("internal", "date", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_distance"("internal", "date", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_distance"("internal", "date", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_date_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_date_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_date_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_date_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_decompress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_decompress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_decompress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_decompress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_consistent"("internal", "anyenum", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_consistent"("internal", "anyenum", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_consistent"("internal", "anyenum", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_consistent"("internal", "anyenum", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_enum_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_enum_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_enum_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_enum_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_consistent"("internal", real, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_consistent"("internal", real, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_consistent"("internal", real, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_consistent"("internal", real, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_distance"("internal", real, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_distance"("internal", real, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_distance"("internal", real, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_distance"("internal", real, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float4_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float4_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float4_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float4_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_consistent"("internal", double precision, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_consistent"("internal", double precision, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_consistent"("internal", double precision, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_consistent"("internal", double precision, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_distance"("internal", double precision, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_distance"("internal", double precision, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_distance"("internal", double precision, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_distance"("internal", double precision, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_float8_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_float8_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_float8_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_float8_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_consistent"("internal", "inet", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_consistent"("internal", "inet", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_consistent"("internal", "inet", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_consistent"("internal", "inet", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_inet_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_inet_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_inet_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_inet_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_consistent"("internal", smallint, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_consistent"("internal", smallint, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_consistent"("internal", smallint, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_consistent"("internal", smallint, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_distance"("internal", smallint, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_distance"("internal", smallint, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_distance"("internal", smallint, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_distance"("internal", smallint, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_same"("public"."gbtreekey4", "public"."gbtreekey4", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_same"("public"."gbtreekey4", "public"."gbtreekey4", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_same"("public"."gbtreekey4", "public"."gbtreekey4", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_same"("public"."gbtreekey4", "public"."gbtreekey4", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int2_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int2_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int2_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int2_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_consistent"("internal", integer, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_consistent"("internal", integer, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_consistent"("internal", integer, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_consistent"("internal", integer, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_distance"("internal", integer, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_distance"("internal", integer, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_distance"("internal", integer, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_distance"("internal", integer, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int4_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int4_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int4_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int4_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_consistent"("internal", bigint, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_consistent"("internal", bigint, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_consistent"("internal", bigint, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_consistent"("internal", bigint, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_distance"("internal", bigint, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_distance"("internal", bigint, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_distance"("internal", bigint, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_distance"("internal", bigint, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_int8_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_int8_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_int8_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_int8_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_consistent"("internal", interval, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_consistent"("internal", interval, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_consistent"("internal", interval, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_consistent"("internal", interval, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_decompress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_decompress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_decompress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_decompress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_distance"("internal", interval, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_distance"("internal", interval, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_distance"("internal", interval, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_distance"("internal", interval, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_intv_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_intv_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_intv_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_intv_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_consistent"("internal", "macaddr8", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_consistent"("internal", "macaddr8", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_consistent"("internal", "macaddr8", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_consistent"("internal", "macaddr8", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad8_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad8_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad8_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad8_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_consistent"("internal", "macaddr", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_consistent"("internal", "macaddr", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_consistent"("internal", "macaddr", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_consistent"("internal", "macaddr", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_macad_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_macad_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_macad_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_macad_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_consistent"("internal", numeric, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_consistent"("internal", numeric, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_consistent"("internal", numeric, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_consistent"("internal", numeric, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_numeric_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_numeric_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_numeric_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_numeric_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_consistent"("internal", "oid", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_consistent"("internal", "oid", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_consistent"("internal", "oid", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_consistent"("internal", "oid", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_distance"("internal", "oid", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_distance"("internal", "oid", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_distance"("internal", "oid", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_distance"("internal", "oid", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_same"("public"."gbtreekey8", "public"."gbtreekey8", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_oid_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_oid_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_oid_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_oid_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_consistent"("internal", "text", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_consistent"("internal", "text", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_consistent"("internal", "text", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_consistent"("internal", "text", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_same"("public"."gbtreekey_var", "public"."gbtreekey_var", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_text_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_text_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_text_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_text_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_consistent"("internal", time without time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_consistent"("internal", time without time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_consistent"("internal", time without time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_consistent"("internal", time without time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_distance"("internal", time without time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_distance"("internal", time without time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_distance"("internal", time without time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_distance"("internal", time without time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_time_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_time_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_time_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_time_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_timetz_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_timetz_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_timetz_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_timetz_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_timetz_consistent"("internal", time with time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_timetz_consistent"("internal", time with time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_timetz_consistent"("internal", time with time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_timetz_consistent"("internal", time with time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_consistent"("internal", timestamp without time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_consistent"("internal", timestamp without time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_consistent"("internal", timestamp without time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_consistent"("internal", timestamp without time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_distance"("internal", timestamp without time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_distance"("internal", timestamp without time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_distance"("internal", timestamp without time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_distance"("internal", timestamp without time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_same"("public"."gbtreekey16", "public"."gbtreekey16", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_ts_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_ts_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_ts_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_ts_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_tstz_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_tstz_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_tstz_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_tstz_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_tstz_consistent"("internal", timestamp with time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_tstz_consistent"("internal", timestamp with time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_tstz_consistent"("internal", timestamp with time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_tstz_consistent"("internal", timestamp with time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_tstz_distance"("internal", timestamp with time zone, smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_tstz_distance"("internal", timestamp with time zone, smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_tstz_distance"("internal", timestamp with time zone, smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_tstz_distance"("internal", timestamp with time zone, smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_consistent"("internal", "uuid", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_consistent"("internal", "uuid", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_consistent"("internal", "uuid", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_consistent"("internal", "uuid", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_fetch"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_same"("public"."gbtreekey32", "public"."gbtreekey32", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_uuid_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_uuid_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_uuid_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_uuid_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_var_decompress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_var_decompress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_var_decompress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_var_decompress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gbt_var_fetch"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gbt_var_fetch"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gbt_var_fetch"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gbt_var_fetch"("internal") TO "service_role";



REVOKE ALL ON FUNCTION "public"."generar_numero_lote"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."generar_numero_lote"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."generate_ot_number"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."generate_ot_number"() TO "service_role";



GRANT ALL ON TABLE "public"."compensation_rates" TO "anon";
GRANT ALL ON TABLE "public"."compensation_rates" TO "authenticated";
GRANT ALL ON TABLE "public"."compensation_rates" TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_compensation_at_date"("p_employee_id" "uuid", "p_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_compensation_at_date"("p_employee_id" "uuid", "p_date" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_compensation_history"("p_employee_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_compensation_history"("p_employee_id" "uuid") TO "service_role";



GRANT ALL ON TABLE "public"."employment_contracts" TO "anon";
GRANT ALL ON TABLE "public"."employment_contracts" TO "authenticated";
GRANT ALL ON TABLE "public"."employment_contracts" TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_contract_at_date"("p_employee_id" "uuid", "p_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_contract_at_date"("p_employee_id" "uuid", "p_date" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_contract_history"("p_employee_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_contract_history"("p_employee_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_employee_cost_timeline"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date", "p_granularity" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_employee_cost_timeline"("p_employee_id" "uuid", "p_start_date" "date", "p_end_date" "date", "p_granularity" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_order_labor_margin"("p_ot_id" "uuid", "p_start_date" "date", "p_end_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_order_labor_margin"("p_ot_id" "uuid", "p_start_date" "date", "p_end_date" "date") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_skill_tree_hierarchy"("p_root_skill_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_skill_tree_hierarchy"("p_root_skill_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_worker_machine_qualification"("p_employee_id" "uuid", "p_machine_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_worker_machine_qualification"("p_employee_id" "uuid", "p_machine_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."gin_extract_query_trgm"("text", "internal", smallint, "internal", "internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gin_extract_query_trgm"("text", "internal", smallint, "internal", "internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gin_extract_query_trgm"("text", "internal", smallint, "internal", "internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gin_extract_query_trgm"("text", "internal", smallint, "internal", "internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gin_extract_value_trgm"("text", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gin_extract_value_trgm"("text", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gin_extract_value_trgm"("text", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gin_extract_value_trgm"("text", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gin_trgm_consistent"("internal", smallint, "text", integer, "internal", "internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gin_trgm_consistent"("internal", smallint, "text", integer, "internal", "internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gin_trgm_consistent"("internal", smallint, "text", integer, "internal", "internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gin_trgm_consistent"("internal", smallint, "text", integer, "internal", "internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gin_trgm_triconsistent"("internal", smallint, "text", integer, "internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gin_trgm_triconsistent"("internal", smallint, "text", integer, "internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gin_trgm_triconsistent"("internal", smallint, "text", integer, "internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gin_trgm_triconsistent"("internal", smallint, "text", integer, "internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_compress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_compress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_compress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_compress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_consistent"("internal", "text", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_consistent"("internal", "text", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_consistent"("internal", "text", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_consistent"("internal", "text", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_decompress"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_decompress"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_decompress"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_decompress"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_distance"("internal", "text", smallint, "oid", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_distance"("internal", "text", smallint, "oid", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_distance"("internal", "text", smallint, "oid", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_distance"("internal", "text", smallint, "oid", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_options"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_options"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_options"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_options"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_penalty"("internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_penalty"("internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_penalty"("internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_penalty"("internal", "internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_picksplit"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_picksplit"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_picksplit"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_picksplit"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_same"("public"."gtrgm", "public"."gtrgm", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_same"("public"."gtrgm", "public"."gtrgm", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_same"("public"."gtrgm", "public"."gtrgm", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_same"("public"."gtrgm", "public"."gtrgm", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."gtrgm_union"("internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."gtrgm_union"("internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."gtrgm_union"("internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."gtrgm_union"("internal", "internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."has_role"("_user_id" "uuid", "_role" "public"."app_role") TO "anon";
GRANT ALL ON FUNCTION "public"."has_role"("_user_id" "uuid", "_role" "public"."app_role") TO "authenticated";
GRANT ALL ON FUNCTION "public"."has_role"("_user_id" "uuid", "_role" "public"."app_role") TO "service_role";



GRANT ALL ON FUNCTION "public"."has_role_name"("p_user_id" "uuid", "p_role_name" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."has_role_name"("p_user_id" "uuid", "p_role_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."has_role_name"("p_user_id" "uuid", "p_role_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."initialize_leave_balances_on_employee"() TO "anon";
GRANT ALL ON FUNCTION "public"."initialize_leave_balances_on_employee"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."initialize_leave_balances_on_employee"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."insert_whatsapp_log_idempotent"("p_external_message_id" "text", "p_ot_number" "text", "p_ot_id" "uuid", "p_operator_phone" "text", "p_operator_name" "text", "p_operator_employee_id" "uuid", "p_message_type" "public"."whatsapp_message_type", "p_raw_message" "text", "p_message_timestamp" timestamp with time zone, "p_review_status" "public"."whatsapp_review_status", "p_parsed_data" "jsonb", "p_inferred_costs" "jsonb", "p_start_log_id" "uuid", "p_elapsed_minutes" numeric) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."insert_whatsapp_log_idempotent"("p_external_message_id" "text", "p_ot_number" "text", "p_ot_id" "uuid", "p_operator_phone" "text", "p_operator_name" "text", "p_operator_employee_id" "uuid", "p_message_type" "public"."whatsapp_message_type", "p_raw_message" "text", "p_message_timestamp" timestamp with time zone, "p_review_status" "public"."whatsapp_review_status", "p_parsed_data" "jsonb", "p_inferred_costs" "jsonb", "p_start_log_id" "uuid", "p_elapsed_minutes" numeric) TO "service_role";



GRANT ALL ON FUNCTION "public"."int2_dist"(smallint, smallint) TO "postgres";
GRANT ALL ON FUNCTION "public"."int2_dist"(smallint, smallint) TO "anon";
GRANT ALL ON FUNCTION "public"."int2_dist"(smallint, smallint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."int2_dist"(smallint, smallint) TO "service_role";



GRANT ALL ON FUNCTION "public"."int4_dist"(integer, integer) TO "postgres";
GRANT ALL ON FUNCTION "public"."int4_dist"(integer, integer) TO "anon";
GRANT ALL ON FUNCTION "public"."int4_dist"(integer, integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."int4_dist"(integer, integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."int8_dist"(bigint, bigint) TO "postgres";
GRANT ALL ON FUNCTION "public"."int8_dist"(bigint, bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."int8_dist"(bigint, bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."int8_dist"(bigint, bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."interval_dist"(interval, interval) TO "postgres";
GRANT ALL ON FUNCTION "public"."interval_dist"(interval, interval) TO "anon";
GRANT ALL ON FUNCTION "public"."interval_dist"(interval, interval) TO "authenticated";
GRANT ALL ON FUNCTION "public"."interval_dist"(interval, interval) TO "service_role";



REVOKE ALL ON FUNCTION "public"."liberar_reserva"("p_ot_id" "uuid", "p_lot_id" "uuid", "p_motivo" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."liberar_reserva"("p_ot_id" "uuid", "p_lot_id" "uuid", "p_motivo" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"() TO "anon";
GRANT ALL ON FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."lineas_de_oc_emitida_no_se_editan"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."log_hr_compliance_access"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_access_type" "text", "p_purpose" "text", "p_request_path" "text", "p_request_method" "text", "p_metadata" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."log_hr_compliance_access"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_access_type" "text", "p_purpose" "text", "p_request_path" "text", "p_request_method" "text", "p_metadata" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."log_hr_sensitive_audit_event"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_action" "text", "p_old_data" "jsonb", "p_new_data" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."log_hr_sensitive_audit_event"("p_table_name" "text", "p_record_id" "uuid", "p_employee_id" "uuid", "p_action" "text", "p_old_data" "jsonb", "p_new_data" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "public"."log_ot_status_transition"() TO "anon";
GRANT ALL ON FUNCTION "public"."log_ot_status_transition"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."log_ot_status_transition"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."map_real_cost_category"("p_category" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."map_real_cost_category"("p_category" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."marcar_uso_de_troquel"() TO "anon";
GRANT ALL ON FUNCTION "public"."marcar_uso_de_troquel"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."marcar_uso_de_troquel"() TO "service_role";



GRANT ALL ON FUNCTION "public"."mirror_legacy_capture"() TO "anon";
GRANT ALL ON FUNCTION "public"."mirror_legacy_capture"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."mirror_legacy_capture"() TO "service_role";



GRANT ALL ON FUNCTION "public"."oc_emitida_no_se_edita"() TO "anon";
GRANT ALL ON FUNCTION "public"."oc_emitida_no_se_edita"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."oc_emitida_no_se_edita"() TO "service_role";



GRANT ALL ON FUNCTION "public"."oid_dist"("oid", "oid") TO "postgres";
GRANT ALL ON FUNCTION "public"."oid_dist"("oid", "oid") TO "anon";
GRANT ALL ON FUNCTION "public"."oid_dist"("oid", "oid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."oid_dist"("oid", "oid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."ot_cost_rollup"("p_ot_ids" "uuid"[], "p_include_seed" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."ot_cost_rollup"("p_ot_ids" "uuid"[], "p_include_seed" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"() TO "anon";
GRANT ALL ON FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."prevent_hr_compliance_access_logs_mutation"() TO "service_role";



GRANT ALL ON FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"() TO "anon";
GRANT ALL ON FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."prevent_hr_sensitive_audit_log_mutation"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."receive_oc_into_lot"("p_purchase_id" "uuid", "p_item_id" "uuid", "p_quantity" numeric, "p_unit_cost" numeric, "p_lot_number" "text", "p_cert_code" "text", "p_cert_expires" "date", "p_recorded_by" "uuid", "p_variance_reason" "text", "p_cert_override_reason" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."receive_oc_into_lot"("p_purchase_id" "uuid", "p_item_id" "uuid", "p_quantity" numeric, "p_unit_cost" numeric, "p_lot_number" "text", "p_cert_code" "text", "p_cert_expires" "date", "p_recorded_by" "uuid", "p_variance_reason" "text", "p_cert_override_reason" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."reconciliar_inventario"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."reconciliar_inventario"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."reemplazar_requisitos"("p_ot_id" "uuid", "p_filas" "jsonb", "p_by" "uuid", "p_visto_en" timestamp with time zone) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."reemplazar_requisitos"("p_ot_id" "uuid", "p_filas" "jsonb", "p_by" "uuid", "p_visto_en" timestamp with time zone) TO "service_role";



GRANT ALL ON FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"() TO "anon";
GRANT ALL ON FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."reflejar_aprobacion_en_visto_bueno"() TO "service_role";



GRANT ALL ON TABLE "public"."ots" TO "anon";
GRANT ALL ON TABLE "public"."ots" TO "authenticated";
GRANT ALL ON TABLE "public"."ots" TO "service_role";



REVOKE ALL ON FUNCTION "public"."replace_ot_operations"("p_ot_id" "uuid", "p_operations" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."replace_ot_operations"("p_ot_id" "uuid", "p_operations" "jsonb") TO "service_role";



GRANT ALL ON TABLE "public"."ot_role_transitions" TO "anon";
GRANT ALL ON TABLE "public"."ot_role_transitions" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_role_transitions" TO "service_role";



REVOKE ALL ON FUNCTION "public"."replace_role_transitions"("p_rows" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."replace_role_transitions"("p_rows" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."reservar_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."reservar_lote"("p_lot_id" "uuid", "p_ot_id" "uuid", "p_quantity" numeric, "p_by" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."set_hr_document_remind_on"() TO "anon";
GRANT ALL ON FUNCTION "public"."set_hr_document_remind_on"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_hr_document_remind_on"() TO "service_role";



GRANT ALL ON FUNCTION "public"."set_leave_request_audit_fields"() TO "anon";
GRANT ALL ON FUNCTION "public"."set_leave_request_audit_fields"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_leave_request_audit_fields"() TO "service_role";



GRANT ALL ON FUNCTION "public"."set_limit"(real) TO "postgres";
GRANT ALL ON FUNCTION "public"."set_limit"(real) TO "anon";
GRANT ALL ON FUNCTION "public"."set_limit"(real) TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_limit"(real) TO "service_role";



GRANT ALL ON FUNCTION "public"."set_updated_at"() TO "anon";
GRANT ALL ON FUNCTION "public"."set_updated_at"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_updated_at"() TO "service_role";



GRANT ALL ON FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."shift_paid_hours"("p_start" time without time zone, "p_end" time without time zone, "p_break_minutes" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."show_limit"() TO "postgres";
GRANT ALL ON FUNCTION "public"."show_limit"() TO "anon";
GRANT ALL ON FUNCTION "public"."show_limit"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."show_limit"() TO "service_role";



GRANT ALL ON FUNCTION "public"."show_trgm"("text") TO "postgres";
GRANT ALL ON FUNCTION "public"."show_trgm"("text") TO "anon";
GRANT ALL ON FUNCTION "public"."show_trgm"("text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."show_trgm"("text") TO "service_role";



GRANT ALL ON FUNCTION "public"."similarity"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."similarity"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."similarity"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."similarity"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."similarity_dist"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."similarity_dist"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."similarity_dist"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."similarity_dist"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."similarity_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."similarity_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."similarity_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."similarity_op"("text", "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."split_ot"("p_ot_id" "uuid", "p_advance_quantity" numeric, "p_target_status" "public"."ot_status") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."split_ot"("p_ot_id" "uuid", "p_advance_quantity" numeric, "p_target_status" "public"."ot_status") TO "service_role";



GRANT ALL ON FUNCTION "public"."strict_word_similarity"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."strict_word_similarity"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."strict_word_similarity"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strict_word_similarity"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."strict_word_similarity_commutator_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_commutator_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_commutator_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_commutator_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_commutator_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_commutator_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_commutator_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_commutator_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_dist_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."strict_word_similarity_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."strict_word_similarity_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."sync_inventory_lot_quantities"() TO "anon";
GRANT ALL ON FUNCTION "public"."sync_inventory_lot_quantities"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."sync_inventory_lot_quantities"() TO "service_role";



GRANT ALL ON FUNCTION "public"."sync_machine_usage_counter"() TO "anon";
GRANT ALL ON FUNCTION "public"."sync_machine_usage_counter"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."sync_machine_usage_counter"() TO "service_role";



GRANT ALL ON FUNCTION "public"."sync_ot_completed_at"() TO "anon";
GRANT ALL ON FUNCTION "public"."sync_ot_completed_at"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."sync_ot_completed_at"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."sync_purchase_ledger"("p_purchase_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."sync_purchase_ledger"("p_purchase_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."time_dist"(time without time zone, time without time zone) TO "postgres";
GRANT ALL ON FUNCTION "public"."time_dist"(time without time zone, time without time zone) TO "anon";
GRANT ALL ON FUNCTION "public"."time_dist"(time without time zone, time without time zone) TO "authenticated";
GRANT ALL ON FUNCTION "public"."time_dist"(time without time zone, time without time zone) TO "service_role";



GRANT ALL ON FUNCTION "public"."trg_audit_hr_sensitive_table_changes"() TO "anon";
GRANT ALL ON FUNCTION "public"."trg_audit_hr_sensitive_table_changes"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."trg_audit_hr_sensitive_table_changes"() TO "service_role";



GRANT ALL ON FUNCTION "public"."trg_audit_leave_approval_changes"() TO "anon";
GRANT ALL ON FUNCTION "public"."trg_audit_leave_approval_changes"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."trg_audit_leave_approval_changes"() TO "service_role";



GRANT ALL ON FUNCTION "public"."ts_dist"(timestamp without time zone, timestamp without time zone) TO "postgres";
GRANT ALL ON FUNCTION "public"."ts_dist"(timestamp without time zone, timestamp without time zone) TO "anon";
GRANT ALL ON FUNCTION "public"."ts_dist"(timestamp without time zone, timestamp without time zone) TO "authenticated";
GRANT ALL ON FUNCTION "public"."ts_dist"(timestamp without time zone, timestamp without time zone) TO "service_role";



GRANT ALL ON FUNCTION "public"."tstz_dist"(timestamp with time zone, timestamp with time zone) TO "postgres";
GRANT ALL ON FUNCTION "public"."tstz_dist"(timestamp with time zone, timestamp with time zone) TO "anon";
GRANT ALL ON FUNCTION "public"."tstz_dist"(timestamp with time zone, timestamp with time zone) TO "authenticated";
GRANT ALL ON FUNCTION "public"."tstz_dist"(timestamp with time zone, timestamp with time zone) TO "service_role";



GRANT ALL ON FUNCTION "public"."update_updated_at_column"() TO "anon";
GRANT ALL ON FUNCTION "public"."update_updated_at_column"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_updated_at_column"() TO "service_role";



GRANT ALL ON FUNCTION "public"."validate_compensation_contract_alignment"() TO "anon";
GRANT ALL ON FUNCTION "public"."validate_compensation_contract_alignment"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."validate_compensation_contract_alignment"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."validate_contract_coverage"("p_employee_id" "uuid", "p_from_date" "date", "p_to_date" "date") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."validate_contract_coverage"("p_employee_id" "uuid", "p_from_date" "date", "p_to_date" "date") TO "service_role";



GRANT ALL ON FUNCTION "public"."validate_worker_assignment_compliance"() TO "anon";
GRANT ALL ON FUNCTION "public"."validate_worker_assignment_compliance"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."validate_worker_assignment_compliance"() TO "service_role";



GRANT ALL ON FUNCTION "public"."word_similarity"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."word_similarity"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."word_similarity"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."word_similarity"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."word_similarity_commutator_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."word_similarity_commutator_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."word_similarity_commutator_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."word_similarity_commutator_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."word_similarity_dist_commutator_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_commutator_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_commutator_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_commutator_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."word_similarity_dist_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."word_similarity_dist_op"("text", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."word_similarity_op"("text", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."word_similarity_op"("text", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."word_similarity_op"("text", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."word_similarity_op"("text", "text") TO "service_role";
























GRANT ALL ON TABLE "public"."app_settings" TO "anon";
GRANT ALL ON TABLE "public"."app_settings" TO "authenticated";
GRANT ALL ON TABLE "public"."app_settings" TO "service_role";



GRANT ALL ON TABLE "public"."bulk_operation_jobs" TO "anon";
GRANT ALL ON TABLE "public"."bulk_operation_jobs" TO "authenticated";
GRANT ALL ON TABLE "public"."bulk_operation_jobs" TO "service_role";



GRANT ALL ON TABLE "public"."capture_events" TO "anon";
GRANT ALL ON TABLE "public"."capture_events" TO "authenticated";
GRANT ALL ON TABLE "public"."capture_events" TO "service_role";



GRANT ALL ON TABLE "public"."capture_feed" TO "anon";
GRANT ALL ON TABLE "public"."capture_feed" TO "authenticated";
GRANT ALL ON TABLE "public"."capture_feed" TO "service_role";



GRANT ALL ON TABLE "public"."certification_requirements" TO "anon";
GRANT ALL ON TABLE "public"."certification_requirements" TO "authenticated";
GRANT ALL ON TABLE "public"."certification_requirements" TO "service_role";



GRANT ALL ON TABLE "public"."clients" TO "anon";
GRANT ALL ON TABLE "public"."clients" TO "authenticated";
GRANT ALL ON TABLE "public"."clients" TO "service_role";



GRANT ALL ON TABLE "public"."cost_catalog" TO "anon";
GRANT ALL ON TABLE "public"."cost_catalog" TO "authenticated";
GRANT ALL ON TABLE "public"."cost_catalog" TO "service_role";



GRANT ALL ON TABLE "public"."dies" TO "anon";
GRANT ALL ON TABLE "public"."dies" TO "authenticated";
GRANT ALL ON TABLE "public"."dies" TO "service_role";



GRANT ALL ON SEQUENCE "public"."gd_number_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."gd_number_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."gd_number_seq" TO "service_role";



GRANT ALL ON TABLE "public"."dispatch_guides" TO "anon";
GRANT ALL ON TABLE "public"."dispatch_guides" TO "authenticated";
GRANT ALL ON TABLE "public"."dispatch_guides" TO "service_role";



GRANT ALL ON TABLE "public"."domain_events" TO "anon";
GRANT ALL ON TABLE "public"."domain_events" TO "authenticated";
GRANT ALL ON TABLE "public"."domain_events" TO "service_role";



GRANT ALL ON TABLE "public"."employee_incentives" TO "anon";
GRANT ALL ON TABLE "public"."employee_incentives" TO "authenticated";
GRANT ALL ON TABLE "public"."employee_incentives" TO "service_role";



GRANT ALL ON TABLE "public"."employee_skills" TO "anon";
GRANT ALL ON TABLE "public"."employee_skills" TO "authenticated";
GRANT ALL ON TABLE "public"."employee_skills" TO "service_role";



GRANT ALL ON TABLE "public"."employees" TO "anon";
GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."employees" TO "authenticated";
GRANT ALL ON TABLE "public"."employees" TO "service_role";



GRANT SELECT("id") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("user_id") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("employee_code") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("full_name") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("department") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("status") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("hire_date") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("created_at") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("updated_at") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("sheets_per_hour") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("teamwork_rating") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("overtime_availability") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("attendance_score") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("lateness_minutes") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("quality_score") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("speed_score") ON TABLE "public"."employees" TO "authenticated";



GRANT SELECT("overall_rating") ON TABLE "public"."employees" TO "authenticated";



GRANT ALL ON TABLE "public"."equipment_investments" TO "anon";
GRANT ALL ON TABLE "public"."equipment_investments" TO "authenticated";
GRANT ALL ON TABLE "public"."equipment_investments" TO "service_role";



GRANT ALL ON TABLE "public"."estimator_calibration_proposals" TO "anon";
GRANT ALL ON TABLE "public"."estimator_calibration_proposals" TO "authenticated";
GRANT ALL ON TABLE "public"."estimator_calibration_proposals" TO "service_role";



GRANT ALL ON SEQUENCE "public"."fv_number_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."fv_number_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."fv_number_seq" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."hr_compliance_access_logs" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."hr_compliance_access_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."hr_compliance_access_logs" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."hr_data_retention_policies" TO "anon";
GRANT ALL ON TABLE "public"."hr_data_retention_policies" TO "authenticated";
GRANT ALL ON TABLE "public"."hr_data_retention_policies" TO "service_role";



GRANT ALL ON TABLE "public"."hr_documents" TO "anon";
GRANT ALL ON TABLE "public"."hr_documents" TO "authenticated";
GRANT ALL ON TABLE "public"."hr_documents" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."hr_sensitive_audit_log" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."hr_sensitive_audit_log" TO "authenticated";
GRANT ALL ON TABLE "public"."hr_sensitive_audit_log" TO "service_role";



GRANT ALL ON TABLE "public"."incentive_rules" TO "anon";
GRANT ALL ON TABLE "public"."incentive_rules" TO "authenticated";
GRANT ALL ON TABLE "public"."incentive_rules" TO "service_role";



GRANT ALL ON TABLE "public"."integration_connectors" TO "anon";
GRANT ALL ON TABLE "public"."integration_connectors" TO "authenticated";
GRANT ALL ON TABLE "public"."integration_connectors" TO "service_role";



GRANT ALL ON TABLE "public"."inventory" TO "anon";
GRANT ALL ON TABLE "public"."inventory" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_items" TO "anon";
GRANT ALL ON TABLE "public"."inventory_items" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_items" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_items_stock_v" TO "anon";
GRANT ALL ON TABLE "public"."inventory_items_stock_v" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_items_stock_v" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_lots" TO "anon";
GRANT ALL ON TABLE "public"."inventory_lots" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_lots" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_reservations" TO "anon";
GRANT ALL ON TABLE "public"."inventory_reservations" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_reservations" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_lots_disponibilidad" TO "anon";
GRANT ALL ON TABLE "public"."inventory_lots_disponibilidad" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_lots_disponibilidad" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_low_stock_alerts_v" TO "anon";
GRANT ALL ON TABLE "public"."inventory_low_stock_alerts_v" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_low_stock_alerts_v" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_reconciliation_alerts" TO "anon";
GRANT ALL ON TABLE "public"."inventory_reconciliation_alerts" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_reconciliation_alerts" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_stock_transactions" TO "anon";
GRANT ALL ON TABLE "public"."inventory_stock_transactions" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_stock_transactions" TO "service_role";



GRANT ALL ON TABLE "public"."inventory_stock_transactions_v" TO "anon";
GRANT ALL ON TABLE "public"."inventory_stock_transactions_v" TO "authenticated";
GRANT ALL ON TABLE "public"."inventory_stock_transactions_v" TO "service_role";



GRANT ALL ON TABLE "public"."jobs" TO "anon";
GRANT ALL ON TABLE "public"."jobs" TO "authenticated";
GRANT ALL ON TABLE "public"."jobs" TO "service_role";



GRANT ALL ON TABLE "public"."leave_balances" TO "anon";
GRANT ALL ON TABLE "public"."leave_balances" TO "authenticated";
GRANT ALL ON TABLE "public"."leave_balances" TO "service_role";



GRANT ALL ON TABLE "public"."leave_policies" TO "anon";
GRANT ALL ON TABLE "public"."leave_policies" TO "authenticated";
GRANT ALL ON TABLE "public"."leave_policies" TO "service_role";



GRANT ALL ON TABLE "public"."leave_requests" TO "anon";
GRANT ALL ON TABLE "public"."leave_requests" TO "authenticated";
GRANT ALL ON TABLE "public"."leave_requests" TO "service_role";



GRANT ALL ON SEQUENCE "public"."lote_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."lote_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."lote_seq" TO "service_role";



GRANT ALL ON TABLE "public"."machine_costs" TO "anon";
GRANT ALL ON TABLE "public"."machine_costs" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_costs" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."machine_downtime_logs" TO "anon";
GRANT ALL ON TABLE "public"."machine_downtime_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_downtime_logs" TO "service_role";



GRANT ALL ON TABLE "public"."machine_parts" TO "anon";
GRANT ALL ON TABLE "public"."machine_parts" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_parts" TO "service_role";



GRANT ALL ON TABLE "public"."machine_systems" TO "anon";
GRANT ALL ON TABLE "public"."machine_systems" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_systems" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."machines" TO "anon";
GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."machines" TO "authenticated";
GRANT ALL ON TABLE "public"."machines" TO "service_role";



GRANT SELECT("id") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("name") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("type") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("status") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("created_at") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("updated_at") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("brand") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("model") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("serial_number") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("year_manufactured") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("location") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("description") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("photo_url") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("nominal_speed_sheets_hr") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("optimal_speed_sheets_hr") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("max_print_width_mm") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("max_print_height_mm") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("colors") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("power_kw") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("is_active") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("usage_unit") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("usage_counter") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("usage_counter_updated_at") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("min_qualified_operators") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("max_workers") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("consumption_mode") ON TABLE "public"."machines" TO "authenticated";



GRANT SELECT("ajuste_minutes") ON TABLE "public"."machines" TO "authenticated";



GRANT ALL ON TABLE "public"."machine_parts_health_v" TO "anon";
GRANT ALL ON TABLE "public"."machine_parts_health_v" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_parts_health_v" TO "service_role";



GRANT ALL ON TABLE "public"."purchase_items" TO "anon";
GRANT ALL ON TABLE "public"."purchase_items" TO "authenticated";
GRANT ALL ON TABLE "public"."purchase_items" TO "service_role";



GRANT ALL ON TABLE "public"."machine_parts_on_order_v" TO "anon";
GRANT ALL ON TABLE "public"."machine_parts_on_order_v" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_parts_on_order_v" TO "service_role";



GRANT ALL ON TABLE "public"."machine_shift_patterns" TO "anon";
GRANT ALL ON TABLE "public"."machine_shift_patterns" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_shift_patterns" TO "service_role";



GRANT ALL ON TABLE "public"."machine_skill_requirements" TO "anon";
GRANT ALL ON TABLE "public"."machine_skill_requirements" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_skill_requirements" TO "service_role";



GRANT ALL ON TABLE "public"."machine_supply_requirements" TO "anon";
GRANT ALL ON TABLE "public"."machine_supply_requirements" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_supply_requirements" TO "service_role";



GRANT ALL ON TABLE "public"."machine_training_paths" TO "anon";
GRANT ALL ON TABLE "public"."machine_training_paths" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_training_paths" TO "service_role";



GRANT ALL ON TABLE "public"."machine_training_progress" TO "anon";
GRANT ALL ON TABLE "public"."machine_training_progress" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_training_progress" TO "service_role";



GRANT ALL ON TABLE "public"."machine_usage_readings" TO "anon";
GRANT ALL ON TABLE "public"."machine_usage_readings" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_usage_readings" TO "service_role";



GRANT ALL ON TABLE "public"."machine_usage_rate_v" TO "anon";
GRANT ALL ON TABLE "public"."machine_usage_rate_v" TO "authenticated";
GRANT ALL ON TABLE "public"."machine_usage_rate_v" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_alerts" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_alerts" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_alerts" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_checklists" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_checklists" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_checklists" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_logs" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_logs" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_programs" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_programs" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_programs" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_schedules" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_schedules" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_schedules" TO "service_role";



GRANT ALL ON TABLE "public"."maintenance_task_completions" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_task_completions" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_task_completions" TO "service_role";



GRANT ALL ON TABLE "public"."maintenance_tasks" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_tasks" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_tasks" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."maintenance_work_orders" TO "anon";
GRANT ALL ON TABLE "public"."maintenance_work_orders" TO "authenticated";
GRANT ALL ON TABLE "public"."maintenance_work_orders" TO "service_role";



GRANT ALL ON TABLE "public"."material_cost_v" TO "anon";
GRANT ALL ON TABLE "public"."material_cost_v" TO "authenticated";
GRANT ALL ON TABLE "public"."material_cost_v" TO "service_role";



GRANT ALL ON TABLE "public"."movement_types" TO "anon";
GRANT ALL ON TABLE "public"."movement_types" TO "authenticated";
GRANT ALL ON TABLE "public"."movement_types" TO "service_role";



GRANT ALL ON TABLE "public"."notifications" TO "anon";
GRANT ALL ON TABLE "public"."notifications" TO "authenticated";
GRANT ALL ON TABLE "public"."notifications" TO "service_role";



GRANT ALL ON TABLE "public"."purchase_invoices" TO "anon";
GRANT ALL ON TABLE "public"."purchase_invoices" TO "authenticated";
GRANT ALL ON TABLE "public"."purchase_invoices" TO "service_role";



GRANT ALL ON TABLE "public"."oc_billing" TO "anon";
GRANT ALL ON TABLE "public"."oc_billing" TO "authenticated";
GRANT ALL ON TABLE "public"."oc_billing" TO "service_role";



GRANT ALL ON TABLE "public"."oc_conciliacion" TO "anon";
GRANT ALL ON TABLE "public"."oc_conciliacion" TO "authenticated";
GRANT ALL ON TABLE "public"."oc_conciliacion" TO "service_role";



GRANT ALL ON SEQUENCE "public"."oc_number_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."oc_number_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."oc_number_seq" TO "service_role";



GRANT ALL ON TABLE "public"."ot_approvals" TO "anon";
GRANT ALL ON TABLE "public"."ot_approvals" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_approvals" TO "service_role";



GRANT ALL ON TABLE "public"."ot_attachments" TO "anon";
GRANT ALL ON TABLE "public"."ot_attachments" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_attachments" TO "service_role";



GRANT ALL ON TABLE "public"."ot_certificacion" TO "anon";
GRANT ALL ON TABLE "public"."ot_certificacion" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_certificacion" TO "service_role";



GRANT ALL ON TABLE "public"."ot_requirements" TO "anon";
GRANT ALL ON TABLE "public"."ot_requirements" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_requirements" TO "service_role";



GRANT ALL ON TABLE "public"."ot_compras_estado" TO "anon";
GRANT ALL ON TABLE "public"."ot_compras_estado" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_compras_estado" TO "service_role";



GRANT ALL ON TABLE "public"."ot_cost_lines" TO "anon";
GRANT ALL ON TABLE "public"."ot_cost_lines" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_cost_lines" TO "service_role";



GRANT ALL ON TABLE "public"."ot_cost_summary" TO "anon";
GRANT ALL ON TABLE "public"."ot_cost_summary" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_cost_summary" TO "service_role";



GRANT ALL ON TABLE "public"."ot_drafts" TO "anon";
GRANT ALL ON TABLE "public"."ot_drafts" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_drafts" TO "service_role";



GRANT ALL ON TABLE "public"."ot_financials" TO "anon";
GRANT ALL ON TABLE "public"."ot_financials" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_financials" TO "service_role";



GRANT ALL ON TABLE "public"."sales_invoices" TO "anon";
GRANT ALL ON TABLE "public"."sales_invoices" TO "authenticated";
GRANT ALL ON TABLE "public"."sales_invoices" TO "service_role";



GRANT ALL ON TABLE "public"."ot_fulfillment" TO "anon";
GRANT ALL ON TABLE "public"."ot_fulfillment" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_fulfillment" TO "service_role";



GRANT ALL ON TABLE "public"."ot_machine_schedule" TO "anon";
GRANT ALL ON TABLE "public"."ot_machine_schedule" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_machine_schedule" TO "service_role";



GRANT ALL ON TABLE "public"."ot_operations" TO "anon";
GRANT ALL ON TABLE "public"."ot_operations" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_operations" TO "service_role";



GRANT ALL ON TABLE "public"."ot_stage_reports" TO "anon";
GRANT ALL ON TABLE "public"."ot_stage_reports" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_stage_reports" TO "service_role";



GRANT ALL ON TABLE "public"."ot_state_transitions" TO "anon";
GRANT ALL ON TABLE "public"."ot_state_transitions" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_state_transitions" TO "service_role";



GRANT ALL ON TABLE "public"."ot_status_history" TO "anon";
GRANT ALL ON TABLE "public"."ot_status_history" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_status_history" TO "service_role";



GRANT ALL ON TABLE "public"."ot_templates" TO "anon";
GRANT ALL ON TABLE "public"."ot_templates" TO "authenticated";
GRANT ALL ON TABLE "public"."ot_templates" TO "service_role";



GRANT ALL ON TABLE "public"."permission_templates" TO "anon";
GRANT ALL ON TABLE "public"."permission_templates" TO "authenticated";
GRANT ALL ON TABLE "public"."permission_templates" TO "service_role";



GRANT ALL ON TABLE "public"."worker_assignments" TO "anon";
GRANT ALL ON TABLE "public"."worker_assignments" TO "authenticated";
GRANT ALL ON TABLE "public"."worker_assignments" TO "service_role";



GRANT ALL ON TABLE "public"."planta_live" TO "anon";
GRANT ALL ON TABLE "public"."planta_live" TO "authenticated";
GRANT ALL ON TABLE "public"."planta_live" TO "service_role";



GRANT ALL ON TABLE "public"."program_task_logs" TO "anon";
GRANT ALL ON TABLE "public"."program_task_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."program_task_logs" TO "service_role";



GRANT INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN,UPDATE ON TABLE "public"."program_tasks" TO "anon";
GRANT ALL ON TABLE "public"."program_tasks" TO "authenticated";
GRANT ALL ON TABLE "public"."program_tasks" TO "service_role";



GRANT ALL ON TABLE "public"."reporting_exports" TO "anon";
GRANT ALL ON TABLE "public"."reporting_exports" TO "authenticated";
GRANT ALL ON TABLE "public"."reporting_exports" TO "service_role";



GRANT ALL ON TABLE "public"."reporting_snapshots" TO "anon";
GRANT ALL ON TABLE "public"."reporting_snapshots" TO "authenticated";
GRANT ALL ON TABLE "public"."reporting_snapshots" TO "service_role";



GRANT ALL ON TABLE "public"."roster_workers" TO "anon";
GRANT ALL ON TABLE "public"."roster_workers" TO "authenticated";
GRANT ALL ON TABLE "public"."roster_workers" TO "service_role";



GRANT ALL ON TABLE "public"."rosters" TO "anon";
GRANT ALL ON TABLE "public"."rosters" TO "authenticated";
GRANT ALL ON TABLE "public"."rosters" TO "service_role";



GRANT ALL ON TABLE "public"."rotation_members" TO "anon";
GRANT ALL ON TABLE "public"."rotation_members" TO "authenticated";
GRANT ALL ON TABLE "public"."rotation_members" TO "service_role";



GRANT ALL ON TABLE "public"."rotation_skips" TO "anon";
GRANT ALL ON TABLE "public"."rotation_skips" TO "authenticated";
GRANT ALL ON TABLE "public"."rotation_skips" TO "service_role";



GRANT ALL ON TABLE "public"."rotation_teams" TO "anon";
GRANT ALL ON TABLE "public"."rotation_teams" TO "authenticated";
GRANT ALL ON TABLE "public"."rotation_teams" TO "service_role";



GRANT ALL ON TABLE "public"."saved_searches" TO "anon";
GRANT ALL ON TABLE "public"."saved_searches" TO "authenticated";
GRANT ALL ON TABLE "public"."saved_searches" TO "service_role";



GRANT ALL ON TABLE "public"."scheduling_cost_models" TO "anon";
GRANT ALL ON TABLE "public"."scheduling_cost_models" TO "authenticated";
GRANT ALL ON TABLE "public"."scheduling_cost_models" TO "service_role";



GRANT ALL ON TABLE "public"."shift_rotations" TO "anon";
GRANT ALL ON TABLE "public"."shift_rotations" TO "authenticated";
GRANT ALL ON TABLE "public"."shift_rotations" TO "service_role";



GRANT ALL ON TABLE "public"."shifts" TO "anon";
GRANT ALL ON TABLE "public"."shifts" TO "authenticated";
GRANT ALL ON TABLE "public"."shifts" TO "service_role";



GRANT ALL ON TABLE "public"."skill_dependencies" TO "anon";
GRANT ALL ON TABLE "public"."skill_dependencies" TO "authenticated";
GRANT ALL ON TABLE "public"."skill_dependencies" TO "service_role";



GRANT ALL ON TABLE "public"."skill_proficiency_levels" TO "anon";
GRANT ALL ON TABLE "public"."skill_proficiency_levels" TO "authenticated";
GRANT ALL ON TABLE "public"."skill_proficiency_levels" TO "service_role";



GRANT ALL ON TABLE "public"."skills" TO "anon";
GRANT ALL ON TABLE "public"."skills" TO "authenticated";
GRANT ALL ON TABLE "public"."skills" TO "service_role";



GRANT ALL ON TABLE "public"."supplier_categories" TO "anon";
GRANT ALL ON TABLE "public"."supplier_categories" TO "authenticated";
GRANT ALL ON TABLE "public"."supplier_categories" TO "service_role";



GRANT ALL ON TABLE "public"."supplier_profiles" TO "anon";
GRANT ALL ON TABLE "public"."supplier_profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."supplier_profiles" TO "service_role";



GRANT ALL ON TABLE "public"."task_logs" TO "anon";
GRANT ALL ON TABLE "public"."task_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."task_logs" TO "service_role";



GRANT ALL ON TABLE "public"."training_articles" TO "anon";
GRANT ALL ON TABLE "public"."training_articles" TO "authenticated";
GRANT ALL ON TABLE "public"."training_articles" TO "service_role";



GRANT ALL ON TABLE "public"."user_roles" TO "anon";
GRANT ALL ON TABLE "public"."user_roles" TO "authenticated";
GRANT ALL ON TABLE "public"."user_roles" TO "service_role";



GRANT ALL ON TABLE "public"."users" TO "anon";
GRANT ALL ON TABLE "public"."users" TO "authenticated";
GRANT ALL ON TABLE "public"."users" TO "service_role";



GRANT ALL ON TABLE "public"."vistos_buenos" TO "anon";
GRANT ALL ON TABLE "public"."vistos_buenos" TO "authenticated";
GRANT ALL ON TABLE "public"."vistos_buenos" TO "service_role";



GRANT ALL ON TABLE "public"."week_plan_snapshot_lines" TO "anon";
GRANT ALL ON TABLE "public"."week_plan_snapshot_lines" TO "authenticated";
GRANT ALL ON TABLE "public"."week_plan_snapshot_lines" TO "service_role";



GRANT ALL ON TABLE "public"."week_plan_snapshots" TO "anon";
GRANT ALL ON TABLE "public"."week_plan_snapshots" TO "authenticated";
GRANT ALL ON TABLE "public"."week_plan_snapshots" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_production_logs" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_production_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_production_logs" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_active_sessions" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_active_sessions" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_active_sessions" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_inbound_claims" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_outbound_log" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_outbound_log" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_outbound_log" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_pending_reviews" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_pending_reviews" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_pending_reviews" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_warehouse_logs" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_logs" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_logs" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_warehouse_pending_v" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_pending_v" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_pending_v" TO "service_role";



GRANT ALL ON TABLE "public"."whatsapp_warehouse_today_v" TO "anon";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_today_v" TO "authenticated";
GRANT ALL ON TABLE "public"."whatsapp_warehouse_today_v" TO "service_role";



GRANT ALL ON TABLE "public"."worker_stats" TO "anon";
GRANT ALL ON TABLE "public"."worker_stats" TO "authenticated";
GRANT ALL ON TABLE "public"."worker_stats" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";































