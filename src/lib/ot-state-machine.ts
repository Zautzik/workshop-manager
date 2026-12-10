import { z } from 'zod';
import type { AppRole } from '@/types/app-role';
import { missingFor, quoteDrift, type Gap, type OTSpec } from '@/lib/ot-spec';
import {
  ETAPAS_DE_SALIDA,
  firstProblem,
  openPassesMessage,
  promptsStageReport,
  validateStageReport,
  type OpenPass,
  type StageReportContext,
  type StageReportInput,
} from '@/lib/stage-report';
import { otStatusLabel } from '@/lib/status-labels';

/** Single source of truth for all valid OT workflow statuses. */
export const OTStatusSchema = z.enum([
  'pre_press',
  'visto_bueno',
  'paper_purchase',
  'in_storage',
  'guillotine_first_cut',
  'offset_printing',
  'digital_printing',
  'die_cutting',
  'guillotine_final_cut',
  'workshop',
  'outsourced',
  'workshop_revision',
  'ready_for_delivery',
  'in_delivery',
  'completed',
]);

export type OTWorkflowStatus = z.infer<typeof OTStatusSchema>;

/** Ordered list of statuses — derived from the schema so it never drifts. */
const STATUS_ORDER: OTWorkflowStatus[] = OTStatusSchema.options;

/**
 * Statuses that represent an OT actively moving through the workflow —
 * everything except `completed`, derived from the schema so a new status can
 * never silently fall out of the active boards. (The old hand-maintained
 * copies in ots/route.ts and use-workflow-queries.ts both omitted
 * `digital_printing`, making digital jobs vanish from the kanban — 2026-07 audit.)
 */
export const ACTIVE_OT_STATUSES: OTWorkflowStatus[] = STATUS_ORDER.filter(
  (status) => status !== 'completed'
);

const FORWARD_TRANSITIONS = new Map<OTWorkflowStatus, OTWorkflowStatus[]>(
  STATUS_ORDER.map((status, index) => [status, STATUS_ORDER.slice(index + 1)])
);

/**
 * A qué estados puede mover una OT cada rol, por defecto.
 *
 * Red de seguridad, no la fuente de verdad: en producción `validateTransition`
 * recibe `roleAccess` ya cargado de la tabla `ot_role_transitions` (ver
 * `loadRoleAccess()` en src/lib/transition-rules.ts) y este objeto sólo se usa
 * si esa tabla está vacía, si la consulta falla, o si el llamador no pasó
 * nada — que es el caso de todos los tests existentes, a propósito: fijan el
 * comportamiento base sin tener que tocar una base de datos.
 */
export const DEFAULT_ROLE_ACCESS: Record<AppRole, OTWorkflowStatus[]> = {
  admin: STATUS_ORDER,
  supervisor: STATUS_ORDER,
  manager: ['pre_press', 'visto_bueno', 'ready_for_delivery', 'in_delivery', 'completed'],
  hr_manager: ['pre_press', 'visto_bueno'],
  technician: ['guillotine_first_cut', 'offset_printing', 'digital_printing', 'die_cutting', 'guillotine_final_cut', 'workshop', 'outsourced', 'workshop_revision'],
  vendedor: [], // sales role — no OT workflow transitions
  abastecimiento: [], // bodega + compras — never moves an OT
};

export interface TransitionValidationInput {
  fromStatus: OTWorkflowStatus;
  toStatus: OTWorkflowStatus;
  role: AppRole;
  /**
   * Hay una aprobación para el destino. Un solo dato no alcanza para un salto
   * que cruza las dos compuertas de aprobación (B8): quien pueda, pasa los dos
   * de abajo; si faltan, se usa éste para ambas, como antes.
   */
  hasApprovedApproval?: boolean;
  /** El cliente aprobó la prueba (visto bueno): abre la compra de papel. */
  hasClientApproval?: boolean;
  /** La revisión de calidad de la imprenta (no la del portal): abre el despacho. */
  hasQualityApproval?: boolean;
  hasAnyRealCosts: boolean;
  rollback?: boolean;
  /**
   * La ficha de la OT, para las compuertas de completitud.
   *
   * Opcional a propósito: quien no la pasa conserva el comportamiento anterior.
   * Una compuerta que rompe todos los llamadores existentes no se despliega.
   */
  spec?: OTSpec;
  /** Precio cotizado y precio firme, para la compuerta de compra de papel. */
  quotedPrice?: number | null;
  firmPrice?: number | null;
  /** El cliente reconfirmó el precio nuevo. */
  repriceApproved?: boolean;
  /**
   * Lo que la OT necesita, para la compuerta de salida de Compras.
   *
   * Opcional como el resto: sin esto la compuerta no corre, y una OT cuyos
   * requisitos nadie cargó no queda trabada. Es deliberado — frenar por «no se
   * sabe» enseña a cargar una lista vacía para poder avanzar.
   */
  requirements?: readonly { description: string; status: string }[];
  /**
   * El cierre de la etapa que termina: cuántas horas tomó y qué pasó.
   *
   * Opcional como todo lo demás. Su ausencia no frena el movimiento —deja la
   * pasada abierta—; lo que sí frena es un dato imposible, y la deuda se cobra
   * al despachar.
   */
  stageReport?: StageReportInput | null;
  /** Pliegos entrados y horas estimadas, para juzgar el cierre. */
  stageReportContext?: StageReportContext;
  /**
   * Pasadas que la OT dejó atrás sin declarar horas.
   *
   * `undefined` es «no se consultó» y la compuerta no corre, igual que con los
   * requisitos: quien no lo pasa conserva el comportamiento anterior. Una lista
   * vacía sí afirma algo —no queda nada abierto— y deja pasar.
   */
  openPasses?: readonly OpenPass[];
  /**
   * A qué estados puede mover cada rol, ya resuelto (tabla o default).
   *
   * Opcional a propósito, como el resto de este input: sin esto, la función se
   * comporta exactamente como antes de que `ot_role_transitions` existiera —
   * usa `DEFAULT_ROLE_ACCESS`. Quien SÍ quiere que la tabla mande (las tres
   * rutas reales) llama primero a `loadRoleAccess()` y pasa el resultado acá.
   */
  roleAccess?: Record<AppRole, OTWorkflowStatus[]>;
}

export interface TransitionValidationResult {
  ok: boolean;
  code?:
    | 'INVALID_TRANSITION'
    | 'ROLE_FORBIDDEN'
    | 'APPROVAL_REQUIRED'
    | 'COSTS_REQUIRED'
    | 'SPEC_INCOMPLETE'
    | 'REPRICE_REQUIRED'
    | 'REQUISITOS_PENDIENTES'
    | 'STAGE_REPORT_INVALID'
    | 'PASADAS_ABIERTAS';
  message?: string;
  /** Lo que falta, cuando el motivo es una ficha incompleta. */
  gaps?: Gap[];
  /** Lo que falta conseguir, cuando la compuerta de Compras frena. */
  pending?: readonly { description: string; status: string }[];
}

export function isValidStatus(value: string): value is OTWorkflowStatus {
  return OTStatusSchema.safeParse(value).success;
}

export function getAllowedNextStatuses(current: OTWorkflowStatus): OTWorkflowStatus[] {
  return FORWARD_TRANSITIONS.get(current) ?? [];
}

/**
 * A dónde sigue REALMENTE una OT desde acá.
 *
 * `getAllowedNextStatuses` responde qué está permitido —todo lo que esté más
 * adelante— y eso sirve para validar, no para proponer. El recorrido de verdad
 * no es una fila india: después del primer corte hay una bifurcación (offset o
 * digital), las dos impresiones vuelven a juntarse en el troquel, y taller y
 * tercerizado son opcionales.
 *
 * Ese grafo vivía dentro del Kanban, donde dibujaba los botones de avance. Sale
 * acá porque dejó de tener un solo lector: cuando el prensista manda «fin OT
 * 40879, entro OT 40965», alguien tiene que decidir a qué etapa va la OT que
 * termina, y esa decisión tiene que ser la misma que toma el tablero. Dos copias
 * del recorrido se separan en cuanto alguien agregue una máquina.
 *
 * Devuelve varias opciones sólo donde hay una elección real. Un único elemento
 * significa que no hay nada que preguntar.
 */
export function naturalNextStatuses(current: OTWorkflowStatus): OTWorkflowStatus[] {
  const idx = STATUS_ORDER.indexOf(current);
  if (idx < 0 || idx >= STATUS_ORDER.length - 1) return [];

  // Del primer corte se sale a una prensa, y cuál es una decisión de verdad.
  if (current === 'guillotine_first_cut') return ['offset_printing', 'digital_printing'];
  // Las dos impresiones se juntan otra vez en el troquel.
  if (current === 'offset_printing' || current === 'digital_printing') return ['die_cutting'];
  // Después del corte final: taller propio, un tercero, o directo a revisión.
  if (current === 'guillotine_final_cut') return ['workshop', 'outsourced', 'workshop_revision'];
  if (current === 'workshop' || current === 'outsourced') return ['workshop_revision'];

  const next = STATUS_ORDER[idx + 1];
  // `digital_printing`, `workshop` y `outsourced` son ramas, no el paso
  // siguiente de nadie: si el orden lineal cae en una de ellas, el paso real es
  // la revisión, que es donde vuelven a converger.
  if (next === 'digital_printing' || next === 'workshop' || next === 'outsourced') {
    return ['workshop_revision'];
  }
  return [next];
}

/**
 * Un avance cruza una compuerta si sale de antes de ella y llega a ella o más
 * allá. Las compuertas miraban el destino exacto y un salto largo las
 * esquivaba todas (B8, 2026-12-01): visto_bueno → in_storage compraba papel sin
 * visto bueno; workshop_revision → completed despachaba sin revisión de calidad.
 */
function crosses(from: OTWorkflowStatus, to: OTWorkflowStatus, gate: OTWorkflowStatus): boolean {
  const f = STATUS_ORDER.indexOf(from);
  const t = STATUS_ORDER.indexOf(to);
  const g = STATUS_ORDER.indexOf(gate);
  return f < g && t >= g;
}

export function validateTransition(input: TransitionValidationInput): TransitionValidationResult {
  const { fromStatus, toStatus, role, hasAnyRealCosts, rollback } = input;
  const clientApproved = input.hasClientApproval ?? input.hasApprovedApproval ?? false;
  const qualityApproved = input.hasQualityApproval ?? input.hasApprovedApproval ?? false;

  // Rollback: only admin/supervisor can move backwards; skip forward-only and cost/approval guards
  if (rollback) {
    if (role !== 'admin' && role !== 'supervisor') {
      return {
        ok: false,
        code: 'ROLE_FORBIDDEN',
        message: 'Solo administradores y supervisores pueden hacer retrocesos.',
      };
    }
    if (!isValidStatus(toStatus)) {
      return { ok: false, code: 'INVALID_TRANSITION', message: 'Estado destino inválido.' };
    }
    return { ok: true };
  }

  const roleAllowedStatuses = (input.roleAccess ?? DEFAULT_ROLE_ACCESS)[role] ?? [];
  if (!roleAllowedStatuses.includes(toStatus)) {
    return {
      ok: false,
      code: 'ROLE_FORBIDDEN',
      message: 'Tu rol no puede mover la OT a este estado.',
    };
  }

  const allowedForward = getAllowedNextStatuses(fromStatus);
  if (!allowedForward.includes(toStatus)) {
    return {
      ok: false,
      code: 'INVALID_TRANSITION',
      message: 'El flujo solo permite avanzar de estado (retroceso requiere rollback).',
    };
  }

  // ── Compuerta 1: no se sale de Pre-Prensa con la ficha a medias ──────────
  //
  // `visto_bueno` es la prueba que el cliente firma, y firmar una prueba es el
  // punto de no retorno: después se compra papel y se graban planchas. Mandar a
  // firmar una orden que todavía no sabe qué papel lleva ni cómo se monta es
  // pedirle al cliente que apruebe algo que no existe.
  //
  // El mensaje NOMBRA lo que falta. «Ficha incompleta» obliga a adivinar; «falta
  // la marca del sustrato, el montaje y el arte» se puede accionar.
  //
  // Corre para CUALQUIER salida de pre_press, no sólo hacia visto_bueno. El
  // forward-only de más arriba permite saltar directo a cualquier estado
  // posterior en una sola llamada (una OT nacida por conversión de cotización
  // puede pedir `to_status: in_storage` sin pasar por visto_bueno); si esta
  // compuerta sólo mirara el salto exacto pre_press -> visto_bueno, ese salto
  // más largo la esquivaba enteramente -- confirmado en vivo (auditoría
  // 2026-08-30): una OT recién convertida llegó a in_storage sin que nadie
  // confirmara el montaje ni revisara las operaciones.
  if (input.spec && fromStatus === 'pre_press' && toStatus !== 'pre_press') {
    const gaps = missingFor(2, input.spec);
    if (gaps.length > 0) {
      return {
        ok: false,
        code: 'SPEC_INCOMPLETE',
        message:
          `${gaps.length === 1 ? 'Falta un dato' : `Faltan ${gaps.length} datos`} para que la OT salga de Pre-Prensa: ` +
          gaps.map((g) => g.label.toLowerCase()).join(', ') + '.',
        gaps,
      };
    }
  }

  // ── Compuerta 1b: no se compra papel sin visto bueno de verdad ───────────
  //
  // README y la spec de Pre-Prensa lo llaman "el punto de no retorno": se
  // compra material y se graban planchas. La documentación (2026-08-15) daba
  // por conectada esta compuerta -- "hoy lee ot_approvals, que está vacía" --
  // pero nadie la había escrito: `hasApprovedApproval` sólo se exigía para
  // `ready_for_delivery`. Confirmado en vivo (auditoría 2026-08-30): una OT
  // pasó de visto_bueno a paper_purchase con cero filas en ot_approvals.
  //
  // Un rollback no pasa por acá (retorna antes, arriba): reponer papel tras
  // una merma no es pedirle al cliente que apruebe de nuevo un trabajo que ya
  // aprobó una vez.
  if (crosses(fromStatus, toStatus, 'paper_purchase') && !clientApproved) {
    return {
      ok: false,
      code: 'APPROVAL_REQUIRED',
      message:
        'Falta el visto bueno del cliente sobre la prueba. Sin esa aprobación no se puede ' +
        'comprar papel ni grabar planchas -- es el punto de no retorno.',
    };
  }

  // ── Compuerta 2: el precio firme no puede alejarse en silencio ───────────
  //
  // Comprar papel y grabar planchas es donde el trabajo queda comprometido. Si
  // Pre-Prensa descubrió que cuesta bastante más de lo cotizado, el cliente
  // firmó una prueba con un precio que ya no es. No se bloquea para siempre:
  // se pide que alguien lo reconfirme.
  if (crosses(fromStatus, toStatus, 'paper_purchase') && input.quotedPrice != null && input.firmPrice != null) {
    const drift = quoteDrift({ quoted: input.quotedPrice, firm: input.firmPrice });
    // La reconfirmación viaja en la metadata del pedido; sin mirar el rol,
    // cualquiera que pudiera mover la OT se la saltaba por la API (B10). Sólo
    // admin o supervisor se hacen cargo de un precio que subió.
    const canReconfirm = role === 'admin' || role === 'supervisor';
    if (drift.direction === 'sube' && !(input.repriceApproved && canReconfirm)) {
      return {
        ok: false,
        code: 'REPRICE_REQUIRED',
        message:
          `${drift.note} Comprar papel compromete el trabajo, así que hace falta ` +
          'reconfirmar el precio con el cliente antes de seguir' +
          (canReconfirm ? '.' : ': pedile a un supervisor o administrador que lo reconfirme.'),
      };
    }
  }

  // ── Compuerta 3: no se entra a producción sin tener con qué ─────────────
  //
  // `ot_compras_estado` calculaba el veredicto `completo` y NADIE lo consultaba
  // — el mismo defecto que tenía el visto bueno: la compuerta calculada y sin
  // conectar. Una OT que pasa a bodega con el pantone sin pedir llega a la
  // prensa y ahí se descubre, con el papel ya cortado.
  //
  // No bloquea por falta de carga: si nadie cargó los requisitos, no se puede
  // afirmar que falte algo. Frenar por «no se sabe» enseñaría a cargar una
  // lista vacía para poder avanzar, que es peor que no tener la compuerta.
  if (crosses(fromStatus, toStatus, 'in_storage') && input.requirements) {
    const faltan = input.requirements.filter((r) => r.status !== 'resuelto' && r.status !== 'no_aplica');
    if (faltan.length > 0) {
      return {
        ok: false,
        code: 'REQUISITOS_PENDIENTES',
        message:
          `Falta conseguir ${faltan.length === 1 ? 'una cosa' : `${faltan.length} cosas`}: ` +
          faltan.map((r) => r.description).join(', ') +
          '. Marcá lo que ya esté o declaralo «no aplica».',
        pending: faltan,
      };
    }
  }

  // `hasApprovedApproval` lo calcula quien llama, y desde 2026-10 excluye las
  // filas que escribió el portal público del cliente: una prueba que el cliente
  // firmó con su enlace no es la revisión de calidad de la imprenta. El
  // mensaje lo dice, porque el caso más probable de esta compuerta es
  // justamente una OT que YA tiene el visto bueno del cliente y a la que le
  // falta la revisión interna — y un "se requiere una aprobación" a secas
  // manda al operador a buscar algo que cree que ya hizo.
  if (crosses(fromStatus, toStatus, 'ready_for_delivery') && !qualityApproved) {
    return {
      ok: false,
      code: 'APPROVAL_REQUIRED',
      message:
        'Falta la revisión de calidad de la imprenta antes de marcar lista para despacho. ' +
        'El visto bueno que el cliente firmó por el portal no la reemplaza: lo tiene que ' +
        'aprobar alguien del taller.',
    };
  }

  if ((toStatus === 'in_delivery' || toStatus === 'completed') && !hasAnyRealCosts) {
    return {
      ok: false,
      code: 'COSTS_REQUIRED',
      message: 'Se requieren costos reales registrados antes de despachar o completar.',
    };
  }

  // ── Compuerta 4: un cierre puede faltar, pero no puede mentir ───────────
  //
  // Esta es la única compuerta que mira la etapa que TERMINA y no la que
  // empieza, porque lo que está en juego es la historia del trabajo recién
  // hecho. `machines` sabe lo que cuesta su hora y nunca tuvo por qué
  // multiplicarla: el costo real de una OT sumaba materiales y tercerizados con
  // el tiempo en cero, que es el recurso más caro del taller.
  //
  // Pero NO frena por falta de dato. Frenar la tarjeta no hace que alguien
  // cargue las horas: hace que el trabajo se mueva por fuera del sistema. Sin
  // horas la pasada queda abierta y la deuda se cobra en la compuerta 5, cuando
  // la OT se va a despachar y ya no hay a quién preguntarle.
  //
  // Lo que sí rechaza es lo imposible —480 horas, merma mayor que el tiraje—,
  // porque un número equivocado no se ve: entra al costo de la OT y al promedio
  // de la máquina como si fuera cierto. El vacío se puede completar; el
  // equivocado hay que descubrirlo primero.
  if (input.stageReport && promptsStageReport(fromStatus)) {
    const check = validateStageReport(input.stageReport, input.stageReportContext ?? {});
    if (!check.ok) {
      return {
        ok: false,
        code: 'STAGE_REPORT_INVALID',
        message: firstProblem(check) ?? 'El cierre de la etapa no es válido.',
      };
    }
  }

  // ── Compuerta 5: no se despacha con pasadas sin cerrar ──────────────────
  //
  // Acá vive la exigencia que la compuerta 4 dejó ir. Mientras la OT está en el
  // taller, la persona que sabe cuánto tomó cada etapa sigue estando; una vez
  // despachada, no. Este es el último momento en que preguntar sirve de algo.
  //
  // Es la misma forma que la compuerta de costos reales que ya vive dos líneas
  // más arriba, y por el mismo motivo: lo que no se registra antes de que el
  // trabajo salga por la puerta no se registra nunca.
  if (ETAPAS_DE_SALIDA.includes(toStatus) && input.openPasses) {
    const message = openPassesMessage(input.openPasses, otStatusLabel);
    if (message) {
      return { ok: false, code: 'PASADAS_ABIERTAS', message };
    }
  }

  return { ok: true };
}
