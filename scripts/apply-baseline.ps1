# Builds an EMPTY database from supabase/baseline/ (C1 of plan.md).
#
#   $env:PGPASSWORD = '<pw>'   # keeps the password out of the command line and history
#   powershell -File scripts/apply-baseline.ps1 -DbUrl "postgresql://postgres@<host>:5432/postgres"
#
# Runs psql inside the local Supabase db container (so Docker Desktop and the
# local stack must be up); the container reaches the target over the network.
# For a database on this machine use host.docker.internal instead of 127.0.0.1.
#
# Safety:
#   - refuses staging (sgnbbatucphbqhahgczq): staging is the SOURCE;
#   - refuses any database that already has tables in public: a baseline is
#     for an empty database only, never on top of data;
#   - each file runs in one transaction and stops at the first error.
#
# Afterwards: node scripts/compare-db-structure.mjs "<same url>"
param(
	[Parameter(Mandatory = $true)][string]$DbUrl,
	[string]$Container = 'supabase_db_sgnbbatucphbqhahgczq'
)
$ErrorActionPreference = 'Continue'
# Pass PGPASSWORD into the container when it is set in this session. `-e NAME`
# with no value makes docker copy it from this environment, so the password is
# not on any command line.
$pg = @(); if ($env:PGPASSWORD) { $pg = @('-e', 'PGPASSWORD') }
$root = Split-Path -Parent $PSScriptRoot
$files = '00_roles', '01_schema', '01b_permissions', '02_platform', '03_config', '04_history'

if ($DbUrl -match 'sgnbbatucphbqhahgczq') { Write-Host 'REFUSED: that is staging, the source of the baseline.' -ForegroundColor Red; exit 1 }
foreach ($f in $files) { if (-not (Test-Path "$root/supabase/baseline/$f.sql")) { Write-Host "Missing supabase/baseline/$f.sql (node scripts/build-baseline.mjs)" -ForegroundColor Red; exit 1 } }

$tables = docker exec @pg $Container psql $DbUrl -Atc "select count(*) from information_schema.tables where table_schema = 'public'" 2>&1
if ($LASTEXITCODE -ne 0) { Write-Host "Cannot connect: $tables" -ForegroundColor Red; exit 1 }
if ([int]$tables -gt 0) { Write-Host "REFUSED: the target already has $tables tables in public. The baseline is for an empty database." -ForegroundColor Red; exit 1 }

$sw = [Diagnostics.Stopwatch]::StartNew()
foreach ($f in $files) {
	docker cp "$root/supabase/baseline/$f.sql" "${Container}:/tmp/baseline_$f.sql" | Out-Null
	$out = docker exec @pg $Container psql $DbUrl -q -v ON_ERROR_STOP=1 -1 -f "/tmp/baseline_$f.sql" 2>&1 | ForEach-Object { "$_" }
	$code = $LASTEXITCODE
	$errors = @($out | Where-Object { $_ -cmatch 'ERROR:' })
	Write-Host ("== {0}: exit {1}, {2} errors" -f $f, $code, $errors.Count)
	if ($code -ne 0) { $errors + ($out | Select-Object -Last 3) | Select-Object -First 8 | ForEach-Object { Write-Host "   $_" -ForegroundColor Red }; exit 1 }
}
Write-Host ("== Baseline applied in {0:N0} s" -f $sw.Elapsed.TotalSeconds)
docker exec @pg $Container psql $DbUrl -At `
	-c "select 'tables ' || count(*) from information_schema.tables where table_schema = 'public'" `
	-c "select 'migrations ' || count(*) || ', last ' || max(version) from supabase_migrations.schema_migrations" `
	-c "select 'role permissions ' || count(*) from public.ot_role_transitions"
