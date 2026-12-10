/**
 * Qué movimientos de bodega son USO real de material.
 *
 * Hasta la etapa 1 el único uso era `consumption` (contra una OT de la app).
 * Con las OT todavía en papel, la bodega registra el mismo papel saliendo a
 * producción como `issue_external_ot` (Q&A 2026-12-04). Para el consumo
 * diario, la rotación y el punto de pedido es el mismo papel gastado: si se
 * contara solo `consumption`, la etapa 1 mostraría consumo cero y ningún
 * punto de pedido.
 *
 * Los ajustes NO son uso: son diferencias de conteo o pérdidas, y mezclarlos
 * es justo lo que el tipo propio evita.
 */
export const USAGE_TX_TYPES: ReadonlySet<string> = new Set(['consumption', 'issue_external_ot']);

export function isUsage(txType: string | null | undefined): boolean {
	return !!txType && USAGE_TX_TYPES.has(txType);
}
