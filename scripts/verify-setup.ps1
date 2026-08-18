<#
    Overenie celej konfiguracie v repozitari.

    Kontroluje:
      - platnost .mcp.json a jeho obsah
      - .claude/settings.json vratane ciest v hookoch
      - frontmatter vsetkych subagentov (name, description) a zhodu s nazvom suboru
      - frontmatter vsetkych skillov a zhodu s nazvom adresara
      - existenciu skriptov, na ktore sa odkazuje
      - sekcie [mcp_servers.*] v codex/config.toml oproti .mcp.json

    Pouzitie:
        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-setup.ps1
#>

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

$errors   = 0
$warnings = 0

function Ok   ($m) { Write-Host "  [OK]   $m" -ForegroundColor Green }
function Warn ($m) { Write-Host "  [WARN] $m" -ForegroundColor Yellow; $script:warnings++ }
function Fail ($m) { Write-Host "  [FAIL] $m" -ForegroundColor Red;    $script:errors++ }

function Get-Frontmatter {
    param([string]$Path)

    $lines = Get-Content -Path $Path -Encoding utf8
    if ($lines.Count -lt 3 -or $lines[0].Trim() -ne '---') { return $null }

    $result = @{}
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { break }
        if ($lines[$i] -match '^\s*([A-Za-z0-9_-]+)\s*:\s*(.+)$') {
            $result[$Matches[1]] = $Matches[2].Trim()
        }
    }
    return $result
}

Write-Host ""
Write-Host "=== 1. .mcp.json ===" -ForegroundColor Cyan
if (Test-Path '.mcp.json') {
    try {
        $mcp = Get-Content '.mcp.json' -Raw -Encoding utf8 | ConvertFrom-Json
        $mcpNames = @($mcp.mcpServers.PSObject.Properties.Name)
        Ok "platny JSON, serverov: $($mcpNames.Count) ($($mcpNames -join ', '))"
    } catch {
        Fail "neplatny JSON: $($_.Exception.Message)"
        $mcpNames = @()
    }
} else {
    Fail ".mcp.json neexistuje"
    $mcpNames = @()
}

Write-Host ""
Write-Host "=== 2. .claude/settings.json ===" -ForegroundColor Cyan
if (Test-Path '.claude/settings.json') {
    try {
        $settings = Get-Content '.claude/settings.json' -Raw -Encoding utf8 | ConvertFrom-Json
        Ok "platny JSON"

        $enabled = @($settings.enabledMcpjsonServers)
        foreach ($n in $mcpNames) {
            if ($settings.enableAllProjectMcpServers -or $enabled -contains $n) { Ok "server '$n' je povoleny" }
            else { Warn "server '$n' nie je v enabledMcpjsonServers" }
        }

        # Hooky - existuju skripty, na ktore ukazuju?
        $json = Get-Content '.claude/settings.json' -Raw -Encoding utf8
        $hookPaths = [regex]::Matches($json, '\$CLAUDE_PROJECT_DIR/([^"\\ ]+\.ps1)')
        foreach ($h in $hookPaths) {
            $p = $h.Groups[1].Value
            if (Test-Path $p) { Ok "hook skript existuje: $p" }
            else { Fail "hook odkazuje na neexistujuci skript: $p" }
        }
        if ($hookPaths.Count -eq 0) { Warn "v settings.json nie su definovane ziadne hooky" }
    } catch {
        Fail "neplatny JSON: $($_.Exception.Message)"
    }
} else {
    Fail ".claude/settings.json neexistuje"
}

Write-Host ""
Write-Host "=== 3. Subagenti (.claude/agents) ===" -ForegroundColor Cyan
$agentFiles = @(Get-ChildItem '.claude/agents/*.md' -ErrorAction SilentlyContinue)
if ($agentFiles.Count -eq 0) { Fail "ziadni subagenti" }
foreach ($f in $agentFiles) {
    $fm = Get-Frontmatter $f.FullName
    if ($null -eq $fm)          { Fail "$($f.Name): chyba YAML frontmatter"; continue }
    if (-not $fm.ContainsKey('name'))        { Fail "$($f.Name): chyba pole 'name'"; continue }
    if (-not $fm.ContainsKey('description')) { Fail "$($f.Name): chyba pole 'description'"; continue }

    $expected = $f.BaseName
    if ($fm['name'] -ne $expected) { Fail "$($f.Name): name '$($fm['name'])' != nazov suboru '$expected'" }
    elseif ($fm['description'].Length -lt 40) { Warn "$($f.Name): velmi kratky description - agent ho nemusi najst" }
    else { Ok "$($f.Name) (model: $(if ($fm.ContainsKey('model')) { $fm['model'] } else { 'inherit' }))" }
}

Write-Host ""
Write-Host "=== 4. Skills (.claude/skills) ===" -ForegroundColor Cyan
$skillDirs = @(Get-ChildItem '.claude/skills' -Directory -ErrorAction SilentlyContinue)
if ($skillDirs.Count -eq 0) { Fail "ziadne skills" }
foreach ($d in $skillDirs) {
    $skillFile = Join-Path $d.FullName 'SKILL.md'
    if (-not (Test-Path $skillFile)) { Fail "$($d.Name): chyba SKILL.md"; continue }

    $fm = Get-Frontmatter $skillFile
    if ($null -eq $fm)                        { Fail "$($d.Name): chyba frontmatter"; continue }
    if (-not $fm.ContainsKey('name'))         { Fail "$($d.Name): chyba pole 'name'"; continue }
    if (-not $fm.ContainsKey('description'))  { Fail "$($d.Name): chyba pole 'description'"; continue }
    if ($fm['name'] -ne $d.Name)              { Fail "$($d.Name): name '$($fm['name'])' != nazov adresara" ; continue }

    Ok "$($d.Name)"

    # Skripty spomenute v SKILL.md musia existovat
    $body = Get-Content $skillFile -Raw -Encoding utf8
    foreach ($m in [regex]::Matches($body, '\.claude/skills/[A-Za-z0-9_/-]+\.(ps1|py|sh)')) {
        if (Test-Path $m.Value) { Ok "  odkazovany skript existuje: $($m.Value)" }
        else { Fail "  $($d.Name): odkaz na neexistujuci skript $($m.Value)" }
    }
}

Write-Host ""
Write-Host "=== 5. Prikazy (.claude/commands) ===" -ForegroundColor Cyan
foreach ($f in @(Get-ChildItem '.claude/commands/*.md' -ErrorAction SilentlyContinue)) {
    $fm = Get-Frontmatter $f.FullName
    if ($null -eq $fm -or -not $fm.ContainsKey('description')) { Warn "$($f.Name): chyba 'description'" }
    else { Ok "/$($f.BaseName)" }
}

Write-Host ""
Write-Host "=== 6. Codex (codex/config.toml) ===" -ForegroundColor Cyan
if (Test-Path 'codex/config.toml') {
    $codexServers = @(Select-String -Path 'codex/config.toml' -Pattern '^\[mcp_servers\.([^\].]+)\]' |
                      ForEach-Object { $_.Matches[0].Groups[1].Value })
    Ok "serverov v config.toml: $($codexServers.Count) ($($codexServers -join ', '))"

    foreach ($n in $mcpNames) {
        if ($codexServers -contains $n) { Ok "'$n' je v oboch konfiguraciach" }
        else { Warn "'$n' je v .mcp.json, ale chyba v codex/config.toml" }
    }
    foreach ($n in $codexServers) {
        if ($mcpNames -notcontains $n) { Warn "'$n' je v codex/config.toml, ale chyba v .mcp.json" }
    }

    if (Select-String -Path 'codex/config.toml' -Pattern '^\[(plugins|marketplaces)\.' -Quiet) {
        Fail "config.toml obsahuje pluginy alebo marketplaces - v tomto repozitari nie su povolene"
    } else {
        Ok "bez pluginov a marketplaces"
    }
} else {
    Fail "codex/config.toml neexistuje"
}

Write-Host ""
Write-Host "=== 7. Tajomstva ===" -ForegroundColor Cyan
$suspects = @(Get-ChildItem -Recurse -File -Include '*.json', '*.toml', '*.md', '*.ps1' -ErrorAction SilentlyContinue |
              Where-Object { $_.FullName -notmatch '\\\.git\\' } |
              Select-String -Pattern '(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)')
if ($suspects) {
    foreach ($s in $suspects) { Fail "mozne tajomstvo: $($s.Path):$($s.LineNumber)" }
} else {
    Ok "ziadne tokeny ani kluce v repozitari"
}

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
if ($errors -eq 0 -and $warnings -eq 0) {
    Write-Host "Vsetko v poriadku." -ForegroundColor Green
    exit 0
} elseif ($errors -eq 0) {
    Write-Host "Bez chyb, upozorneni: $warnings" -ForegroundColor Yellow
    exit 0
} else {
    Write-Host "Chyb: $errors, upozorneni: $warnings" -ForegroundColor Red
    exit 1
}
