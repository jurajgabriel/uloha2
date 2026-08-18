<#
    Instalacia konfiguracie pre OpenAI Codex.

    Co skript urobi:
      1. zazalohuje existujuci ~/.codex/config.toml
      2. nakopiruje codex/config.toml na jeho miesto
      3. nakopiruje skills z .claude/skills/ do ~/.codex/skills/
         (format SKILL.md je pre oboch agentov rovnaky - jeden zdroj, dvaja agenti)
      4. nakopiruje AGENTS.md do repozitara, ak by chybal

    Pouzitie:
        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-codex.ps1
        powershell ... -File scripts/install-codex.ps1 -SkillsOnly   # nedotkne sa config.toml
#>

param(
    [switch]$SkillsOnly,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$repoRoot  = Split-Path -Parent $PSScriptRoot
$codexHome = Join-Path $HOME '.codex'

Write-Host ""
Write-Host "=== Konfiguracia Codex ===" -ForegroundColor Cyan
Write-Host "Repozitar:  $repoRoot"
Write-Host "Codex home: $codexHome"
Write-Host ""

if (-not (Test-Path $codexHome)) {
    New-Item -ItemType Directory -Path $codexHome -Force | Out-Null
    Write-Host "  [OK]   vytvoreny adresar $codexHome" -ForegroundColor Green
}

# --- 1. config.toml -------------------------------------------------------
if (-not $SkillsOnly) {
    Write-Host "1. config.toml" -ForegroundColor Cyan

    $source = Join-Path $repoRoot 'codex/config.toml'
    $target = Join-Path $codexHome 'config.toml'

    if (-not (Test-Path $source)) {
        Write-Host "  [FAIL] chyba $source" -ForegroundColor Red
        exit 1
    }

    if (Test-Path $target) {
        $stamp  = (Get-Date).ToString('yyyyMMdd-HHmmss')
        $backup = "$target.bak-$stamp"
        Copy-Item $target $backup
        Write-Host "  [OK]   zaloha povodneho: $backup" -ForegroundColor Green

        if (-not $Force) {
            Write-Host "  [WARN] config.toml uz existuje." -ForegroundColor Yellow
            Write-Host "         Zaloha je vytvorena. Prepis spustis s prepinacom -Force." -ForegroundColor Yellow
            Write-Host "         Alebo si rucne prenes sekcie [mcp_servers.*] zo suboru:" -ForegroundColor Yellow
            Write-Host "         $source" -ForegroundColor DarkGray
        }
    }

    if (-not (Test-Path $target) -or $Force) {
        Copy-Item $source $target -Force
        Write-Host "  [OK]   nainstalovany $target" -ForegroundColor Green
    }
} else {
    Write-Host "1. config.toml - preskocene (-SkillsOnly)" -ForegroundColor DarkGray
}

# --- 2. skills ------------------------------------------------------------
Write-Host ""
Write-Host "2. Skills -> $codexHome\skills" -ForegroundColor Cyan

$skillsSource = Join-Path $repoRoot '.claude/skills'
$skillsTarget = Join-Path $codexHome 'skills'

if (-not (Test-Path $skillsTarget)) {
    New-Item -ItemType Directory -Path $skillsTarget -Force | Out-Null
}

foreach ($skill in (Get-ChildItem -Path $skillsSource -Directory)) {
    $dest = Join-Path $skillsTarget $skill.Name
    if ((Test-Path $dest) -and -not $Force) {
        Write-Host "  [SKIP] $($skill.Name) - uz existuje (pouzi -Force)" -ForegroundColor Yellow
        continue
    }
    Copy-Item -Path $skill.FullName -Destination $skillsTarget -Recurse -Force
    Write-Host "  [OK]   $($skill.Name)" -ForegroundColor Green
}

# --- 3. AGENTS.md ---------------------------------------------------------
Write-Host ""
Write-Host "3. AGENTS.md" -ForegroundColor Cyan
$agentsMd = Join-Path $repoRoot 'AGENTS.md'
if (Test-Path $agentsMd) {
    Write-Host "  [OK]   AGENTS.md je v repozitari - Codex ho nacita automaticky" -ForegroundColor Green
} else {
    Write-Host "  [WARN] AGENTS.md chyba" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Hotovo." -ForegroundColor Green
Write-Host "Overenie:" -ForegroundColor Green
Write-Host "  codex mcp list        # zoznam MCP serverov" -ForegroundColor DarkGray
Write-Host "  codex --profile hlboky   # spustenie s profilom" -ForegroundColor DarkGray
