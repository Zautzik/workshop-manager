-- El navegador sólo escucha: fuera los permisos directos que ninguna pantalla usa.
--
-- B4 de plan.md (2026-11-30). El navegador tiene el token real de Supabase del
-- usuario, así que lo que `anon` y `authenticated` pueden hacer en PostgREST es
-- lo que cualquier usuario puede hacer desde la consola del navegador, con o
-- sin pantalla. Probado rol por rol (scripts/check-role-access.mjs):
--   - un técnico o un vendedor leía el costo de cada lote, de cada movimiento
--     de stock, el costo presupuestado de cada operación de cada OT, el total
--     de cada compra y de cada factura de proveedor y de venta;
--   - los teléfonos del personal que `employees` esconde salían igual por
--     capture_events.operator_phone y whatsapp_production_logs.operator_phone;
--   - cualquier rol podía BORRAR los programas de mantención, sus tareas y el
--     catálogo de habilidades.
--
-- Y el navegador no lee ninguna tabla: todas las pantallas cargan por la API
-- (supabaseAdmin, service_role, que esto no toca). Lo único que hace contra la
-- base es Realtime: escucha cambios para saber cuándo refrescar
-- (RealtimeProductionContext: 13 tablas; use-notifications: notifications).
-- Realtime entrega un cambio sólo a quien puede leer la fila, así que esas
-- tablas conservan su lectura TAL CUAL está hoy (RLS y permisos por columna
-- incluidos: employees sigue mostrando sólo id y user_id).
--
-- Entonces:
--   1. Todas las demás tablas y vistas de public: sin ningún permiso para
--      anon ni authenticated.
--   2. Las 14 que se escuchan: sólo lectura (se quitan escritura y demás), y
--      nada para anon.
--   3. Secuencias: nada para anon ni authenticated.
--   4. Lo que creen las migraciones futuras nace cerrado: se quitan los
--      privilegios por defecto que se lo daban a anon/authenticated.
--      Una tabla nueva que el navegador deba escuchar se abre a mano, con
--      GRANT SELECT, en su propia migración.
--
-- No toca políticas RLS (sólo quita permisos), ni funciones, ni storage.

DO $$
DECLARE
  listened text[] := ARRAY[
    'ots', 'ot_machine_schedule', 'worker_assignments', 'machines', 'shifts',
    'employees', 'compensation_rates', 'leave_requests', 'employee_incentives',
    'hr_documents', 'employment_contracts', 'ot_stage_reports', 'ot_cost_lines',
    'notifications'
  ];
  r record;
BEGIN
  FOR r IN
    SELECT c.relname, c.relkind
    FROM pg_class c
    WHERE c.relnamespace = 'public'::regnamespace
      AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
  LOOP
    IF r.relname = ANY (listened) THEN
      EXECUTE format('REVOKE ALL ON public.%I FROM anon', r.relname);
      EXECUTE format('REVOKE INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON public.%I FROM authenticated', r.relname);
    ELSE
      EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', r.relname);
    END IF;
  END LOOP;
END $$;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON TABLES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
