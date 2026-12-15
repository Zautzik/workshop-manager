# Qué hacer si la aplicación se cae

Para imprimir y dejar en la planta (escritorio del supervisor y oficina).
Escrito el 2026-12-15. Las decisiones vienen de las respuestas del dueño (plan.md, A6/Q19).

---

## 1. En los primeros 15 minutos

| Paso | Quién | Qué |
|---|---|---|
| 1 | Quien lo note | Avisar a un administrador. No intentar arreglar nada en la aplicación. |
| 2 | Administrador | Confirmar que está caída: abrir la aplicación desde otro equipo o desde el celular con datos móviles. Si abre desde el celular, el problema es la red de la planta, no la aplicación. |
| 3 | Administrador | Avisar al supervisor de turno: «el sistema está caído, pasamos a papel». |
| 4 | Supervisor de turno | Avisar a los operadores en persona o en el grupo de WhatsApp del equipo. |

**Quién decide:** el dueño. Si no responde en 30 minutos, decide cualquier administrador.
Solo el dueño decide restaurar un respaldo (§4), porque restaurar borra lo que pasó después del respaldo.

---

## 2. Cómo sigue trabajando el taller

El taller puede trabajar **un día completo** sin la aplicación.

- **El plan del día:** usar la Hoja de Producción impresa al final del turno anterior. *(Pendiente: imprimirla cada turno empieza con la etapa 3.)*
- **OT nuevas:** tomar el siguiente número del **bloque de emergencia** (tarjeta en el escritorio del supervisor), tacharlo y anotar cliente y trabajo. Nunca inventar un número. *(Pendiente de desarrollo: reservar el bloque en la aplicación.)*
- **Partes de producción:** seguir mandándolos por WhatsApp como siempre. Meta reintenta entregarlos y la aplicación no los cuenta dos veces, pero Meta deja de reintentar pasado un tiempo. **Si la caída pasa de unas horas, anotar además cada parte en papel** (formulario «parte de emergencia»): si un mensaje se pierde, el papel lo cubre.
- **Si además se cayó internet:** anotar cada parte en el formulario de papel «parte de emergencia» que está junto a cada máquina: OT, máquina, hora de inicio y fin, pliegos buenos, merma, operador.
- **Bodega:** anotar cada retiro de papel en papel: lote, cantidad, N° de OT, quién retiró. Se carga después (§5).

---

## 3. Por qué se cae, y qué hacer en cada caso

| Qué se ve | Causa probable | Qué hacer |
|---|---|---|
| La aplicación no abre desde ningún equipo | Vercel (el sitio) caído | Revisar el estado de Vercel. Esperar; normalmente vuelve solo. |
| Abre, pero las pantallas no cargan datos | Supabase (la base de datos) caída | Revisar el estado de Supabase. Esperar. |
| Abre y carga, pero los datos están mal o faltan | Error humano o de una actualización | **No tocar nada más.** Llamar al dueño: puede hacer falta restaurar (§4). |
| No abre solo desde la planta | Red o internet de la planta | Seguir en papel hasta que vuelva internet. |

Para saber si está todo bien: abrir la dirección `/api/health` de la aplicación. Si muestra `"status":"ok"` y `"db":"ok"`, el sitio y la base de datos funcionan. Si muestra `"db":"unreachable"`, el sitio está arriba pero la base de datos no responde. Si no abre, el sitio está caído.

---

## 4. Restaurar un respaldo (parte técnica)

Solo si los datos están dañados o perdidos, y con el visto bueno del dueño.

1. **Elegir el respaldo:** el último anterior al problema.
   - Primero: el respaldo diario de Supabase Pro (panel de Supabase → Database → Backups). Guarda 7 días.
   - Si la cuenta de Supabase no está disponible: el respaldo nocturno guardado en el servidor del taller. *(Pendiente: el respaldo nocturno al servidor se instala junto con producción, E1.)*
2. **Probar antes en una copia, nunca directo sobre producción.** El procedimiento probado está en [backup-y-restauracion.md](backup-y-restauracion.md) §3; la última prueba (2026-11-30) tardó **7 minutos** y el resultado fue idéntico.
3. **Después de restaurar,** correr los controles de seguridad:
   `node scripts/check-anon-visibility.mjs && node scripts/check-rls-drift.mjs`
   y el control semanal: `node scripts/weekly-health.mjs --remote=<url de producción>`.
4. **Anotar** la fecha del respaldo usado: todo lo que pasó después tiene que volver a cargarse (§5).

---

## 5. Cuando la aplicación vuelve

En este orden, el mismo día si se puede:

1. **Partes de WhatsApp:** llegan solos. Revisar en Capturas que estén todos y aprobarlos como siempre.
2. **Partes de papel:** el supervisor los carga uno por uno en el Tablero, con las horas reales.
3. **OT de emergencia:** se crean en la aplicación **con el mismo número** del bloque.
4. **Retiros de bodega en papel:** Abastecimiento los registra en Inventario, con la fecha real.
5. **Si se restauró un respaldo:** volver a cargar todo lo que pasó desde la fecha del respaldo (§4, paso 4).
6. **Control final:** Inventario → Conteo de las hojas más usadas, para confirmar que el stock cuadra.
7. Guardar los papeles una semana y luego descartarlos.

---

## 6. Contactos

| Rol | Nombre | Teléfono |
|---|---|---|
| Dueño (decide) | | |
| Administrador 1 | | |
| Administrador 2 | | |
| Supervisor turno mañana | | |
| Supervisor turno tarde | | |

*Completar a mano después de imprimir.*
