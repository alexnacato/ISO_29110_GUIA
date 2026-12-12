# Export the fourteen catalog cards from the team documents.
# Run from repository root: powershell -NoProfile -ExecutionPolicy Bypass -File app/tool/build_catalog_parts.ps1
# Checklist approval is separate from information-card review.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$docs = Join-Path $root 'docs\catalogo'
$assets = Join-Path $root 'app\assets\parts'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$parts = [ordered]@{
    '29110-1-1' = @{ edition = '2024'; access = 'free' }
    '29110-1-2' = @{ edition = '2024'; access = 'free' }
    '29110-2-1' = @{ edition = '2015'; access = 'paid' }
    '29110-4-1' = @{ edition = '2018'; access = 'paid' }
    '29110-3-1' = @{ edition = '2020'; access = 'paid' }
    '29110-3-2' = @{ edition = '2018 (enmienda 2025)'; access = 'paid' }
    '29110-5-1-1' = @{ edition = '2025'; access = 'free' }
    '29110-5-1-2' = @{ edition = '2025'; access = 'free' }
    '29110-5-1-3' = @{ edition = 'TR 2017; reemplazo en publicación (2026-12)'; access = 'paid'; sourceUrl = 'https://www.iso.org/standard/86298.html' }
    '29110-5-1-4' = @{ edition = 'TR 2018; reemplazo en publicación (2026-12)'; access = 'paid'; sourceUrl = 'https://www.iso.org/standard/86299.html' }
    '29110-5-3' = @{ edition = 'TR 2018; reemplazo en publicación (2026-12)'; access = 'paid'; sourceUrl = 'https://www.iso.org/standard/86302.html' }
    '29110-5-4' = @{ edition = '2025'; access = 'free' }
    '29110-5-6-1' = @{ edition = 'TR 2015; reemplazo en publicación (2026-12)'; access = 'free'; sourceUrl = 'https://www.iso.org/standard/86341.html' }
    '29110-5-6-2' = @{ edition = 'TR 2014; reemplazo en publicación (2026-12)'; access = 'free'; sourceUrl = 'https://www.iso.org/standard/86342.html' }
}

function Section([string]$document, [string[]]$headings) {
    foreach ($heading in $headings) {
        $pattern = '(?ms)^### ' + [regex]::Escape($heading) + '\s*\n\s*\n(.*?)(?=^### |^## |\z)'
        $match = [regex]::Match($document, $pattern)
        if ($match.Success) { return $match.Groups[1].Value.Trim() }
    }
    throw "Falta sección: $($headings -join ' / ')"
}

function Plain([string]$markdown) {
    $value = [regex]::Replace($markdown, '\[(.*?)\]\(https?://[^)]+\)', '$1')
    $value = [regex]::Replace($value, '\*\*(.*?)\*\*', '$1')
    $value = [regex]::Replace($value, '(?<!\*)\*([^*]+)\*', '$1')
    $value = [regex]::Replace($value, '_([^_]+)_', '$1')
    return $value.Replace('`', '').Trim()
}

foreach ($code in $parts.Keys) {
    $document = [IO.File]::ReadAllText((Join-Path $docs "$code.md"), [Text.Encoding]::UTF8)
    $document = [regex]::Replace($document, '\r+\n?', "`n")
    if ($document -match '(?m)^(<<<<<<<|=======|>>>>>>>)') { throw "Conflicto sin resolver: $code" }

    $status = [regex]::Match($document, '(?m)^\|\s*Estado de ficha\s*\|\s*([^|]+)')
    $consulted = [regex]::Match($document, '(?m)^\|\s*Fecha de consulta\s*\|\s*(\d{4}-\d{2}-\d{2})')
    $source = [regex]::Match($document, '\*\*URL que abrirá el botón de la aplicación:\*\*\s*(https://[^\s)]+)')
    if (-not $source.Success) {
        $source = [regex]::Match($document, '\*\*Botón M3:\*\*[^\n]*\((https://[^)]+)\)')
    }
    if (-not $status.Success -or -not $consulted.Success -or -not $source.Success) {
        throw "Faltan estado, fecha o fuente oficial en $code"
    }
    $reviewStatus = if ($status.Groups[1].Value.Trim().StartsWith('Aprobada')) { 'approved' } else { 'pending' }

    if ($document -match '(?m)^### Propósito\s*$') {
        $purpose = Section $document @('Propósito')
        $audience = Section $document @('Audiencia')
    } else {
        $blocks = (Section $document @('Propósito y audiencia')) -split '\n\s*\n', 2
        $purpose = $blocks[0]
        $audience = if ($blocks.Count -eq 2) { $blocks[1] } else { '' }
    }
    if ($document -match '(?m)^### Perfiles relacionados\s*$') {
        $profiles = Section $document @('Perfiles relacionados')
        $relationships = Section $document @('Normas vinculadas')
    } else {
        $blocks = (Section $document @('Perfil y relación con otras partes')) -split '\n\s*\n', 2
        $profiles = $blocks[0]
        $relationships = if ($blocks.Count -eq 2) { $blocks[1] } else { '' }
    }

    $card = [ordered]@{
        code = $code
        edition = $parts[$code].edition
        introduction = Plain (Section $document @('Introducción propia'))
        purpose = Plain $purpose
        audience = Plain $audience
        profiles = Plain $profiles
        content = Plain (Section $document @('Contenido principal que se pudo verificar', 'Contenido principal verificado'))
        relationships = Plain $relationships
        citation = Plain (Section $document @('Referencia bibliográfica', 'Referencias bibliográficas'))
        sourceUrl = if ($parts[$code].sourceUrl) { $parts[$code].sourceUrl } else { $source.Groups[1].Value }
        consultedOn = $consulted.Groups[1].Value
        access = $parts[$code].access
        reviewStatus = $reviewStatus
    }
    [IO.File]::WriteAllText((Join-Path $assets "$code.json"),
        (($card | ConvertTo-Json -Depth 3) + "`n"), $utf8)
}
[IO.File]::WriteAllText((Join-Path $assets 'index.json'),
    ((@($parts.Keys | ForEach-Object { "$_.json" }) | ConvertTo-Json) + "`n"), $utf8)
