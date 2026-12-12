$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$env:PGCLIENTENCODING = 'UTF8'
foreach ($f in @('01_schema','02_seed','03_queries','04_checks','06_extras')) {
  & psql -X -U postgres -d library_db -v ON_ERROR_STOP=1 -a -f "$f.sql" -o "evidence/${f}_actual.txt"
  if ($LASTEXITCODE -ne 0) { throw "SQL failed: $f" }
}
& psql -X -U postgres -d library_index_test -v ON_ERROR_STOP=1 -a -f 05_indexes.sql -o evidence/05_indexes_actual.txt
