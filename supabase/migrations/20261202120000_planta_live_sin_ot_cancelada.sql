-- Planta en vivo deja de mostrar una OT cancelada como el trabajo de su máquina (B9).
--
-- La cancelación es una marca (`ots.cancelled_at`), no un estado: la OT
-- conserva su `status`, así que `planta_live` —que elige el trabajo activo de
-- cada máquina por estado— seguía mostrando en la prensa una OT cancelada.
--
-- Es la definición viva (leída de la nube el 2026-12-02) con UNA condición
-- más: `AND o.cancelled_at IS NULL`. Mismas columnas, mismo orden;
-- CREATE OR REPLACE conserva los permisos (sólo postgres y service_role) y
-- security_invoker se repite explícito.

CREATE OR REPLACE VIEW public.planta_live WITH (security_invoker = true) AS
 SELECT id AS machine_id,
    id AS workstation_id,
    name AS machine_name,
    name AS workstation_name,
    type AS machine_type,
    type AS workstation_type,
    status AS machine_status,
    status AS workstation_status,
    max_workers,
    brand,
    model,
    colors,
    power_kw,
    energy_cost_per_hr,
    nominal_speed_sheets_hr,
    optimal_speed_sheets_hr,
    location,
    photo_url,
    ( SELECT jsonb_build_object('id', o.id, 'ot_number', o.ot_number, 'client', o.client_name, 'product', o.product_name, 'status', o.status, 'due_date', o.deadline, 'priority', o.priority_level) AS jsonb_build_object
           FROM ots o
          WHERE o.assigned_machine_id = m.id AND o.cancelled_at IS NULL AND (o.status = ANY (ARRAY['pre_press'::ot_status, 'visto_bueno'::ot_status, 'paper_purchase'::ot_status, 'in_storage'::ot_status, 'guillotine_first_cut'::ot_status, 'offset_printing'::ot_status, 'die_cutting'::ot_status, 'guillotine_final_cut'::ot_status, 'workshop'::ot_status, 'outsourced'::ot_status, 'workshop_revision'::ot_status, 'ready_for_delivery'::ot_status, 'in_delivery'::ot_status]))
          ORDER BY o.updated_at DESC
         LIMIT 1) AS active_ot,
    ( SELECT count(*) AS count
           FROM worker_assignments wa
          WHERE wa.machine_id = m.id AND wa.date = CURRENT_DATE) AS workers_today,
    ( SELECT jsonb_agg(jsonb_build_object('id', e.id::text, 'name', e.full_name, 'role', wa.role) ORDER BY wa.role) AS jsonb_agg
           FROM worker_assignments wa
             JOIN employees e ON e.id = wa.employee_id
          WHERE wa.machine_id = m.id AND wa.date = CURRENT_DATE) AS workers_assigned,
    ( SELECT count(*) AS count
           FROM machine_supply_requirements msr
             JOIN inventory_items ii ON ii.id = msr.inventory_item_id
             LEFT JOIN ( SELECT lot.item_id,
                    COALESCE(sum(lot.quantity_available), 0::numeric) AS total_available
                   FROM inventory_lots lot
                  GROUP BY lot.item_id) stock ON stock.item_id = ii.id
          WHERE msr.machine_id = m.id AND msr.is_critical = true AND COALESCE(stock.total_available, 0::numeric) <= ii.min_stock) AS critical_supply_alerts,
    created_at,
    updated_at
   FROM machines m
  ORDER BY name;
