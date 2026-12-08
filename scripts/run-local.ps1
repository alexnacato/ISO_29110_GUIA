param(
  [string]$DataDirectory,
  [string]$Username = 'alexander',
  [string]$DisplayName = 'Alexander Ñacato',
  [ValidateRange(1, 65535)][int]$Port = 8080,
  [switch]$SkipBuild,
  [switch]$InitializeAdmin
)

$ErrorActionPreference = 'Stop'
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$appDirectory = Join-Path $repoRoot 'app'
$serverDirectory = Join-Path $repoRoot 'server'
$webDirectory = Join-Path $appDirectory 'build\web'
if ([string]::IsNullOrWhiteSpace($DataDirectory)) {
  $DataDirectory = Join-Path $repoRoot 'data'
}
$resolvedDataDirectory = [IO.Path]::GetFullPath($DataDirectory)
$resolvedWebDirectory = [IO.Path]::GetFullPath($webDirectory)
if ($resolvedDataDirectory.Equals($resolvedWebDirectory, [StringComparison]::OrdinalIgnoreCase) -or
    $resolvedDataDirectory.StartsWith($resolvedWebDirectory + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
  throw 'La base de datos debe estar fuera de app/build/web.'
}
$database = Join-Path $resolvedDataDirectory 'datos.sqlite'

Get-Command flutter -ErrorAction Stop | Out-Null
Get-Command dart -ErrorAction Stop | Out-Null

if (-not $SkipBuild) {
  Push-Location $appDirectory
  try {
    & flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Falló flutter pub get.' }
    & flutter build web
    if ($LASTEXITCODE -ne 0) { throw 'Falló flutter build web.' }
  } finally {
    Pop-Location
  }
}
if (-not (Test-Path (Join-Path $webDirectory 'index.html'))) {
  throw 'No existe app/build/web/index.html. Ejecuta el script sin -SkipBuild.'
}

New-Item -ItemType Directory -Path $resolvedDataDirectory -Force | Out-Null
Push-Location $serverDirectory
try {
  & dart pub get
  if ($LASTEXITCODE -ne 0) { throw 'Falló dart pub get.' }
  if ($InitializeAdmin -or -not (Test-Path $database)) {
    Write-Host 'Se solicitará la contraseña inicial en la terminal (mínimo 12 caracteres).'
    & dart run bin/init_admin.dart $database $Username $DisplayName
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo crear el administrador inicial.' }
  }
  $env:ISO29110_PORT = "$Port"
  Write-Host "Abre http://127.0.0.1:$Port en tu navegador. Pulsa Ctrl+C para detener el servicio."
  & dart run bin/serve.dart $database $webDirectory
  if ($LASTEXITCODE -ne 0) { throw 'El servicio terminó con un error.' }
} finally {
  Pop-Location
}
