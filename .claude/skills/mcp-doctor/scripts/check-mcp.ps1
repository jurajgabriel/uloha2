<#
    Diagnostika MCP konfiguracie pre Claude Code (.mcp.json) a pre Codex (~/.codex/config.toml).

    Pouzitie:
        powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/mcp-doctor/scripts/check-mcp.ps1
#>

param(
    [string]$McpJsonPath = ".mcp.json"
)

$ErrorActionPreference = 'Stop'
$problems = 0

function Write-Ok   ($m) { Write-Host "  [OK]   $m" -ForegroundColor Green }
function Write-Warn ($m) { Write-Host "  [WARN] $m" -ForegroundColor Yellow }
function Write-Fail ($m) { Write-Host "  [FAIL] $m" -ForegroundColor Red }

Write-Host ""
Write-Host "=== 1. Spustace programy ===" -ForegroundColor Cyan
foreach ($exe in @('node', 'npx', 'uvx', 'git')) {
    $cmd = Get-Command $exe -ErrorAction SilentlyContinue
    if ($cmd) { Write-Ok "$exe -> $($cmd.Source)" }
    else      { Write-Warn "$exe sa nenasiel v PATH (servery, ktore ho pouzivaju, nenabehnu)" }
}

Write-Host ""
Write-Host "=== 2. .mcp.json ===" -ForegroundColor Cyan
if (-not (Test-Path $McpJsonPath)) {
    Write-Fail "Subor $McpJsonPath neexistuje."
    exit 1
}

try {
    $mcp = Get-Content $McpJsonPath -Raw -Encoding utf8 | ConvertFrom-Json
    Write-Ok "JSON je platny."
} catch {
    Write-Fail "Neplatny JSON: $($_.Exception.Message)"
    exit 1
}

if (-not $mcp.mcpServers) {
    Write-Fail "Chyba korenovy kluc 'mcpServers'."
    exit 1
}

$servers = @($mcp.mcpServers.PSObject.Properties)
Write-Host "  Najdenych serverov: $($servers.Count)"

foreach ($s in $servers) {
    $name = $s.Name
    $cfg  = $s.Value
    Write-Host ""
    Write-Host "  --- $name ---"

    $type = if ($cfg.type) { $cfg.type } else { 'stdio' }

    if ($type -eq 'stdio') {
        if (-not $cfg.command) {
            Write-Fail "chyba 'command'"
            $problems++
        } else {
            $exists = Get-Command $cfg.command -ErrorAction SilentlyContinue
            if ($exists) {
                Write-Ok "command '$($cfg.command)' je dostupny"
            } else {
                Write-Fail "command '$($cfg.command)' nie je v PATH"
                $problems++
            }
        }
    } else {
        if (-not $cfg.url) {
            Write-Fail "typ '$type' vyzaduje 'url'"
            $problems++
        } else {
            Write-Ok "url $($cfg.url)"
        }
    }

    # Premenne prostredia pouzite v args/env - format ${NAZOV} alebo ${NAZOV:-default}
    $blob = ($cfg | ConvertTo-Json -Depth 10)
    $found = [regex]::Matches($blob, '\$\{([A-Za-z_][A-Za-z0-9_]*)(:-[^}]*)?\}')
    foreach ($f in $found) {
        $varName    = $f.Groups[1].Value
        $hasDefault = $f.Groups[2].Success
        $val        = [Environment]::GetEnvironmentVariable($varName)
        if ($val) {
            Write-Ok "premenna $varName je nastavena"
        } elseif ($hasDefault) {
            Write-Warn "premenna $varName nie je nastavena, pouzije sa zabudovany default"
        } else {
            Write-Fail "premenna $varName nie je nastavena a nema default"
            $problems++
        }
    }
}

Write-Host ""
Write-Host "=== 3. Povolenie serverov v .claude/settings.json ===" -ForegroundColor Cyan
$settingsPath = ".claude/settings.json"
if (Test-Path $settingsPath) {
    $settings = Get-Content $settingsPath -Raw -Encoding utf8 | ConvertFrom-Json
    if ($settings.enableAllProjectMcpServers) {
        Write-Ok "enableAllProjectMcpServers = true (povolene su vsetky)"
    } elseif ($settings.enabledMcpjsonServers) {
        $enabled = @($settings.enabledMcpjsonServers)
        foreach ($s in $servers) {
            if ($enabled -contains $s.Name) {
                Write-Ok "$($s.Name) je povoleny"
            } else {
                Write-Warn "$($s.Name) NIE je v enabledMcpjsonServers - agent ho neuvidi"
                $problems++
            }
        }
    } else {
        Write-Warn "Ani 'enabledMcpjsonServers' ani 'enableAllProjectMcpServers' nie su nastavene."
    }
} else {
    Write-Warn "$settingsPath neexistuje."
}

Write-Host ""
Write-Host "=== 4. Codex (~/.codex/config.toml) ===" -ForegroundColor Cyan
$codexCfg = Join-Path $HOME ".codex/config.toml"
if (Test-Path $codexCfg) {
    $lines = Select-String -Path $codexCfg -Pattern '^\[mcp_servers\.([^\].]+)\]'
    if ($lines) {
        foreach ($l in $lines) { Write-Ok "server: $($l.Matches[0].Groups[1].Value)" }
    } else {
        Write-Warn "V config.toml nie su ziadne [mcp_servers.*] sekcie."
    }
} else {
    Write-Warn "Codex konfiguracia sa nenasla (Codex zrejme nie je nainstalovany)."
}

Write-Host ""
if ($problems -eq 0) {
    Write-Host "Hotovo - nenasli sa ziadne problemy." -ForegroundColor Green
    exit 0
} else {
    Write-Host "Hotovo - problemov na vyriesenie: $problems" -ForegroundColor Yellow
    exit 1
}
