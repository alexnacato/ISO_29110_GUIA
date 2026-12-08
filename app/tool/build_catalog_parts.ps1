# Export approved information cards from the team catalog documents.
# Run from anywhere: powershell -File app/tool/build_catalog_parts.ps1
# Checklist approval is separate; these JSON files contain informational cards.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$docs = Join-Path $root 'docs\catalogo'
$assets = Join-Path $root 'app\assets\parts'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$codes = @('29110-3-1', '29110-5-3', '29110-5-6-1', '29110-5-6-2')
$accessByCode = @{
    '29110-3-1' = 'paid'
    '29110-5-3' = 'paid'
    '29110-5-6-1' = 'free'
    '29110-5-6-2' = 'free'
}

function Section([string]$document, [string]$heading) {
    $pattern = '(?ms)^### ' + [regex]::Escape($heading) + '\r?\n\r?\n(.*?)(?=^### |^## |\z)'
    $match = [regex]::Match($document, $pattern)
    if (-not $match.Success) { throw "Falta la sección $heading" }
    return $match.Groups[1].Value.Trim()
}

function Plain([string]$markdown) {
    $value = [regex]::Replace($markdown, '\*\*(.*?)\*\*', '$1')
    $value = [regex]::Replace($value, '(?<!\*)\*([^*]+)\*', '$1')
    $value = [regex]::Replace($value, '_([^_]+)_', '$1')
    return $value.Replace('`', '').Trim()
}

foreach ($code in $codes) {
    $document = [IO.File]::ReadAllText((Join-Path $docs "$code.md"), [Text.Encoding]::UTF8)
    if ($document -match '(?m)^(<<<<<<<|=======|>>>>>>>)') { throw "Conflicto sin resolver: $code" }

    $status = [regex]::Match($document, '(?m)^\|\s*Estado de ficha\s*\|\s*([^|]+)')
    if (-not $status.Success -or -not $status.Groups[1].Value.Trim().StartsWith('Aprobada')) {
        throw "La ficha $code aún no está aprobada"
    }
    $edition = [regex]::Match($document, [regex]::Escape($code) + ':(\d{4})')
    $consulted = [regex]::Match($document, '(?m)^\|\s*Fecha de consulta\s*\|\s*(\d{4}-\d{2}-\d{2})')
    $source = [regex]::Match($document, '\*\*URL que abrirá el botón de la aplicación:\*\* (https://[^\s)]+)')
    if (-not $edition.Success -or -not $consulted.Success -or -not $source.Success) {
        throw "Faltan edición, fecha o fuente oficial en $code"
    }
    $purposeAndAudience = (Section $document 'Propósito y audiencia') -split '\r?\n\r?\n', 2
    $profileAndRelations = (Section $document 'Perfil y relación con otras partes') -split '\r?\n\r?\n', 2
    if ($purposeAndAudience.Count -ne 2 -or $profileAndRelations.Count -ne 2) {
        throw "Faltan audiencia o relaciones en $code"
    }

    $card = [ordered]@{
        code = $code
        edition = $edition.Groups[1].Value
        introduction = Plain (Section $document 'Introducción propia')
        purpose = Plain $purposeAndAudience[0]
        audience = Plain $purposeAndAudience[1]
        profiles = Plain $profileAndRelations[0]
        content = Plain (Section $document 'Contenido principal que se pudo verificar')
        relationships = Plain $profileAndRelations[1]
        citation = Plain (Section $document 'Referencia bibliográfica')
        sourceUrl = $source.Groups[1].Value
        consultedOn = $consulted.Groups[1].Value
        access = $accessByCode[$code]
    }
    [IO.File]::WriteAllText((Join-Path $assets "$code.json"),
        (($card | ConvertTo-Json -Depth 3) + "`n"), $utf8)
}
[IO.File]::WriteAllText((Join-Path $assets 'index.json'),
    ((@($codes | ForEach-Object { "$_.json" }) | ConvertTo-Json) + "`n"), $utf8)
