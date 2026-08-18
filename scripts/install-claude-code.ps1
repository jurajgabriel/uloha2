<#
    Instalacia konfiguracie pre Claude Code.

    Projektova cast (.mcp.json, .claude/) funguje hned po naklonovani repozitara
    - staci v nom spustit `claude`. Tento skript sluzi na to, aby si subagentov
    a skills sprístupnil GLOBALNE (vo vsetkych projektoch) cez ~/.claude/.

    Pouzitie:
        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-claude-code.ps1
        powershell ... -File scripts/install-claude-code.ps1 -Scope Project   # len overi projekt
        powershell ... -File scripts/install-claude-code.ps1 -Force           # prepise existujuce
#>

param(
    [ValidateSet('Global', 'Project')]
    [string]$Scope = 'Global',
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$claudeHome = Join-Path $HOME '.claude'

function Copy-Tree {
    param([string]$Source, [string]$Target, [string]$Label)

    if (-not (Test-Path $Source)) {
        Write-Host "  [SKIP] $Label - zdroj neexistuje ($Source)" -ForegroundColor Yellow
        return
    }
    if (-not (Test-Path $Target)) {
        New-Item -ItemType Directory -Path $Target -Force | Out-Null
    }

    $items = Get-ChildItem -Path $Source
    foreach ($item in $items) {
        $dest = Join-Path $Target $item.Name
        if ((Test-Path $dest) -and -not $Force) {
            Write-Host "  [SKIP] $Label/$($item.Name) - uz existuje (pouzi -Force na prepis)" -ForegroundColor Yellow
            continue
        }
        Copy-Item -Path $item.FullName -Destination $Target -Recurse -Force
        Write-Host "  [OK]   $Label/$($item.Name)" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "=== Konfiguracia Claude Code ===" -ForegroundColor Cyan
Write-Host "Repozitar: $repoRoot"
Write-Host "Rozsah:    $Scope"
Write-Host ""

# --- 1. Kontrola projektovej casti ---------------------------------------
Write-Host "1. Projektova cast" -ForegroundColor Cyan
foreach ($f in @('.mcp.json', '.claude/settings.json', 'CLAUDE.md', 'AGENTS.md')) {
    $p = Join-Path $repoRoot $f
    if (Test-Path $p) { Write-Host "  [OK]   $f" -ForegroundColor Green }
    else { Write-Host "  [FAIL] $f chyba" -ForegroundColor Red }
}

if ($Scope -eq 'Project') {
    Write-Host ""
    Write-Host "Hotovo. Spusti 'claude' v adresari repozitara." -ForegroundColor Green
    exit 0
}

# --- 2. Globalna instalacia subagentov a skillov -------------------------
Write-Host ""
Write-Host "2. Subagenti -> $claudeHome\agents" -ForegroundColor Cyan
Copy-Tree -Source (Join-Path $repoRoot '.claude/agents') -Target (Join-Path $claudeHome 'agents') -Label 'agents'

Write-Host ""
Write-Host "3. Skills -> $claudeHome\skills" -ForegroundColor Cyan
Copy-Tree -Source (Join-Path $repoRoot '.claude/skills') -Target (Join-Path $claudeHome 'skills') -Label 'skills'

Write-Host ""
Write-Host "4. Prikazy -> $claudeHome\commands" -ForegroundColor Cyan
Copy-Tree -Source (Join-Path $repoRoot '.claude/commands') -Target (Join-Path $claudeHome 'commands') -Label 'commands'

# --- 3. Poznamka k MCP serverom ------------------------------------------
Write-Host ""
Write-Host "5. MCP servery" -ForegroundColor Cyan
Write-Host "   Projektove servery su v .mcp.json a nacitaju sa automaticky."
Write-Host "   Ak ich chces globalne, pridaj ich cez:"
Write-Host "     claude mcp add --scope user filesystem -- npx -y @modelcontextprotocol/server-filesystem ." -ForegroundColor DarkGray
Write-Host "     claude mcp add --scope user git -- uvx mcp-server-git --repository ." -ForegroundColor DarkGray

Write-Host ""
Write-Host "Hotovo." -ForegroundColor Green
Write-Host "Overenie: spusti 'claude' a napis /agents, /skills, /mcp" -ForegroundColor Green
