# Datos maestros — cómo se cargan

D2 de [plan.md](../plan.md). Los datos reales del taller llegan en planillas,
una por lista, revisada y firmada por quien es dueño de esa lista. Un script
las revisa y escribe un solo SQL, que se ensaya antes de aplicarlo.

## Las seis planillas

| Planilla | Revisa y firma | Va a | Se reconoce por |
|---|---|---|---|
| `tarifas.xlsx` | Dueño / gerencia | catálogo de costos | la clave, o categoría + nombre |
| `clientes.xlsx` | Comercial | clientes | el RUT |
| `proveedores.xlsx` | Compras / bodega | proveedores | el nombre |
| `maquinas.xlsx` | Jefe de producción | máquinas | el nombre |
| `personal.xlsx` | RR.HH. / gerencia | personas, contrato y valor hora | el código |
| `troqueles.xlsx` | Jefe de producción | troqueles | el código |

Cada planilla trae una hoja **Instrucciones** con qué va en cada columna.

**Las tarifas vienen llenas a medias:** ya traen las ~20 filas que el
sistema usa para cotizar y costear (offset por colores, guillotina,
troquelado, terminaciones, plancha, tinta, mano de obra, gastos generales,
clic digital). Sólo falta el valor. Una fila sin valor no se carga y el
sistema usa su tarifa supuesta — la revisión lo avisa. **No cambies la
columna Clave** de esas filas.

**No están acá, a propósito:**
- **Usuarios y accesos:** se crean en la app (Administración → Usuarios). Cada
  persona pone su contraseña; nadie la escribe en una planilla.
- **Inventario y stock de apertura:** con el importador que ya existe
  (Inventario → Importar), que crea cada ítem con su lote de apertura al costo
  real. El stock que ya existe nunca se toca desde ahí.
- **Turnos, rotaciones y mantención:** tienen sus pantallas.

## Paso a paso

Las planillas llenas van en `datos-maestros/` (no entra a git: trae sueldos y
teléfonos, y el repositorio es público).

1. **Plantillas en blanco:**
   ```powershell
   npx tsx scripts/master-data.ts plantillas      # → datos-maestros/plantillas/
   ```
2. **Cada dueño llena la suya.** Se puede escribir como se escribe en Chile:
   `85.000`, `1.234,5`, `15-03-2024`, `sí`/`no`, RUT con o sin puntos, áreas
   y tipos sin tildes o en minúscula.
3. **Revisar** (se puede correr las veces que haga falta):
   ```powershell
   npx tsx scripts/master-data.ts revisar datos-maestros/clientes.xlsx
   ```
   Cada problema dice la fila y la columna. **ERROR** = esa fila no carga
   hasta corregirla. **aviso** = carga, pero falta algo (un cliente sin giro
   carga, pero no se le puede facturar).
4. **Generar el SQL** con todas las planillas juntas (el orden no importa; se
   carga primero lo que otro necesita: clientes antes que troqueles):
   ```powershell
   npx tsx scripts/master-data.ts sql datos-maestros/tarifas.xlsx datos-maestros/clientes.xlsx ...
   ```
   Si queda algún ERROR, no genera nada.
5. **Ensayar** contra la copia local (se deshace solo):
   ```powershell
   npm run db:dry-run -- datos-maestros/carga-<fecha>.sql
   ```
6. **Aplicar, con aprobación**, en una sola transacción (si algo falla, no
   queda nada a medias). Contra producción:
   ```powershell
   $env:PGPASSWORD = '<pw>'
   docker cp datos-maestros/carga-<fecha>.sql supabase_db_sgnbbatucphbqhahgczq:/tmp/carga.sql
   docker exec -e PGPASSWORD supabase_db_sgnbbatucphbqhahgczq psql "postgresql://postgres@db.<ref>.supabase.co:5432/postgres" -v ON_ERROR_STOP=1 -1 -f /tmp/carga.sql
   Remove-Item Env:PGPASSWORD
   ```

## Reglas de la carga

- **Cargar dos veces no duplica:** cada fila se busca por su clave; si está,
  se actualiza, si no, se crea.
- **Una celda en blanco no borra nada:** sólo se escribe lo que viene lleno.
  Para borrar un dato, en la app.
- **Una corrección es volver a cargar:** se corrige la planilla y se repite
  desde el paso 3.
- Un troquel de un cliente que no existe detiene la carga con el nombre del
  troquel y el RUT.
- Máquinas, proveedores y tarifas sin clave se reconocen sin importar
  mayúsculas: «heidelberg sm 74» actualiza la misma máquina.
- Cambiar la fecha de ingreso de alguien que ya tiene contrato detiene la
  carga: eso se corrige en la app (Personas), para no dejar dos contratos.
- El teléfono de cada persona es con el que el sistema reconoce sus reportes
  por WhatsApp: se puede escribir con espacios, pero no se repite entre dos
  personas (si se repite, sus reportes quedan para revisión).

## Ensayo (2026-11-30)

Con datos inventados, escritos como los escribiría una persona: base vacía
desde el baseline (C1), carga aplicada **tres veces** sin errores y sin
duplicar nada; comuna `1101` guardada como `01101`; categorías de proveedor y
troquel→cliente enlazados; valores por defecto donde la celda venía vacía; un
giro puesto a mano sobrevivió a la recarga; el troquel con RUT inexistente
detuvo la carga. Ensayo en seco contra la copia local: sin errores.

**Arreglado de paso:** el precio del clic digital del catálogo nunca se leía
(el costeo usaba siempre $595 y lo marcaba «tarifa supuesta»). Ahora se lee
por la clave `impresion_digital` o por el nombre «Impresión Digital».
