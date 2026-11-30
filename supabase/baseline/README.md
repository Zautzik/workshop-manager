# Baseline — una base de producción vacía, igual a staging

C1 de [plan.md](../../plan.md). Las 220 migraciones no reconstruyen la base
(se cortan en la #20; ver [docs/backup-y-restauracion.md](../../docs/backup-y-restauracion.md) §3b).
Producción nace de esta foto de la estructura de staging, y desde ahí sigue con
las migraciones de siempre.

## Qué hay acá

| Archivo | Qué es | Cómo se hace |
|---|---|---|
| `00_roles.sql` | tiempos máximos por consulta de `anon`/`authenticated` | a mano |
| `01_schema.sql` | tablas, vistas, funciones, policies, publicación realtime | `build-baseline.mjs` (pg_dump de staging, byte a byte) |
| `01b_permissions.sql` | permisos exactos de staging | `build-baseline.mjs` (ver abajo) |
| `02_platform.sql` | buckets, reglas de storage, trabajos nocturnos | a mano |
| `03_config.sql` | la configuración del sistema: permisos por rol (46), tipos de movimiento, licencias, retención de datos, modelo de costo del programador, categorías de proveedor | `build-baseline.mjs` |
| `04_history.sql` | las 220 migraciones marcadas aplicadas | `build-baseline.mjs` |

**No trae datos del negocio** (clientes, máquinas, precios, personas, OTs):
eso es D2, con las planillas del dueño.

**Por qué `04_history.sql`:** producción queda con la misma historia que
staging, así que `supabase db push` sirve para las dos y una migración nueva
va primero a staging y después a producción, sin reescribir la historia de
nadie. Probado: `supabase migration list` empareja las 220 (0 por empujar).

**Por qué `01b_permissions.sql`:** una base Supabase nueva le da a
`anon`/`authenticated` todo objeto que se crea, y el dump nunca quita eso. Sin
este archivo la base salía MÁS abierta que staging en 14 tablas y 42 funciones
— `anon` podía ejecutar `calculate_monthly_payroll`. Ver
`scripts/lib/acl-reset.mjs`.

**Por qué `.gitattributes`:** algunas funciones de staging tienen finales de
línea de Windows dentro del cuerpo; git no debe convertirlos.

## El día que se crea producción

1. **Staging al día y dump fresco.** Toda migración del repo tiene que estar en
   staging (el generador lo exige):
   ```powershell
   powershell -File scripts/local-db-restore.ps1 -Refresh
   node scripts/build-baseline.mjs
   ```
   Si `01_schema.sql` cambió, revisá el diff antes de seguir.
2. **Crear el proyecto** en Supabase (plan de A1), región cercana a Chile.
   Anotá la contraseña de la base en el gestor de contraseñas, no en el repo.
3. **Aplicar** (Docker y el stack local arriba; corre psql desde ese contenedor).
   La contraseña va en una variable, no en el comando (no queda en el historial):
   ```powershell
   $env:PGPASSWORD = '<pw>'
   powershell -File scripts/apply-baseline.ps1 -DbUrl "postgresql://postgres@db.<ref>.supabase.co:5432/postgres"
   ```
   Se niega si la base ya tiene tablas o si es staging.
   **Riesgo conocido:** Supabase viene restringiendo quién es dueño de
   `storage.objects`. Si `02_platform` falla con *must be owner of table
   objects*, crear las 4 reglas de `ot-images` desde el panel (Storage →
   Policies) con el texto de `02_platform.sql`, y correr el resto del archivo
   (buckets y cron) sin esas líneas. El ensayo local, como `postgres`, pasó.
4. **Comparar con staging** (sólo lectura en las dos). Esta herramienta del
   CLI necesita la contraseña dentro de la URL; el script la pasa sin shell:
   ```powershell
   node scripts/compare-db-structure.mjs "postgresql://postgres:<pw>@db.<ref>.supabase.co:5432/postgres"
   Remove-Item Env:PGPASSWORD
   ```
   Tiene que decir *Idénticas en estructura y permisos* (columnas incluidas).
5. **Auditorías** con un `.env.local` que apunte a producción (en una carpeta
   aparte, no pises el tuyo): `check-anon-visibility` y `check-rls-drift`.
6. **Salud:** desplegar la app contra producción (C2) y `GET /api/health` → 200.
7. Desde acá: toda migración nueva, primero staging y después producción, cada
   una con su confirmación.

## Ensayo (2026-11-30)

En un segundo stack local vacío (puertos 553xx): baseline aplicado en 18 s sin
errores; comparación contra staging **3.559 objetos idénticos**, permisos
incluidos; las dos auditorías en verde; `/api/health` 200 contra esa base; las
220 migraciones emparejadas; las dos negativas de seguridad probadas (base con
tablas, y staging).
