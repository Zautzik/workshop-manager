// What each role can really do in the database (B4 of plan.md).
//
//   node scripts/check-role-access.mjs            # local stack; prints a summary
//   node scripts/check-role-access.mjs --csv FILE # also writes every cell
//
// The browser holds the user's real Supabase token, so RLS and grants — not
// the screens — are what stand between a role and the data. For each role this
// opens ONE transaction on the local database and, inside it:
//   1. creates a throwaway user with that role (auth.users + user_roles);
//   2. becomes that user exactly as PostgREST does (role authenticated, the
//      user's id in request.jwt.claims);
//   3. on every table and view of public: counts the rows it can SELECT, and
//      tries an UPDATE (set first column = itself) and a DELETE of everything,
//      each inside a sub-block that is undone on the spot;
//   4. ROLLBACK. Nothing — not the user, not any change — survives.
//
// Local only: it refuses to run against anything but the local container.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';

const CONTAINER = 'supabase_db_sgnbbatucphbqhahgczq';
const ROLES = ['admin', 'manager', 'supervisor', 'vendedor', 'technician', 'hr_manager', 'abastecimiento'];
const csvAt = process.argv.indexOf('--csv');
const csvFile = csvAt > 0 ? process.argv[csvAt + 1] : null;

function psql(sql) {
	return execFileSync('docker', ['exec', '-i', '-e', 'PGPASSWORD=postgres', CONTAINER, 'psql', '-h', '127.0.0.1', '-U', 'supabase_admin', '-d', 'postgres', '-At', '-F', '|', '-v', 'ON_ERROR_STOP=1'], {
		input: sql,
		encoding: 'utf8',
		maxBuffer: 64 * 1024 * 1024,
	});
}

// The probe: one function per run, created and dropped inside the transaction.
const PROBE = `
CREATE FUNCTION public.zz_probe_access() RETURNS TABLE (rel text, kind text, sel bigint, upd bigint, del bigint, note text)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = public AS $probe$
DECLARE r record; c text; n bigint; msg text;
BEGIN
  FOR r IN SELECT cl.relname, cl.relkind::text AS k FROM pg_class cl
           WHERE cl.relnamespace = 'public'::regnamespace AND cl.relkind IN ('r','v','m') AND cl.relname <> 'zz_probe_access'
           ORDER BY cl.relname LOOP
    rel := r.relname; kind := r.k; sel := NULL; upd := NULL; del := NULL; note := NULL;
    BEGIN
      EXECUTE format('SELECT count(*) FROM public.%I', r.relname) INTO sel;
    EXCEPTION WHEN insufficient_privilege THEN sel := -1;
              WHEN OTHERS THEN sel := -2; note := left(SQLERRM, 120);
    END;
    IF r.k = 'r' THEN
      SELECT a.attname INTO c FROM pg_attribute a WHERE a.attrelid = ('public.' || quote_ident(r.relname))::regclass
        AND a.attnum > 0 AND NOT a.attisdropped AND a.attgenerated = '' ORDER BY a.attnum LIMIT 1;
      BEGIN
        EXECUTE format('UPDATE public.%I SET %I = %I', r.relname, c, c);
        GET DIAGNOSTICS n = ROW_COUNT;
        RAISE EXCEPTION USING ERRCODE = 'ZZ001', MESSAGE = n::text;
      EXCEPTION WHEN SQLSTATE 'ZZ001' THEN upd := SQLERRM::bigint;
                WHEN insufficient_privilege THEN upd := -1;
                WHEN OTHERS THEN upd := -2; note := coalesce(note || ' / ', '') || 'upd: ' || left(SQLERRM, 100);
      END;
      BEGIN
        EXECUTE format('DELETE FROM public.%I', r.relname);
        GET DIAGNOSTICS n = ROW_COUNT;
        RAISE EXCEPTION USING ERRCODE = 'ZZ001', MESSAGE = n::text;
      EXCEPTION WHEN SQLSTATE 'ZZ001' THEN del := SQLERRM::bigint;
                WHEN insufficient_privilege THEN del := -1;
                WHEN OTHERS THEN del := -2; note := coalesce(note || ' / ', '') || 'del: ' || left(SQLERRM, 100);
      END;
    END IF;
    RETURN NEXT;
  END LOOP;
END $probe$;
GRANT EXECUTE ON FUNCTION public.zz_probe_access() TO authenticated;

-- Column level: a row count can succeed with rights on one column only, so
-- money and personal columns are read one by one (non-empty values seen).
CREATE FUNCTION public.zz_probe_columns(cols text[]) RETURNS TABLE (col text, seen bigint)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = public AS $probe$
DECLARE tc text;
BEGIN
  FOREACH tc IN ARRAY cols LOOP
    col := tc;
    BEGIN
      EXECUTE format('SELECT count(%I) FROM public.%I', split_part(tc, '.', 2), split_part(tc, '.', 1)) INTO seen;
    EXCEPTION WHEN insufficient_privilege THEN seen := -1;
              WHEN OTHERS THEN seen := -2;
    END;
    RETURN NEXT;
  END LOOP;
END $probe$;
GRANT EXECUTE ON FUNCTION public.zz_probe_columns(text[]) TO authenticated;
`;

/** Money and personal columns in tables more than one role can read. */
export const SENSITIVE = {
	dinero: [
		'inventory_lots.unit_cost', 'inventory_lots.oc_unit_cost', 'inventory_items.estimated_unit_cost',
		'inventory_stock_transactions.unit_cost', 'material_cost_v.weighted_cost', 'material_cost_v.latest_cost',
		'ot_operations.unit_cost', 'ot_operations.total_cost', 'capture_events.unit_cost', 'capture_events.inferred_costs',
		'whatsapp_production_logs.inferred_costs', 'purchases.total_cost', 'purchase_invoices.amount',
		'oc_billing.total_cost', 'oc_conciliacion.invoiced_total', 'sales_invoices.net_amount', 'sales_invoices.total_amount',
		'machines.energy_cost_per_hr', 'machines.maintenance_cost_monthly',
	],
	personal: [
		'employees.phone', 'employees.email', 'employees.emergency_contact_phone', 'employees.hire_date',
		'capture_events.operator_phone', 'whatsapp_production_logs.operator_phone', 'supplier_profiles.rut',
	],
};
const ALL_SENSITIVE = [...SENSITIVE.dinero, ...SENSITIVE.personal];

function runAs(role) {
	const id = crypto.randomUUID();
	const claims = JSON.stringify({ sub: id, role: 'authenticated', aud: 'authenticated' });
	const sql = `
BEGIN;
SET LOCAL statement_timeout = '120s';
INSERT INTO auth.users (id, aud, role, email, instance_id) VALUES ('${id}', 'authenticated', 'authenticated', 'zz-probe-${role}@probe.invalid', '00000000-0000-0000-0000-000000000000');
INSERT INTO public.user_roles (user_id, role) VALUES ('${id}', '${role}');
${PROBE}
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '${claims}', true);
SELECT set_config('request.jwt.claim.sub', '${id}', true);
SELECT 'ROW', * FROM public.zz_probe_access();
SELECT 'COL', * FROM public.zz_probe_columns(ARRAY[${ALL_SENSITIVE.map((c) => `'${c}'`).join(', ')}]);
ROLLBACK;
`;
	const out = psql(sql).split('\n');
	const n = (v) => (v === '' ? null : Number(v));
	return {
		rows: out
			.filter((l) => l.startsWith('ROW|'))
			.map((l) => {
				const [, rel, kind, sel, upd, del, note] = l.split('|');
				return { role, rel, kind, sel: n(sel), upd: n(upd), del: n(del), note: note || '' };
			}),
		cols: out
			.filter((l) => l.startsWith('COL|'))
			.map((l) => {
				const [, col, seen] = l.split('|');
				return { role, col, seen: n(seen) };
			}),
	};
}

// Totals as the owner sees them (no RLS): «sees 12 of 6374».
const totals = Object.fromEntries(
	psql(`SELECT 'T', relname, (xpath('/row/c/text()', query_to_xml(format('SELECT count(*) AS c FROM public.%I', relname), false, true, '')))[1]::text
        FROM pg_class WHERE relnamespace = 'public'::regnamespace AND relkind IN ('r','v','m') ORDER BY 1;`)
		.split('\n')
		.filter((l) => l.startsWith('T|'))
		.map((l) => {
			const [, rel, n] = l.split('|');
			return [rel, Number(n)];
		}),
);

const rows = [];
const cols = [];
for (const role of ROLES) {
	process.stderr.write(`probando ${role}…\n`);
	const r = runAs(role);
	rows.push(...r.rows);
	cols.push(...r.cols);
}

// Make sure nothing survived the rollbacks.
const left = psql(`SELECT count(*) FROM auth.users WHERE email LIKE 'zz-probe-%@probe.invalid';`).trim();
if (left !== '0') {
	console.error(`✗ quedaron ${left} usuarios de prueba: revisar`);
	process.exit(1);
}

if (csvFile) {
	const lines = ['rol,tabla,tipo,total,lee,actualiza,borra,nota'];
	for (const r of rows) lines.push([r.role, r.rel, r.kind, totals[r.rel] ?? '', r.sel, r.upd ?? '', r.del ?? '', JSON.stringify(r.note)].join(','));
	fs.writeFileSync(csvFile, lines.join('\n'));
}
console.log(JSON.stringify({ roles: ROLES, totals, rows, cols, sensitive: SENSITIVE }));
