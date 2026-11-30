-- Roles: lo único propio que tiene staging sobre los roles de Supabase son los
-- tiempos máximos por consulta (supabase db dump --role-only, 2026-11-30).
-- Escrito a mano: un proyecto nuevo ya trae los roles; esto sólo los ajusta.

ALTER ROLE "anon" SET "statement_timeout" TO '3s';
ALTER ROLE "authenticated" SET "statement_timeout" TO '8s';
ALTER ROLE "authenticator" SET "statement_timeout" TO '8s';
