/**
 * Traduce los errores de registrar_conteo_inventario / resolver_conteo_inventario
 * (y del trigger de stock al aprobar) a un estado HTTP y a un mensaje para el
 * admin. Por SQLSTATE, que las funciones fijan con USING ERRCODE: el texto
 * puede llegar con otra codificación, el código no.
 */
export interface DbError {
  code?: string | null;
  message?: string | null;
}

export function countErrorStatus(err: DbError | null | undefined): number {
  switch (err?.code) {
    case 'P0002':
      return 404; // conteo o lote que no existe
    case '55000':
      return 409; // ya no está pendiente
    case '22023':
      return 400; // cantidad negativa
  }
  // El trigger de stock usa el RAISE por defecto (P0001) en inglés.
  if (/Insufficient stock|committed to other work orders/i.test(err?.message ?? '')) return 409;
  return 500;
}

export function countErrorMessage(err: DbError | null | undefined): string {
  const m = err?.message ?? '';
  if (/Insufficient stock/i.test(m)) {
    return 'El lote ya no tiene esa cantidad: hubo retiros después del conteo que dejan el saldo bajo la diferencia. Cuenta el lote de nuevo.';
  }
  if (/committed to other work orders/i.test(m)) {
    return 'Parte del lote está reservada para una OT: el ajuste no puede tocar lo reservado.';
  }
  return m || 'Error al resolver el conteo';
}
