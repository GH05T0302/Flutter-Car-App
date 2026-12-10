# Runs the row-level security tests in supabase/tests against a throwaway local database.
# Needs Docker Desktop running. Never touches the hosted project.
$ErrorActionPreference = 'Stop'
$image = 'supabase/postgres:17.12.0.006'
$name = 'iamam-rls-test'
$root = Split-Path $PSScriptRoot -Parent
docker rm -f $name 2>$null | Out-Null
docker run -d --name $name -e POSTGRES_PASSWORD=postgres $image | Out-Null
try {
  do { Start-Sleep 2; docker exec $name pg_isready -U postgres -h localhost 2>$null | Out-Null } until ($LASTEXITCODE -eq 0)
  Start-Sleep 3 # the image finishes its own setup after the server first accepts connections
  function Invoke-Sql($file, $user) {
    Get-Content -Raw $file | docker exec -i $name psql -q -v ON_ERROR_STOP=1 -U $user -d postgres
    if ($LASTEXITCODE -ne 0) { throw "failed: $file" }
  }
  Invoke-Sql "$root/supabase/tests/storage_stub.sql" 'supabase_admin'
  Get-ChildItem "$root/supabase/migrations/*.sql" | Sort-Object Name | ForEach-Object { Invoke-Sql $_.FullName 'postgres' }
  $out = Get-Content -Raw "$root/supabase/tests/rls_test.sql" | docker exec -i $name psql -q -At -v ON_ERROR_STOP=1 -U supabase_admin -d postgres
  $out
  if ($LASTEXITCODE -ne 0 -or ($out -match '^not ok' ) -or -not ($out -match '^ok')) { throw 'RLS tests failed' }
  'All RLS tests passed.'
} finally {
  docker rm -f $name | Out-Null
}
