<#
    PostToolUse hook (matcher: Edit|Write|MultiEdit)

    Zapise audit stopu o kazdej zmene suboru, ktoru agent urobil.
    Log je v .gitignore - sluzi len na lokalnu kontrolu "co mi to tam prepisalo".
#>

$ErrorActionPreference = 'SilentlyContinue'

$raw = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

try { $payload = $raw | ConvertFrom-Json } catch { exit 0 }

$projectDir = $env:CLAUDE_PROJECT_DIR
if ([string]::IsNullOrWhiteSpace($projectDir)) { $projectDir = (Get-Location).Path }

$logDir = Join-Path $projectDir '.claude'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }

$stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
$tool  = $payload.tool_name
$file  = $payload.tool_input.file_path
$line  = "$stamp`t$tool`t$file"

Add-Content -Path (Join-Path $logDir 'edit-log.txt') -Value $line -Encoding utf8
exit 0
