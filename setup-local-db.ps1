$ErrorActionPreference = 'Stop'

# Locate psql
$psql = 'C:\Program Files\PostgreSQL\19\bin\psql.exe'
if (-not (Test-Path -LiteralPath $psql)) {
  $psql = 'C:\Program Files\PostgreSQL\16\bin\psql.exe'
}
if (-not $psql -or -not (Test-Path -LiteralPath $psql)) {
  Write-Error 'psql.exe not found. Edit $psql to your PostgreSQL bin folder.'
  exit 1
}

$secure = Read-Host 'Enter the PostgreSQL "postgres" superuser password' -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
$env:PGPASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$sql = @'
do $do$
begin
  if not exists (select 1 from pg_roles where rolname = 'veltory') then
    create role veltory with login password 'veltory';
  else
    alter role veltory with login password 'veltory';
  end if;
end
$do$;

select 'create database veltory owner veltory'
where not exists (select from pg_database where datname = 'veltory') \gexec
'@

$tmp = Join-Path $env:TEMP 'veltory-create-role.sql'
# UTF8 with NO BOM - psql treats a BOM as a stray character before "do"
[System.IO.File]::WriteAllText($tmp, $sql, [System.Text.UTF8Encoding]::new($false))

try {
  Write-Host 'Creating role veltory and database veltory...'
  & $psql -U postgres -h localhost -v ON_ERROR_STOP=1 -q -f $tmp
  if ($LASTEXITCODE -ne 0) { throw 'psql failed' }

  # pgcrypto is not trusted on some servers; install it as superuser once.
  # Also force the database owner + schema rights so the app role can create tables.
  Write-Host 'Fixing database ownership, schema rights and pgcrypto...'
  & $psql -U postgres -h localhost -d postgres -v ON_ERROR_STOP=1 -q -c "alter database veltory owner to veltory"
  if ($LASTEXITCODE -ne 0) { throw 'database ownership fix failed' }
  & $psql -U postgres -h localhost -d veltory -v ON_ERROR_STOP=1 -q -c "create extension if not exists pgcrypto"
  if ($LASTEXITCODE -ne 0) { throw 'pgcrypto install failed' }
  & $psql -U postgres -h localhost -d veltory -v ON_ERROR_STOP=1 -q `
    -c "grant usage, create on schema public to veltory"
  if ($LASTEXITCODE -ne 0) { throw 'schema grant failed' }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
}

Write-Host 'Applying Veltory schema + demo data...'
Set-Location 'C:\Users\HP\Documents\Default Project'
& npm.cmd run db:setup
if ($LASTEXITCODE -ne 0) { throw 'db:setup failed' }

Write-Host ''
Write-Host 'DONE. Now run: npm.cmd run dev'
Write-Host 'Then open http://localhost:5173 and log in with admin@veltory.app / Admin@123'
