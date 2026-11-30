// Permissions, exactly as the dump says — not as the new database guesses.
//
// Found 2026-11-30 (C1, comparing a database built from the baseline with the
// cloud, item by item): a fresh Supabase database has ALTER DEFAULT PRIVILEGES
// that grant every new table and function to anon/authenticated. pg_dump only
// writes ACLs as differences from Postgres' plain defaults, so it never revokes
// those automatic grants. Result: 14 tables and 42 functions came out MORE open
// than the cloud — anon could execute calculate_monthly_payroll, which the
// lockdown (2026-11-13) had limited to service_role. The local restore (E2) had
// the same hole.
//
// Fix: strip every privilege the three API roles hold on public objects, then
// replay the dump's own GRANT/REVOKE lines. PUBLIC is left alone: the dump
// assumes its normal default (EXECUTE on functions), and functions like
// has_role really are callable by everyone on the cloud.

const API_ROLES = 'anon, authenticated, service_role';

/** SQL that leaves public's tables, sequences and functions with the dump's exact ACLs. */
export function buildAclReset(schemaSql) {
	const lines = schemaSql
		.replace(/\r\n/g, '\n')
		.split('\n')
		.filter((l) => /^(GRANT|REVOKE) .* ON (TABLE|FUNCTION|SEQUENCE) "public"\./.test(l));
	if (lines.length === 0) throw new Error('acl-reset: the schema dump has no GRANT/REVOKE lines for public');
	return [
		'-- Permisos exactos del dump (scripts/lib/acl-reset.mjs explica por qué).',
		`REVOKE ALL ON ALL TABLES IN SCHEMA public FROM ${API_ROLES};`,
		`REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM ${API_ROLES};`,
		`REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM ${API_ROLES};`,
		'',
		...lines,
		'',
	].join('\n');
}
