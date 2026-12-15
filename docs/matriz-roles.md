# Matriz de roles — pantallas y API

Generado por `node scripts/role-matrix.mjs` desde el código (B4 de [plan.md](../plan.md)). No editar a mano.

Lo que el navegador puede hacer directo contra la base (la otra puerta) se mide con
`node scripts/check-role-access.mjs`; el resultado está en [b4-roles.md](b4-roles.md).

## Rutas de dinero o RR.HH. abiertas a vendedor o técnico (6)

| Ruta | Método | Roles | Revisada |
|---|---|---|---|
| `/api/cost-catalog` | GET | admin, manager, supervisor, vendedor | decisión del dueño: el vendedor cotiza y hoy ve el costo (ver b4-roles.md) |
| `/api/employees` | GET | todos los roles (parte sólo para: admin, hr_manager) | sí — sin pago ni datos de contacto salvo admin/hr_manager |
| `/api/employees/[id]` | GET | todos los roles (parte sólo para: admin, hr_manager) | sí — sin pago ni datos de contacto salvo admin/hr_manager |
| `/api/employees/[id]/skills` | GET | todos los roles | sí — habilidades, no dinero |
| `/api/inventory/material-cost` | GET | admin, manager, supervisor, vendedor | decisión del dueño: el vendedor cotiza y hoy ve el costo (ver b4-roles.md) |
| `/api/workers` | GET | todos los roles (parte sólo para: admin, hr_manager) | sí — sin pago salvo admin/hr_manager |

## Pantallas (76)

`<ProtectedRoute allowedRoles>` — comodidad, no seguridad: los datos los cuida la API.

| Pantalla | Roles |
|---|---|
| `/` | todos los roles |
| `/administracion` | según el menú (navigation.ts) |
| `/administracion/diagnostics` | admin |
| `/administracion/flujo-ot` | admin |
| `/administracion/integrations` | admin, manager, supervisor |
| `/administracion/notifications` | admin, supervisor, manager, hr_manager |
| `/administracion/settings` | admin |
| `/administracion/users` | admin |
| `/analitica` | según el menú (navigation.ts) |
| `/analitica/calibracion` | admin, manager, supervisor |
| `/analitica/costos` | admin, manager |
| `/analitica/dashboard` | admin, manager |
| `/analitica/maquinas` | admin, manager |
| `/analitica/nomina` | admin, manager |
| `/analitica/rendimiento` | → /analitica/dashboard (admin, manager) |
| `/analitica/rentabilidad` | admin, manager |
| `/analitica/tendencias` | admin, manager |
| `/calidad` | según el menú (navigation.ts) |
| `/calidad/certificaciones` | admin, manager, supervisor |
| `/calidad/expediente` | admin, manager, supervisor |
| `/calidad/recall` | admin, manager, supervisor |
| `/calidad/retencion` | admin, manager, supervisor |
| `/calidad/retiro` | admin, manager, supervisor |
| `/calidad/trazabilidad` | admin, manager, supervisor |
| `/comercial` | según el menú (navigation.ts) |
| `/comercial/clientes` | admin, supervisor, manager |
| `/comercial/cotizaciones` | admin, manager, supervisor, vendedor |
| `/comercial/despachos` | admin, manager, supervisor |
| `/comercial/pipeline` | admin, manager |
| `/documentos/cotizacion/[id]` | todos los roles |
| `/equipos` | según el menú (navigation.ts) |
| `/equipos/carga` | admin, manager, supervisor |
| `/equipos/economia` | admin, manager, supervisor |
| `/equipos/etiquetas` | admin, manager, supervisor |
| `/equipos/historial` | admin, manager, supervisor |
| `/equipos/lectura` | → /equipos (según el menú (navigation.ts)) |
| `/equipos/lectura/[id]` | admin, manager, supervisor, technician |
| `/equipos/lectura/[id]/contador` | admin, manager, supervisor, technician |
| `/equipos/mantenciones` | → /equipos (según el menú (navigation.ts)) |
| `/equipos/mantenciones/[id]` | admin, manager, supervisor, technician |
| `/equipos/maquinas` | admin, manager, supervisor |
| `/equipos/mecanica` | admin, manager, supervisor |
| `/equipos/ordenes` | admin, manager, supervisor |
| `/home` | admin, manager, supervisor, hr_manager |
| `/legal/privacidad` | todos los roles |
| `/login` | todos los roles |
| `/m/[token]` | todos los roles |
| `/operaciones` | según el menú (navigation.ts) |
| `/operaciones/calendar` | admin, supervisor, manager, hr_manager |
| `/operaciones/captures` | admin, manager, supervisor |
| `/operaciones/compras` | admin, manager, supervisor, abastecimiento |
| `/operaciones/escanear` | admin, manager, supervisor, technician |
| `/operaciones/hoja-produccion` | admin, supervisor, manager |
| `/operaciones/inventario` | admin, manager, supervisor, abastecimiento |
| `/operaciones/kanban` | admin, supervisor, manager |
| `/operaciones/lotes` | → /operaciones/inventario (admin, manager, supervisor, abastecimiento) |
| `/operaciones/ordenes-en-proceso` | admin, supervisor, manager |
| `/operaciones/planta` | admin, supervisor, manager |
| `/operaciones/pre-prensa` | admin, supervisor, manager |
| `/operaciones/proveedores` | todos los roles |
| `/operaciones/whatsapp` | admin, supervisor, manager |
| `/operaciones/whatsapp/operator` | admin, supervisor, manager, technician |
| `/personas` | según el menú (navigation.ts) |
| `/personas/capacitacion` | → /personas/talento (admin, hr_manager, supervisor) |
| `/personas/certificaciones` | → /personas/talento (admin, hr_manager, supervisor) |
| `/personas/consola` | admin, hr_manager, supervisor |
| `/personas/contratos` | → /personas/consola (admin, hr_manager, supervisor) |
| `/personas/empleados` | → /personas/consola (admin, hr_manager, supervisor) |
| `/personas/habilidades` | → /personas/talento (admin, hr_manager, supervisor) |
| `/personas/incentivos` | → /personas/talento (admin, hr_manager, supervisor) |
| `/personas/licencias` | → /personas/consola (admin, hr_manager, supervisor) |
| `/personas/nomina` | → /personas/consola (admin, hr_manager, supervisor) |
| `/personas/talento` | admin, hr_manager, supervisor |
| `/supervisor` | todos los roles |
| `/supply` | todos los roles |
| `/track/[token]` | todos los roles |

## API (302 manejadores)

| Ruta | Método | Roles |
|---|---|---|
| `/api/access/permission-templates` | GET | admin, hr_manager, manager |
| `/api/access/permission-templates` | PATCH | admin, hr_manager |
| `/api/access/permission-templates` | POST | admin, hr_manager |
| `/api/admin/diagnostics` | GET | admin |
| `/api/admin/movement-types` | GET | admin, manager, supervisor, abastecimiento |
| `/api/admin/movement-types/[code]` | PATCH | admin |
| `/api/admin/role-transitions` | GET | admin |
| `/api/admin/role-transitions` | PUT | admin |
| `/api/admin/stats` | GET | admin, manager |
| `/api/admin/users` | DELETE | admin |
| `/api/admin/users` | GET | admin |
| `/api/admin/users` | PATCH | admin |
| `/api/admin/users` | POST | admin |
| `/api/admin/users/password` | POST | admin |
| `/api/analytics/cost-variance` | GET | admin, manager, supervisor |
| `/api/analytics/cost-variance` | POST | admin, manager, supervisor |
| `/api/analytics/labor-by-person` | GET | admin, manager, supervisor |
| `/api/analytics/labor-margin` | GET | admin, manager, supervisor |
| `/api/analytics/maqueta-load` | GET | admin, manager |
| `/api/analytics/merma` | GET | admin, manager, supervisor |
| `/api/analytics/press-hour` | GET | admin, manager, supervisor |
| `/api/analytics/resumen` | GET | admin, manager |
| `/api/analytics/trends` | GET | admin, manager |
| `/api/attachments/[id]` | DELETE | admin, supervisor, manager |
| `/api/attachments/[id]/download` | GET | todos los roles |
| `/api/attachments/upload` | POST | admin, supervisor, manager |
| `/api/auth/[...nextauth]` | GET | pública (token o firma) |
| `/api/auth/[...nextauth]` | POST | pública (token o firma) |
| `/api/captures` | GET | admin, manager, supervisor |
| `/api/captures/preview-move` | POST | admin, manager, supervisor |
| `/api/captures/review` | POST | admin, manager, supervisor |
| `/api/certifications` | GET | admin, manager, supervisor |
| `/api/clients` | GET | todos los roles |
| `/api/clients` | POST | supervisor, admin, manager |
| `/api/clients/[id]` | DELETE | admin |
| `/api/clients/[id]` | GET | todos los roles |
| `/api/clients/[id]` | PATCH | supervisor, admin, manager |
| `/api/cost-alerts` | GET | admin, manager, supervisor |
| `/api/cost-alerts` | PATCH | admin, manager |
| `/api/cost-catalog` | GET | admin, manager, supervisor, vendedor |
| `/api/cost-catalog` | POST | admin, manager, supervisor |
| `/api/cost-catalog/[id]` | DELETE | admin, manager, supervisor |
| `/api/cost-catalog/[id]` | PATCH | admin, manager, supervisor |
| `/api/cron/maintenance-due-check` | GET | pública (token o firma) |
| `/api/dies` | GET | admin, manager, supervisor, vendedor |
| `/api/dies` | POST | admin, manager, supervisor |
| `/api/dispatch-guides` | GET | admin, manager, supervisor |
| `/api/dispatch-guides` | POST | admin, manager, supervisor |
| `/api/dispatch-guides/[id]` | DELETE | admin, manager, supervisor |
| `/api/dispatch-guides/[id]` | PATCH | admin, manager, supervisor |
| `/api/dte/status` | GET | admin, manager |
| `/api/employees` | GET | todos los roles (parte sólo para: admin, hr_manager) |
| `/api/employees` | POST | supervisor, admin, hr_manager |
| `/api/employees/[id]` | DELETE | supervisor, admin, hr_manager |
| `/api/employees/[id]` | GET | todos los roles (parte sólo para: admin, hr_manager) |
| `/api/employees/[id]` | PUT | supervisor, admin, hr_manager |
| `/api/employees/[id]/compensation` | PATCH | admin, hr_manager |
| `/api/employees/[id]/contract` | PATCH | admin, hr_manager |
| `/api/employees/[id]/cost-timeline` | GET | admin, hr_manager |
| `/api/employees/[id]/skills` | GET | todos los roles |
| `/api/employees/skills` | DELETE | admin, supervisor, hr_manager |
| `/api/employees/skills` | POST | admin, supervisor, hr_manager |
| `/api/employees/skills` | PUT | admin, supervisor, hr_manager |
| `/api/equipment-investments` | PATCH | admin, manager |
| `/api/equipment-investments` | POST | admin, manager |
| `/api/estimator/calibration-proposals` | GET | admin, manager, supervisor |
| `/api/estimator/calibration-proposals` | POST | admin, manager, supervisor |
| `/api/estimator/calibration-proposals/[id]` | PATCH | admin, manager, supervisor |
| `/api/health` | GET | pública (token o firma) |
| `/api/hr/contracts` | GET | admin, hr_manager |
| `/api/hr/skill-certifications` | GET | admin, supervisor, hr_manager |
| `/api/inbox` | GET | todos los roles |
| `/api/incentives` | GET | admin, hr_manager |
| `/api/incentives` | POST | admin, hr_manager |
| `/api/incentives/[id]` | DELETE | admin, hr_manager |
| `/api/incentives/[id]` | PATCH | admin, hr_manager |
| `/api/integrations/connectors` | GET | admin, manager, supervisor |
| `/api/integrations/connectors` | PATCH | admin |
| `/api/integrations/connectors` | POST | admin |
| `/api/inventory/by-paper` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/inventory/counts` | GET | admin, manager, supervisor, abastecimiento |
| `/api/inventory/counts` | POST | admin, supervisor, abastecimiento |
| `/api/inventory/counts/[id]` | PATCH | admin |
| `/api/inventory/import/commit` | POST | admin, supervisor, manager, abastecimiento |
| `/api/inventory/import/preview` | POST | admin, supervisor, manager, abastecimiento |
| `/api/inventory/items` | DELETE | admin, manager |
| `/api/inventory/items` | GET | todos los roles |
| `/api/inventory/items` | PATCH | admin, supervisor, manager, abastecimiento |
| `/api/inventory/items` | POST | admin, supervisor, manager, abastecimiento |
| `/api/inventory/levels` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/inventory/lots` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/inventory/lots` | POST | admin, supervisor, manager, abastecimiento |
| `/api/inventory/low-stock` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/inventory/material-cost` | GET | admin, manager, supervisor, vendedor |
| `/api/inventory/movements` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/inventory/reconciliation` | GET | admin, manager, supervisor, abastecimiento |
| `/api/inventory/reconciliation` | POST | admin, manager, supervisor, abastecimiento |
| `/api/inventory/similar` | GET | admin, manager, supervisor, vendedor |
| `/api/inventory/stock` | GET | todos los roles |
| `/api/inventory/transactions` | POST | admin, supervisor, manager, abastecimiento |
| `/api/leave-requests` | GET | admin, hr_manager, supervisor |
| `/api/leave-requests` | POST | admin, hr_manager, supervisor |
| `/api/lots/[id]` | GET | admin, manager, supervisor, technician, abastecimiento |
| `/api/lots/[id]` | PATCH | admin, manager, supervisor, abastecimiento |
| `/api/lots/reserve` | DELETE | admin, manager, supervisor |
| `/api/lots/reserve` | POST | admin, manager, supervisor, vendedor |
| `/api/lots/scan` | POST | admin, manager, supervisor, technician |
| `/api/machine-costs` | PATCH | admin, manager |
| `/api/machine-costs` | POST | admin, manager |
| `/api/machine-parts` | DELETE | admin, supervisor |
| `/api/machine-parts` | GET | admin, supervisor, manager, technician |
| `/api/machine-parts` | PATCH | admin, supervisor, manager, technician |
| `/api/machine-parts` | POST | admin, supervisor, manager |
| `/api/machine-parts/calibration` | GET | admin, manager, supervisor |
| `/api/machine-parts/purchase-request` | POST | admin, supervisor, manager |
| `/api/machine-parts/template` | GET | admin, supervisor, manager |
| `/api/machine-parts/template` | POST | admin, supervisor, manager |
| `/api/machine-supplies` | DELETE | admin, supervisor, manager |
| `/api/machine-supplies` | GET | admin, supervisor, manager, technician |
| `/api/machine-supplies` | POST | admin, supervisor, manager |
| `/api/machine-systems` | GET | admin, supervisor, manager, technician |
| `/api/machine-systems` | POST | admin, supervisor |
| `/api/machines` | GET | todos los roles |
| `/api/machines` | POST | supervisor, admin |
| `/api/machines/[id]` | DELETE | supervisor, admin |
| `/api/machines/[id]` | GET | todos los roles |
| `/api/machines/[id]` | PATCH | supervisor, admin |
| `/api/machines/[id]/ajuste` | GET | admin, supervisor, manager |
| `/api/machines/[id]/competency` | DELETE | admin, supervisor, manager |
| `/api/machines/[id]/competency` | GET | admin, supervisor, manager |
| `/api/machines/[id]/competency` | POST | admin, supervisor, manager |
| `/api/machines/[id]/competency/template` | GET | admin, supervisor, manager |
| `/api/machines/[id]/competency/template` | POST | admin, supervisor, manager |
| `/api/machines/[id]/training-path` | GET | admin, supervisor, manager, technician |
| `/api/machines/[id]/training-path` | PATCH | admin, supervisor, manager, technician |
| `/api/machines/[id]/training-path` | POST | admin, supervisor, manager |
| `/api/machines/[id]/usage` | GET | admin, supervisor, manager, technician |
| `/api/machines/[id]/usage` | POST | admin, supervisor, manager, technician |
| `/api/machines/activity` | GET | admin, manager, supervisor, technician |
| `/api/machines/economics` | GET | admin, manager, supervisor |
| `/api/machines/etiquetas` | GET | admin, manager, supervisor |
| `/api/maintenance/checklists` | DELETE | supervisor, admin |
| `/api/maintenance/checklists` | GET | todos los roles |
| `/api/maintenance/checklists` | PATCH | supervisor, admin |
| `/api/maintenance/checklists` | POST | supervisor, admin |
| `/api/maintenance/downtime` | GET | todos los roles |
| `/api/maintenance/schedules` | GET | admin, supervisor, manager, technician |
| `/api/maintenance/schedules` | POST | admin, supervisor, manager |
| `/api/maintenance/work-orders` | GET | todos los roles |
| `/api/maintenance/work-orders` | POST | admin, supervisor, manager |
| `/api/maintenance/work-orders/[id]` | PATCH | admin, supervisor, manager, technician |
| `/api/maintenance/work-orders/[id]/aprobar-avance` | POST | admin, manager, supervisor |
| `/api/maquina/[token]` | GET | pública (token o firma) |
| `/api/maquina/[token]/ordenes/[orderId]` | PATCH | pública (token o firma) |
| `/api/notifications` | GET | todos los roles |
| `/api/notifications` | PATCH | todos los roles |
| `/api/notifications` | POST | todos los roles |
| `/api/ot-schedule` | GET | supervisor, admin, manager |
| `/api/ot-schedule` | POST | supervisor, admin |
| `/api/ot-schedule/[id]` | DELETE | supervisor, admin |
| `/api/ot-schedule/[id]` | PATCH | supervisor, admin |
| `/api/ot-schedule/week` | GET | supervisor, admin, manager |
| `/api/ot-schedule/week/publish` | POST | supervisor, admin, manager |
| `/api/ot-templates` | GET | todos los roles |
| `/api/ot-templates` | POST | supervisor, admin |
| `/api/ots` | GET | todos los roles |
| `/api/ots` | POST | supervisor, admin |
| `/api/ots/[id]` | GET | admin, manager, supervisor, vendedor |
| `/api/ots/[id]` | PATCH | supervisor, admin |
| `/api/ots/[id]/approval` | GET | todos los roles |
| `/api/ots/[id]/approval` | POST | supervisor, admin |
| `/api/ots/[id]/approvals` | GET | admin, manager, supervisor, vendedor |
| `/api/ots/[id]/approvals` | POST | admin, manager, supervisor, vendedor |
| `/api/ots/[id]/cancel` | GET | admin, supervisor, manager |
| `/api/ots/[id]/cancel` | POST | admin, supervisor, manager |
| `/api/ots/[id]/cost-analysis` | GET | admin, manager, supervisor |
| `/api/ots/[id]/cost-corrections` | POST | admin, supervisor, manager |
| `/api/ots/[id]/cost-corrections/[lineId]/reverse` | POST | admin, supervisor |
| `/api/ots/[id]/die` | POST | admin, manager, supervisor |
| `/api/ots/[id]/diseno` | POST | admin, manager, supervisor |
| `/api/ots/[id]/dossier` | GET | admin, manager, supervisor |
| `/api/ots/[id]/history` | GET | admin, manager, supervisor |
| `/api/ots/[id]/image` | DELETE | admin, supervisor, manager |
| `/api/ots/[id]/image` | POST | admin, supervisor, manager |
| `/api/ots/[id]/maquetas` | GET | admin, manager, supervisor |
| `/api/ots/[id]/maquetas` | POST | admin, manager, supervisor |
| `/api/ots/[id]/operations` | GET | todos los roles |
| `/api/ots/[id]/paper-issue` | GET | admin, supervisor, manager |
| `/api/ots/[id]/requirements` | GET | admin, manager, supervisor |
| `/api/ots/[id]/requirements` | PUT | admin, manager, supervisor |
| `/api/ots/[id]/share` | POST | admin, supervisor, manager, vendedor |
| `/api/ots/[id]/split` | POST | admin, supervisor, manager |
| `/api/ots/[id]/stage-reports` | GET | todos los roles |
| `/api/ots/[id]/stage-reports` | PATCH | admin, supervisor, manager, technician |
| `/api/ots/[id]/transition` | POST | admin, supervisor, manager |
| `/api/ots/bulk-transition` | POST | admin, supervisor, manager |
| `/api/ots/cost-summary` | GET | admin, manager, supervisor |
| `/api/ots/cost-summary` | POST | admin, manager, supervisor |
| `/api/ots/cycle-analytics` | GET | admin, manager, supervisor |
| `/api/ots/fulfillment` | GET | admin, manager, supervisor |
| `/api/ots/generate-number` | GET | supervisor, admin |
| `/api/ots/history` | GET | todos los roles |
| `/api/ots/open-passes` | GET | todos los roles |
| `/api/ots/pre-press` | GET | admin, manager, supervisor |
| `/api/planificacion` | GET | supervisor, admin, manager |
| `/api/planta/live` | GET | admin, manager, supervisor, technician |
| `/api/purchases` | GET | admin, manager, supervisor, abastecimiento |
| `/api/purchases` | POST | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]` | DELETE | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]` | GET | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]` | PATCH | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/invoices` | GET | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/invoices` | POST | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/invoices/[invoiceId]` | PATCH | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/issue` | POST | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/receive` | POST | admin, manager, supervisor, abastecimiento |
| `/api/purchases/[id]/void` | POST | admin, manager |
| `/api/purchases/reports` | GET | admin, manager, supervisor, abastecimiento |
| `/api/reads/[name]` | GET | todos los roles |
| `/api/recall` | GET | admin, manager, supervisor |
| `/api/recall/hacia-atras` | GET | admin, manager, supervisor |
| `/api/reporting/snapshots` | GET | admin, supervisor, manager |
| `/api/reporting/snapshots` | POST | admin |
| `/api/retention` | GET | admin, manager, supervisor |
| `/api/sales-invoices` | GET | admin, manager, supervisor |
| `/api/sales-invoices` | POST | admin, manager, supervisor |
| `/api/sales-invoices/[id]` | DELETE | admin, manager, supervisor |
| `/api/sales-invoices/[id]` | PATCH | admin, manager, supervisor |
| `/api/sales-invoices/[id]/dte` | GET | admin, manager, supervisor |
| `/api/sales-invoices/[id]/dte` | POST | admin, manager |
| `/api/scheduling-cost-models` | GET | admin, manager, supervisor |
| `/api/scheduling-cost-models` | PATCH | admin, supervisor, manager |
| `/api/scheduling-cost-models` | POST | admin, supervisor, manager |
| `/api/search/advanced` | GET | admin, supervisor, manager, hr_manager |
| `/api/search/saved` | DELETE | todos los roles |
| `/api/search/saved` | GET | todos los roles |
| `/api/search/saved` | PATCH | todos los roles |
| `/api/search/saved` | POST | todos los roles |
| `/api/shift-patterns` | GET | admin, supervisor, manager |
| `/api/shift-patterns` | PUT | admin, supervisor |
| `/api/shift-rotations` | DELETE | admin, supervisor |
| `/api/shift-rotations` | GET | admin, supervisor, manager |
| `/api/shift-rotations` | PUT | admin, supervisor |
| `/api/shift-rotations/generate` | POST | admin, supervisor |
| `/api/shifts` | GET | todos los roles |
| `/api/skills` | GET | todos los roles |
| `/api/skills` | POST | admin, hr_manager |
| `/api/skills/[id]` | DELETE | admin, hr_manager |
| `/api/skills/[id]` | GET | todos los roles |
| `/api/skills/[id]` | PUT | admin, hr_manager |
| `/api/skills/accrual` | GET | admin, supervisor, manager, hr_manager |
| `/api/skills/accrual` | POST | admin, supervisor, manager, hr_manager |
| `/api/skills/dependencies` | GET | todos los roles |
| `/api/skills/dependencies` | POST | admin, hr_manager |
| `/api/skills/proficiency-levels` | DELETE | admin, hr_manager |
| `/api/skills/proficiency-levels` | GET | todos los roles |
| `/api/skills/proficiency-levels` | POST | admin, hr_manager |
| `/api/skills/seed-crafts` | POST | admin |
| `/api/skills/tree` | GET | todos los roles |
| `/api/skills/worker-qualifications` | GET | todos los roles |
| `/api/supplier-categories` | GET | todos los roles |
| `/api/supplier-categories` | POST | admin, manager, supervisor |
| `/api/suppliers` | DELETE | admin, manager, supervisor, abastecimiento |
| `/api/suppliers` | GET | admin, manager, supervisor, abastecimiento |
| `/api/suppliers` | PATCH | admin, manager, supervisor, abastecimiento |
| `/api/suppliers` | POST | admin, manager, supervisor, abastecimiento |
| `/api/track/[token]` | GET | pública (token o firma) |
| `/api/track/[token]/approval` | POST | pública (token o firma) |
| `/api/training/articles` | GET | todos los roles |
| `/api/training/articles` | PATCH | admin, manager, hr_manager |
| `/api/training/articles` | POST | admin, manager, hr_manager |
| `/api/vistos-buenos` | GET | admin, manager, supervisor, vendedor |
| `/api/vistos-buenos` | POST | admin, manager, supervisor, vendedor |
| `/api/vistos-buenos/[id]` | PATCH | admin, manager, supervisor, vendedor |
| `/api/vistos-buenos/[id]/convert` | POST | admin, manager, supervisor, vendedor |
| `/api/vitals` | GET | admin, manager, supervisor |
| `/api/whatsapp/logs` | GET | todos los roles |
| `/api/whatsapp/logs` | POST | supervisor, admin, manager |
| `/api/whatsapp/logs/[id]` | GET | todos los roles |
| `/api/whatsapp/simulate` | GET | admin, supervisor, manager |
| `/api/whatsapp/simulate` | POST | admin, supervisor, manager |
| `/api/whatsapp/summary` | GET | todos los roles |
| `/api/whatsapp/warehouse/logs` | GET | todos los roles |
| `/api/whatsapp/warehouse/logs` | POST | admin, supervisor, manager |
| `/api/whatsapp/warehouse/logs/[id]` | GET | todos los roles |
| `/api/whatsapp/warehouse/qr` | POST | admin, supervisor, manager |
| `/api/whatsapp/warehouse/summary` | GET | todos los roles |
| `/api/whatsapp/warehouse/webhook` | GET | pública (token o firma) |
| `/api/whatsapp/warehouse/webhook` | POST | pública (token o firma) |
| `/api/whatsapp/webhook` | GET | pública (token o firma) |
| `/api/whatsapp/webhook` | POST | pública (token o firma) |
| `/api/worker-assignments` | DELETE | admin, supervisor, manager |
| `/api/worker-assignments` | GET | todos los roles |
| `/api/worker-assignments` | POST | admin, supervisor, manager |
| `/api/worker-assignments/[id]` | DELETE | admin, supervisor, manager |
| `/api/worker-assignments/[id]` | PATCH | admin, supervisor, manager |
| `/api/worker-stats` | GET | todos los roles |
| `/api/workers` | GET | todos los roles (parte sólo para: admin, hr_manager) |
| `/api/workers` | POST | supervisor, admin |
| `/api/workers/[id]` | DELETE | supervisor, admin |
| `/api/workers/[id]` | PATCH | supervisor, admin |
| `/api/workstations` | GET | todos los roles |
