param(
    [ValidateRange(1024, 65535)]
    [int]$Puerto = 8083
)

$ErrorActionPreference = 'Stop'
$snapshotFolder = Join-Path $PSScriptRoot '..\output\demo-local'
$archiveName = 'antes-de-exponer.tar.gz'
$archivePath = Join-Path $snapshotFolder $archiveName
$image = 'iso29110-demo:antes-de-exponer'
$container = "iso29110-demo-restaurada-$Puerto"

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker terminó con código $LASTEXITCODE. Puedes reintentar con otro puerto."
    }
}

if (-not (Test-Path -LiteralPath $archivePath -PathType Leaf)) {
    throw "No se encontró la copia guardada en $archivePath."
}

$existing = Invoke-Docker ps -a --filter "name=^/${container}$" --format '{{.Names}}'
if ($existing -or (Get-NetTCPConnection -LocalPort $Puerto -State Listen -ErrorAction SilentlyContinue)) {
    throw "El puerto $Puerto ya está en uso. Indica uno libre con -Puerto."
}

Invoke-Docker image inspect $image --format '{{.Id}}' | Out-Null
$snapshotFolder = (Resolve-Path -LiteralPath $snapshotFolder).Path
$volume = 'iso29110_demo_restaurada_' + [guid]::NewGuid().ToString('N')
Invoke-Docker volume create $volume | Out-Null
$dataMount = "type=volume,source=$volume,target=/data"
$backupMount = "type=bind,source=$snapshotFolder,target=/snapshot,readonly"

Invoke-Docker run --rm --network none --mount $dataMount --mount $backupMount `
    $image tar -xzf "/snapshot/$archiveName" -C /data
Invoke-Docker run -d --name $container -p "127.0.0.1:${Puerto}:8080" `
    --mount $dataMount $image dart run bin/serve.dart /data/espe-demo-v1/datos.sqlite /opt/web | Out-Null

Write-Output "Copia restaurada en http://127.0.0.1:$Puerto/"
