-- Lo que vive en esquemas administrados por Supabase y el dump deja afuera:
-- buckets, reglas de acceso de storage y trabajos nocturnos (pg_cron).
-- Escrito a mano desde staging (2026-11-30). Si staging cambia alguno de
-- estos, cambiarlo también acá: build-baseline.mjs no los regenera.
--
-- Consulta para compararlo con staging (sólo lectura):
--   select policyname, cmd, roles, qual, with_check from pg_policies where schemaname = 'storage';
--   select jobname, schedule, command from cron.job;
--   select id, public, file_size_limit, allowed_mime_types from storage.buckets;

-- ── Buckets ────────────────────────────────────────────────────────────────
-- ot-images: fotos de la OT, lectura pública (las ve el cliente en su enlace).
-- ot-attachments: archivos de la OT, privados, hasta 8 MB.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('ot-images', 'ot-images', true, NULL, NULL),
       ('ot-attachments', 'ot-attachments', false, 8388608, NULL)
ON CONFLICT (id) DO NOTHING;

-- ── Reglas de storage (sólo ot-images; ot-attachments va por el servidor) ──
DROP POLICY IF EXISTS "ot-images public read" ON storage.objects;
CREATE POLICY "ot-images public read" ON storage.objects
  FOR SELECT TO public USING (bucket_id = 'ot-images'::text);

DROP POLICY IF EXISTS "ot-images auth write" ON storage.objects;
CREATE POLICY "ot-images auth write" ON storage.objects
  FOR INSERT TO authenticated WITH CHECK (bucket_id = 'ot-images'::text);

DROP POLICY IF EXISTS "ot-images auth update" ON storage.objects;
CREATE POLICY "ot-images auth update" ON storage.objects
  FOR UPDATE TO authenticated USING (bucket_id = 'ot-images'::text);

DROP POLICY IF EXISTS "ot-images auth delete" ON storage.objects;
CREATE POLICY "ot-images auth delete" ON storage.objects
  FOR DELETE TO authenticated USING (bucket_id = 'ot-images'::text);

-- ── Trabajos nocturnos ─────────────────────────────────────────────────────
-- cron.schedule con nombre reemplaza al anterior del mismo nombre: re-ejecutable.
SELECT cron.schedule(
  'cost_variance_monthly_close', '17 3 * * *',
  $$SELECT public.compute_cost_variance_snapshot(date_trunc('month', now())::date, (date_trunc('month', now()) + interval '1 month - 1 day')::date);$$
);
SELECT cron.schedule(
  'inventory_reconciliation_daily', '32 3 * * *',
  $$SELECT public.reconciliar_inventario();$$
);
