# Paso a producción: lista por etapa

Qué se hace, en qué orden y quién lo hace, para cada una de las tres etapas.
Escrito el 2026-12-15 (plan.md D1). Las decisiones vienen de las respuestas del dueño (plan.md, Fase A).

**Regla general:** ninguna etapa empieza hasta que la anterior pasa su prueba. No hay fecha límite.
**Producción empieza vacía.** Nada de staging se copia a producción (D3); staging queda para pruebas y capacitación.

**Aprobado por el dueño el 2026-12-21; las fechas son metas:** no se cargan datos reales hasta cerrar las brechas 1 a 5 de plan.md §1b. Conteo el 20 y 21 de febrero de 2027, inicio el lunes 22 y primera aprobación posible el 15 de marzo.

---

## Antes de la etapa 1: preparar producción

| # | Qué | Quién | Listo cuando |
|---|---|---|---|
| 1 | Comprar Supabase Pro y Vercel Pro | Dueño | Los dos planes activos |
| 2 | Crear el proyecto de producción en Supabase | Dueño | Existe y el dueño me da acceso al CLI |
| 3 | Cargar la estructura de la base (`supabase/baseline/`), los trabajos nocturnos, el almacenamiento y Realtime | Dev | `check-anon-visibility` y `check-rls-drift` sin hallazgos |
| 4 | Proyecto de producción en Vercel, apuntando a la base nueva; staging sigue en su propia URL | Dev | Dos direcciones, cada una con su base, y se sabe cuál es cuál |
| 5 | Dominio (`app.gonsa.cl`) y correo de salida desde el buzón gonsa.cl del dueño, con registros SPF/DKIM | Dueño + Dev | Un correo de prueba llega sin caer en spam |
| 6 | Cambiar las claves (B5) y activar «leaked password protection» en Supabase | Dueño | Hecho en ambos paneles |
| 7 | Respaldo nocturno al servidor del taller (E1) | Dev (script) + Dueño (servidor) | 7 respaldos nocturnos seguidos en el servidor |
| 8 | Alertas: errores a la campana de los administradores, caída por correo a todos los administradores (G1/G2) | Dev | Un error de prueba y una caída de prueba avisan |
| 9 | Imprimir el [plan de recuperación](runbook-recuperacion.md) y dejarlo en la planta (E3) | Dueño | Impreso y con contactos completados |
| 10 | Cerrar las brechas 1, 2, 4 y 5 de plan.md §1b, con datos inventados; la 3, cerrada o descartada | Dev | Cada una pasa su prueba |

---

## Etapa 1: inventario

**Quiénes usan la aplicación:** Abastecimiento y los administradores.

### Fin de semana del conteo

| # | Qué | Quién |
|---|---|---|
| 1 | Crear las cuentas (una por persona) con su rol | Dueño |
| 2 | Preparar el Excel del catálogo: un papel por fila (material + gramaje + formato, **sin separar por proveedor**: el proveedor va en cada lote) y el mismo código del sistema actual, con su unidad (pliegos o kg), su stock mínimo y su último precio de compra. **No crear los papeles a mano antes:** el importador solo crea el lote de apertura para papeles nuevos | Dueño |
| 3 | Guardar el saldo del sistema actual y cerrar bodega: nada entra ni sale durante el conteo | Abastecimiento |
| 4 | Contar todo. Resmas abiertas en pliegos; pallets cerrados en resmas o kg, **en la unidad del papel en la aplicación** | Abastecimiento |
| 5 | Agregar lo contado al Excel e importarlo (Inventario → Importar): crea cada papel con un lote de apertura al **último precio de compra**, registrado como «Saldo inicial importado» (referencia `IMPORT-…`). Los reportes de compra no lo cuentan como compra | Dueño + Dev |
| 6 | Revisar: Inventario → Por papel muestra lo contado, papel por papel | Dueño |

### Desde el lunes

- Bodega registra los movimientos de papel **en los dos sistemas**: el actual sigue siendo el registro oficial y alimenta el costo de las OT.
- Cada entrega es un lote nuevo: un proveedor, una fecha, su costo real.
- Cada retiro de papel para una OT en papel se registra como **«Retiro para OT externa»**, con lote, cantidad y N° de OT.
- Los ajustes de stock **solo los aprueba un administrador** (Inventario → Conteo).

### Prueba para pasar a la etapa 2

- Conteo semanal de los ~20 papeles más usados; el resto cada dos semanas.
- **Cada papel dentro de ±2% durante 3 semanas seguidas** (Inventario → Conteo → «Prueba ±2% por papel»).
- Cada diferencia mayor a 2% tiene una explicación escrita antes de contar la semana.

---

## Etapa 2: cotizaciones, OT y programación

**Quiénes se suman:** ventas y el supervisor de planificación.

**Antes de la fecha de corte:** cerrar las brechas 6 a 10 de plan.md §1b.

| # | Qué | Quién |
|---|---|---|
| 1 | Elegir la fecha de corte | Dueño |
| 2 | Cargar máquinas con tarifa por hora y ajuste, clientes (con RUT, giro, región, comuna) y lista de precios | Dueño + Dev |
| 3 | Planta: una sola rotación con equipos A y B (cambian de turno cada lunes) y la carga automática semanal de turnos | Dev |
| 4 | **Desde la fecha de corte, todo trabajo nuevo** se cotiza en la aplicación y la cotización aceptada se convierte en OT | Ventas |
| 5 | **OT en curso:** se ingresan a mano en la etapa en que están, con su ruta. El historial de OT cerradas no se migra; queda en los archivos actuales | Supervisor + Dev |
| 6 | Bodega deja de usar «Retiro para OT externa» para las OT que ya existen en la aplicación: esas se retiran contra la OT | Abastecimiento |

**Prueba para pasar a la etapa 3 (2–3 semanas):**
- todo trabajo nuevo entra como cotización → OT;
- el Gantt es el plan que el supervisor sigue de verdad (se compara cada día con lo que corrió);
- el stock sigue dentro del ±2%.

---

## Etapa 3: todo el taller

**Quiénes se suman:** los operadores, por WhatsApp.

| # | Qué | Quién |
|---|---|---|
| 1 | Conectar el número actual del taller a la aplicación («coexistence» de Meta); el teléfono tiene que seguir activo | Dueño |
| 2 | Que la aplicación ignore mensajes de números que no son de empleados | Dev |
| 3 | Plantillas de Meta aprobadas | Dueño (trámite en Meta) |
| 4 | Celdas de máquinas compartidas (digital + polylaminadora, taller) y la hora de almuerzo pagada en el costo de mano de obra | Dev |
| 5 | Reservar el bloque de números de OT de emergencia | Dev |
| 6 | Capacitación por rol | Dueño + Dev |
| 7 | **2 semanas en paralelo**: el sistema actual y la aplicación al mismo tiempo | Todos |
| 8 | Reunión de sí / no para dejar el sistema actual | Dueño |

**Prueba para dejar el sistema actual:**
- brechas 11 y 12 de plan.md §1b cerradas (tintas en consignación y comisiones);
- un cierre de mes completo con las mismas cifras en los dos sistemas;
- ningún parte perdido;
- el costo por OT dentro del 5% del que calcula el sistema actual;
- el stock sigue dentro del ±2%.

**Facturación (Nubox):** se sigue facturando en Nubox. La aplicación factura en paralelo solo para comparar, hasta que demuestre que sirve; recién entonces se conecta, con una lista aparte para el corte de numeración.
