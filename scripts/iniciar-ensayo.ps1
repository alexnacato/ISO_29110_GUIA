param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9][a-z0-9_-]{0,31}$')]
    [string]$Nombre,

    [ValidateRange(8083, 65535)]
    [int]$Puerto = 8083
)

$ErrorActionPreference = 'Stop'
$proyecto = 'iso29110_ensayo_' + $Nombre.ToLowerInvariant()
$compose = Join-Path $PSScriptRoot '..\compose.demo.yaml'
$puertoAnterior = $env:DEMO_PORT

try {
    $env:DEMO_PORT = [string]$Puerto
    docker compose -f $compose -p $proyecto up -d --build
    if ($LASTEXITCODE -ne 0) {
        throw "Docker no pudo iniciar el ensayo $proyecto."
    }
} finally {
    $env:DEMO_PORT = $puertoAnterior
}

$url = "http://127.0.0.1:$Puerto/"
$limite = [DateTime]::UtcNow.AddSeconds(60)
do {
    try {
        Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 3 | Out-Null
        Write-Output "Ensayo $proyecto disponible en $url"
        return
    } catch {
        if ([DateTime]::UtcNow -ge $limite) { break }
        Start-Sleep -Seconds 2
    }
} while ([DateTime]::UtcNow -lt $limite)

docker compose -f $compose -p $proyecto logs --tail 20 app
throw "La aplicacion del ensayo $proyecto no respondio en $url"
