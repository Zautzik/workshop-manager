-- Generado por scripts/build-baseline.mjs el 2026-11-30 desde el dump de staging.
-- Staging en la versión 20261128120000 (220 migraciones). No editar a mano: regenerar.


BEGIN;


-- ot_role_transitions: 46 filas
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'outsourced') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'die_cutting') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'paper_purchase') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'ready_for_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'workshop') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('vendedor', 'visto_bueno') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'in_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'die_cutting') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'guillotine_first_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'in_storage') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'digital_printing') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'guillotine_final_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('manager', 'visto_bueno') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'guillotine_final_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'workshop_revision') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('manager', 'in_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'completed') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'paper_purchase') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'outsourced') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'visto_bueno') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'die_cutting') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'guillotine_final_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'ready_for_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'guillotine_first_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'offset_printing') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'guillotine_first_cut') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'pre_press') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'in_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'pre_press') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'in_storage') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('manager', 'completed') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('manager', 'ready_for_delivery') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'workshop') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'completed') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'workshop_revision') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'visto_bueno') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('manager', 'pre_press') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'offset_printing') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'workshop_revision') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'offset_printing') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('admin', 'outsourced') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('hr_manager', 'pre_press') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'digital_printing') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('supervisor', 'workshop') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('hr_manager', 'visto_bueno') ON CONFLICT DO NOTHING;
INSERT INTO public."ot_role_transitions" ("role", "to_status") VALUES ('technician', 'digital_printing') ON CONFLICT DO NOTHING;

-- movement_types: 5 filas
INSERT INTO public."movement_types" ("code", "label", "direction", "requires_ot", "active", "sort_order") VALUES ('consumption', 'Consumo en OT', 'out', 't', 't', '2') ON CONFLICT DO NOTHING;
INSERT INTO public."movement_types" ("code", "label", "direction", "requires_ot", "active", "sort_order") VALUES ('adjustment_out', 'Ajuste en contra', 'out', 'f', 't', '4') ON CONFLICT DO NOTHING;
INSERT INTO public."movement_types" ("code", "label", "direction", "requires_ot", "active", "sort_order") VALUES ('return_to_stock', 'Devolución a bodega', 'in', 'f', 't', '5') ON CONFLICT DO NOTHING;
INSERT INTO public."movement_types" ("code", "label", "direction", "requires_ot", "active", "sort_order") VALUES ('purchase', 'Compra recibida', 'in', 'f', 't', '1') ON CONFLICT DO NOTHING;
INSERT INTO public."movement_types" ("code", "label", "direction", "requires_ot", "active", "sort_order") VALUES ('adjustment_in', 'Ajuste a favor', 'in', 'f', 't', '3') ON CONFLICT DO NOTHING;

-- app_settings: 2 filas
INSERT INTO public."app_settings" ("key", "value", "updated_at") VALUES ('cost_overrun_threshold_pct', '15', '2026-07-05 14:55:07.786966+00') ON CONFLICT DO NOTHING;
INSERT INTO public."app_settings" ("key", "value", "updated_at") VALUES ('weekend_shift_rotation', '[]', '2026-11-13 19:48:21.21707+00') ON CONFLICT DO NOTHING;

-- leave_policies: 7 filas
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('653b498b-17d7-41b6-b957-dc0f841cc75e', 'vacation', 'Vacation', 'Standard vacation accrual', '80.00', '8.00', '200.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('8cc3c634-a296-46b4-96f7-da61e9ecd664', 'sick', 'Sick', 'Standard sick leave accrual', '40.00', '4.00', '80.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('fcd6a9e6-6a93-4b15-ba88-b60cc66830f9', 'personal', 'Personal', 'Personal leave', '0.00', '0.00', '40.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('7953a022-17c7-459e-b4f7-caf9eb3c208e', 'maternity', 'Maternity', 'Maternity leave', '0.00', '0.00', '0.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('4de71b49-e4f8-4f9e-beb0-625f8be2c477', 'paternity', 'Paternity', 'Paternity leave', '0.00', '0.00', '0.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('0f01efc7-2d0d-4f2c-870c-04fc5e2c47a9', 'unpaid', 'Unpaid', 'Unpaid leave (no accrual)', '0.00', '0.00', '0.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;
INSERT INTO public."leave_policies" ("id", "leave_type", "name", "description", "initial_balance_hours", "accrual_rate_per_month", "max_balance_hours", "is_active", "created_at", "updated_at") VALUES ('200a06fe-26ca-4601-8a7f-fbf10db5a664', 'other', 'Other', 'Other leave types', '0.00', '0.00', '0.00', 't', '2026-02-22 15:17:04.617815+00', '2026-02-22 15:17:04.617815+00') ON CONFLICT DO NOTHING;

-- hr_data_retention_policies: 7 filas
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('ab2b7116-bff4-4de3-8eee-ddf4cdb7f21f', 'hr_compliance_access_logs', '2190', 'delete', 't', 'Retain 6 years of access logs, then purge.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('13c032ed-dbf1-45e0-9094-e1d765ad72e6', 'hr_sensitive_audit_log', '2555', 'redact', 't', 'Retain audit metadata 7 years; redact payload after retention.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('59195454-234b-4a71-a74a-f8b37a01195d', 'hr_documents', '3650', 'archive', 't', 'Archive HR documents older than 10 years unless legal hold is required externally.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('6c0292a8-6451-4794-a74d-3a9ed4d9e993', 'employment_contracts', '3650', 'report_only', 't', 'Review contract retention before archival/deletion.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('fae6958d-704f-4a8a-81b5-cdafef887a89', 'compensation_rates', '3650', 'report_only', 't', 'Review compensation retention before archival/deletion.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('c6b6f469-bcd9-420f-b869-50d53183bb51', 'leave_requests', '2555', 'report_only', 't', 'Review leave records retention before archival/deletion.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;
INSERT INTO public."hr_data_retention_policies" ("id", "table_name", "retention_days", "enforcement_action", "is_active", "notes", "created_at", "updated_at") VALUES ('dbbbdddf-ceae-4721-a430-7141d70eb6d6', 'employee_incentives', '2555', 'report_only', 't', 'Review incentive retention before archival/deletion.', '2026-02-24 23:41:58.71702+00', '2026-02-24 23:41:58.71702+00') ON CONFLICT DO NOTHING;

-- scheduling_cost_models: 1 filas
INSERT INTO public."scheduling_cost_models" ("id", "name", "is_active", "cost_weight", "rating_weight", "skill_weight", "overtime_multiplier_50", "overtime_multiplier_100", "night_shift_multiplier", "weekend_multiplier", "minimum_hourly_rate", "maximum_hourly_rate", "rounding_increment", "prefer_lower_cost", "created_at", "updated_at") VALUES ('b06f62e7-99d2-443c-a014-ff05f08f9c63', 'Default Cost Model', 't', '1.00', '0.00', '0.00', NULL, NULL, NULL, NULL, NULL, NULL, '0.01', 't', '2026-02-23 23:00:19.813543+00', '2026-07-26 01:09:40.186079+00') ON CONFLICT DO NOTHING;

-- supplier_categories: 10 filas
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('4bc419f4-a68e-4c03-96f7-d46b10ca7f71', 'Tintas', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('09c37cb2-1604-4c7c-b6ab-e40376954ca1', 'Papeles y cartulinas', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('f7dca30a-a597-4f46-b253-218bb5a8ca9d', 'Planchas CTP', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('785d79aa-666f-411f-a8d4-044b967efcec', 'Barnices y adhesivos', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('271e06f6-f98c-441d-848f-e545ea02a3b3', 'Químicos / limpieza de máquinas', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('065f3cad-79e6-4ccc-abdd-7ca4328fa724', 'Repuestos y mantención', 'material', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('f481b37b-1413-480a-aecf-dc8882085526', 'Terminaciones y acabados', 'service', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('1a459924-2ff7-4347-a436-a5126db04745', 'Servicios tercerizados', 'service', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('8f71e65a-5c4f-4e71-b12f-8c5ff1d2ea42', 'Limpieza de oficinas', 'service', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;
INSERT INTO public."supplier_categories" ("id", "name", "kind", "created_at") VALUES ('7daf5dc4-eb0a-4e94-99d0-c26cc6d59119', 'Logística y transporte', 'service', '2026-07-05 01:06:28.19538+00') ON CONFLICT DO NOTHING;

COMMIT;
