<#
    PreToolUse hook (matcher: Bash)

    Claude Code posle na STDIN JSON s popisom volania nastroja.
    Navratovy kod:
      0 = povolene (pokracuj)
      2 = ZABLOKOVANE, text zo stderr sa vrati modelu ako vysvetlenie
#>

$ErrorActionPreference = 'Stop'

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }
    $payload = $raw | ConvertFrom-Json
} catch {
    # Nemozeme rozparsovat vstup -> radsej nepresadzujeme nic
    exit 0
}

$command = [string]$payload.tool_input.command
if ([string]::IsNullOrWhiteSpace($command)) { exit 0 }

# Vzory, ktore v tomto projekte nikdy nechceme spustit z agenta
$blocked = @(
    @{ Pattern = 'rm\s+-rf\s+[/~]';            Reason = 'Rekurzivne mazanie korenoveho / domovskeho adresara.' },
    @{ Pattern = 'git\s+push\s+.*--force(?!-with-lease)'; Reason = 'Force push bez --force-with-lease prepise cudziu pracu.' },
    @{ Pattern = 'git\s+reset\s+--hard\s+origin'; Reason = 'Zahodi vsetky lokalne zmeny - potvrd to rucne.' },
    @{ Pattern = '(cat|type|Get-Content)\s+.*\.env(\s|$)'; Reason = 'Subor .env obsahuje tajomstva - citanie je zakazane.' },
    @{ Pattern = 'curl\s+.*\|\s*(sh|bash|pwsh)'; Reason = 'Stahovanie a priame spustanie skriptu z internetu.' },
    @{ Pattern = 'Invoke-WebRequest.*\|\s*Invoke-Expression'; Reason = 'Stahovanie a priame spustanie skriptu z internetu.' }
)

foreach ($rule in $blocked) {
    if ($command -match $rule.Pattern) {
        [Console]::Error.WriteLine("ZABLOKOVANE hookom guard-bash.ps1: $($rule.Reason)")
        [Console]::Error.WriteLine("Prikaz: $command")
        [Console]::Error.WriteLine("Ak to naozaj potrebujes, spusti prikaz rucne v terminali.")
        exit 2
    }
}

exit 0
