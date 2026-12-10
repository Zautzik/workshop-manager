# B4 — Qué puede ver y hacer cada rol

B4 de [plan.md](../plan.md), 2026-11-30 / 12-01. Tres puertas, medidas por
separado:

| Puerta | Qué la decide | Cómo se mide |
|---|---|---|
| Pantallas | `<ProtectedRoute allowedRoles>` y el menú | `node scripts/role-matrix.mjs` → [matriz-roles.md](matriz-roles.md) |
| API | `requireAuth([...])` en cada ruta (+ `hasRole` adentro) | el mismo script; `--check` falla si aparece algo nuevo |
| **Base, directo desde el navegador** | RLS + permisos de `anon`/`authenticated` | `node scripts/check-role-access.mjs` (sólo el stack local; todo se deshace) |

La tercera es la que importa: el navegador tiene el token real de Supabase del
usuario, y con él cualquiera puede consultar la base desde la consola, haya o
no una pantalla para eso.

## Lo que se encontró

### 1. Directo contra la base (puerta 3)

Medido rol por rol, cada tabla y vista: lee / actualiza / borra.

- **Bien:** el libro de costos (`ot_cost_lines`), el catálogo de costos, el
  resumen de costos y las finanzas de la OT eran invisibles para vendedor y
  técnico; contratos, sueldos, licencias y documentos de RR.HH., sólo admin y
  hr_manager; los teléfonos y correos de `employees`, cerrados por columna.
- **Mal:** cualquier rol con sesión —técnico y vendedor incluidos— podía leer
  el costo de cada lote y de cada movimiento de stock, el costo ponderado del
  material, el **costo presupuestado de cada operación de cada OT**, el total
  de cada compra y de cada factura de proveedor, y el **monto de cada factura
  de venta**. Los teléfonos del personal que `employees` esconde salían igual
  por `capture_events` y `whatsapp_production_logs`. Y cualquier rol podía
  **borrar** los programas de mantención, sus tareas y el catálogo de
  habilidades.
- **Clave:** el navegador **no lee ninguna tabla**. Todas las pantallas cargan
  por la API (con la llave de servicio). Lo único que hace contra la base es
  Realtime (escuchar cambios para refrescar) en 13 tablas y `notifications`.

**Arreglo:** migración `20261130120000_el_navegador_solo_escucha.sql` — fuera
todo permiso directo de `anon`/`authenticated` salvo la lectura de lo que se
escucha (que queda exactamente como estaba), sin escritura en ninguna, y lo
que creen migraciones futuras nace cerrado. Medido después, en local:

- ninguna tabla que no se escucha es legible por ningún rol; ningún rol puede
  escribir nada;
- las 14 que se escuchan muestran a cada rol exactamente las mismas filas que
  antes;
- un evento de Realtime llega igual a un admin, y el mismo token leyendo
  `sales_invoices` directo recibe *permission denied* (42501);
- queda legible para todos `employees.hire_date` (fecha de ingreso; tabla
  escuchada, no se tocó a propósito).

**Estado:** aplicada en local; **la nube espera aprobación.**

### 2. La API (puerta 2)

297 manejadores. Los que dan dinero o RR.HH. a técnico o vendedor:

- **Un técnico recibía dinero** en 5 rutas que sí puede usar: costo de lotes
  (`inventory/lots`, `lots/[id]`), de movimientos (`inventory/movements`), de
  ítems (`inventory/items`), y energía/mantención/depreciación de máquinas
  (`machines/[id]`). **Arreglado**: `src/lib/money-visibility.ts` saca los
  campos de dinero (a cualquier profundidad) para quien no ve dinero; probado
  ruta por ruta contra la base (`src/__tests__/dinero-por-rol.test.ts`): el
  técnico no recibe ni uno, el supervisor los sigue recibiendo.
- **Tres rutas eran todo dinero y abiertas a todos**: catálogo de costos, costo
  del material y el modelo de costo del programador. **Cerradas** a quienes las
  usan (las pantallas que las llaman ya eran sólo de esos roles).
- Las rutas de personas devuelven a todos sólo nombre, código, área, estado y
  fecha de ingreso; pago y contacto, sólo admin/hr_manager. Bien.

### 3. Las pantallas (puerta 1)

76 pantallas, ver [matriz-roles.md](matriz-roles.md). Son comodidad, no
seguridad: lo que muestran lo cuida la API.

## Pendiente — decisiones del dueño

1. ~~**¿El vendedor ve costos?**~~ **Decidido 2026-12-02: sí.** El cotizador
   sigue calculando el costo en el navegador; no hay nada que cambiar.
2. ~~**Migración a la nube:** `20261130120000`~~ aplicada en la nube el 2026-12-01.

## Pendiente — lo que sólo puedes hacer tú

Crear en staging una cuenta por rol (Administración → Usuarios; cada persona
pone su contraseña) y recorrer sus pantallas. La lista de qué pantalla ve cada
rol está en [matriz-roles.md](matriz-roles.md); lo que hay que confirmar a
mano:

- **vendedor**: entra a Cotizaciones y Vistos buenos; no ve Analítica,
  Inventario ni Personas.
- **technician**: ve su trabajo y Planta en el teléfono; ningún monto en
  ninguna pantalla.
- **hr_manager**: Personas y sus pestañas; ni costos ni ventas.
- **abastecimiento** (2026-12-10, bodega + compras): sólo Inventario y
  Compras; ve costo de lote, OC y facturas de proveedor; no ve cotizaciones,
  costo ni margen de OT. No ajusta stock por su cuenta (403: lo aprueba un
  admin). Probado en `abastecimiento.test.ts`; en la base, idéntico a vendedor.
- **supervisor / manager**: lo de operación; Analítica de costos sólo manager.
- Con cada uno, abrir la consola del navegador no debe permitir leer
  `sales_invoices` (después de la migración).
