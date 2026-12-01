-- La nómina del mes se puede calcular.
--
-- calculate_monthly_payroll fallaba siempre con «column reference
-- "employee_id" is ambiguous»: devuelve columnas que se llaman igual que las de
-- sus propias consultas internas (employee_id, base_pay, overtime_pay,
-- night_differential, weekend_differential, currency_code) y en payroll_agg
-- las nombra sueltas. PL/pgSQL no sabe si es la columna de salida o la de la
-- tabla, y se niega.
--
-- Arreglo mínimo: `#variable_conflict use_column` — ante un nombre ambiguo,
-- es la columna de la tabla, que es lo que la consulta siempre quiso decir. El
-- resto de la función es la definición viva, sin cambios. CREATE OR REPLACE
-- conserva los permisos (sólo service_role la ejecuta).
--
-- Prueba: src/__tests__/nomina-mensual.test.ts.

CREATE OR REPLACE FUNCTION public.calculate_monthly_payroll(p_year integer DEFAULT (EXTRACT(year FROM CURRENT_DATE))::integer, p_month integer DEFAULT (EXTRACT(month FROM CURRENT_DATE))::integer, p_employee_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(employee_id uuid, employee_name text, regular_hours numeric, overtime_hours numeric, base_pay numeric, overtime_pay numeric, night_differential numeric, weekend_differential numeric, incentives numeric, gross_pay numeric, currency_code text, assignments_count integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
#variable_conflict use_column
DECLARE
  v_start_date DATE;
  v_end_date DATE;
BEGIN
  IF p_month < 1 OR p_month > 12 THEN
    RAISE EXCEPTION 'Invalid month: %. Expected 1-12.', p_month;
  END IF;

  v_start_date := make_date(p_year, p_month, 1);
  v_end_date := (v_start_date + INTERVAL '1 month - 1 day')::DATE;

  RETURN QUERY
  WITH assignment_hours AS (
    SELECT
      wa.employee_id AS employee_id,
      wa.date,
      wa.role,
      CASE WHEN wa.role ILIKE '%overtime%' THEN true ELSE false END AS is_overtime,
      public.shift_paid_hours(s.start_time, s.end_time, s.break_minutes)::NUMERIC AS hours,
      CASE WHEN EXTRACT(DOW FROM wa.date) IN (0, 6) THEN true ELSE false END AS is_weekend,
      CASE
        WHEN s.start_time >= TIME '20:00'
          OR s.start_time < TIME '06:00'
          OR s.end_time >= TIME '20:00'
          OR s.end_time < TIME '06:00'
        THEN true
        ELSE false
      END AS is_night
    FROM public.worker_assignments wa
    INNER JOIN public.shifts s ON s.id = wa.shift_id
    WHERE wa.date BETWEEN v_start_date AND v_end_date
      AND wa.employee_id IS NOT NULL
      AND (p_employee_id IS NULL OR wa.employee_id = p_employee_id)
  ),
  assignment_pay AS (
    SELECT
      ah.employee_id,
      ah.hours,
      ah.is_overtime,
      ROUND(
        (CASE WHEN ah.is_overtime THEN 0 ELSE ah.hours END)
        * COALESCE(cr.hourly_rate, 0),
        2
      )::NUMERIC AS base_pay,
      ROUND(
        (CASE WHEN ah.is_overtime THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * (
          CASE
            WHEN ah.is_overtime AND (ah.role ILIKE '%100%') THEN COALESCE(cr.overtime_multiplier_100, 2)
            ELSE COALESCE(cr.overtime_multiplier_50, 1.5)
          END
        ),
        2
      )::NUMERIC AS overtime_pay,
      ROUND(
        (CASE WHEN ah.is_night THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * GREATEST(COALESCE(cr.night_shift_multiplier, 1) - 1, 0),
        2
      )::NUMERIC AS night_differential,
      ROUND(
        (CASE WHEN ah.is_weekend THEN ah.hours ELSE 0 END)
        * COALESCE(cr.hourly_rate, 0)
        * GREATEST(COALESCE(cr.weekend_multiplier, 1) - 1, 0),
        2
      )::NUMERIC AS weekend_differential,
      COALESCE(cr.currency_code, 'USD')::TEXT AS currency_code
    FROM assignment_hours ah
    LEFT JOIN LATERAL public.get_compensation_at_date(ah.employee_id, ah.date) cr ON true
  ),
  payroll_agg AS (
    SELECT
      employee_id,
      COALESCE(SUM(CASE WHEN is_overtime THEN 0 ELSE hours END), 0)::NUMERIC AS regular_hours,
      COALESCE(SUM(CASE WHEN is_overtime THEN hours ELSE 0 END), 0)::NUMERIC AS overtime_hours,
      COALESCE(SUM(base_pay), 0)::NUMERIC AS base_pay,
      COALESCE(SUM(overtime_pay), 0)::NUMERIC AS overtime_pay,
      COALESCE(SUM(night_differential), 0)::NUMERIC AS night_differential,
      COALESCE(SUM(weekend_differential), 0)::NUMERIC AS weekend_differential,
      COALESCE(SUM(base_pay + overtime_pay + night_differential + weekend_differential), 0)::NUMERIC AS assignment_pay,
      MAX(currency_code) AS currency_code,
      COUNT(*)::INTEGER AS assignments_count
    FROM assignment_pay
    GROUP BY employee_id
  ),
  incentive_agg AS (
    SELECT
      ei.employee_id,
      COALESCE(SUM(ei.amount), 0)::NUMERIC AS incentives,
      MAX(ei.currency_code) AS currency_code
    FROM public.employee_incentives ei
    WHERE ei.awarded_date BETWEEN v_start_date AND v_end_date
      AND ei.status IN ('approved', 'paid')
      AND (p_employee_id IS NULL OR ei.employee_id = p_employee_id)
    GROUP BY ei.employee_id
  ),
  combined AS (
    SELECT
      COALESCE(pa.employee_id, ia.employee_id) AS employee_id,
      COALESCE(pa.regular_hours, 0)::NUMERIC AS regular_hours,
      COALESCE(pa.overtime_hours, 0)::NUMERIC AS overtime_hours,
      COALESCE(pa.base_pay, 0)::NUMERIC AS base_pay,
      COALESCE(pa.overtime_pay, 0)::NUMERIC AS overtime_pay,
      COALESCE(pa.night_differential, 0)::NUMERIC AS night_differential,
      COALESCE(pa.weekend_differential, 0)::NUMERIC AS weekend_differential,
      COALESCE(ia.incentives, 0)::NUMERIC AS incentives,
      (COALESCE(pa.assignment_pay, 0) + COALESCE(ia.incentives, 0))::NUMERIC AS gross_pay,
      COALESCE(pa.currency_code, ia.currency_code, 'USD')::TEXT AS currency_code,
      COALESCE(pa.assignments_count, 0)::INTEGER AS assignments_count
    FROM payroll_agg pa
    FULL OUTER JOIN incentive_agg ia ON ia.employee_id = pa.employee_id
  )
  SELECT
    c.employee_id,
    e.full_name AS employee_name,
    c.regular_hours,
    c.overtime_hours,
    c.base_pay,
    c.overtime_pay,
    c.night_differential,
    c.weekend_differential,
    c.incentives,
    c.gross_pay,
    c.currency_code,
    c.assignments_count
  FROM combined c
  INNER JOIN public.employees e ON e.id = c.employee_id
  ORDER BY e.full_name;
END;
$function$;
