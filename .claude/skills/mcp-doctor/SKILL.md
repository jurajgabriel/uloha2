---
name: mcp-doctor
description: Diagnostika konfigurácie MCP serverov - overí .mcp.json, dostupnosť príkazov a či sú servery povolené. Použi pri "MCP nefunguje", "nevidím nástroje", "skontroluj MCP", "mcp doctor", po zmene .mcp.json.
allowed-tools: Bash, Read, Grep
---

# Diagnostika MCP serverov

## Rýchla kontrola

Spusti diagnostický skript (Windows PowerShell):

```
powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/mcp-doctor/scripts/check-mcp.ps1
```

Skript overí: platnosť JSON v `.mcp.json`, prítomnosť `command`/`args`,
dostupnosť spúšťacích programov (`npx`, `uvx`, `git`) a nevyplnené premenné prostredia.

## Keď skript nestačí

1. **Ktoré servery agent naozaj vidí?** V Claude Code spusti `/mcp` - ukáže stav
   a nástroje každého servera. V Codexe `codex mcp list`.
2. **Server sa nepripojí:**
   - je `command` v `PATH`? (`node -v`, `npx --version`, `uvx --version`)
   - `npx -y <balik>` pri prvom spustení sťahuje balík - zvýš štartovací timeout
   - na Windows niekedy treba `cmd /c npx ...`, ak sa `npx` nenájde priamo
3. **Server beží, ale nástroje nevidno:**
   - je server v `enabledMcpjsonServers` v `.claude/settings.json`?
     (alebo `enableAllProjectMcpServers: true`)
   - nie je zablokovaný v sekcii `permissions.deny`?
4. **Server padne hneď po štarte:**
   - najčastejšie chýbajúca premenná prostredia (token) - proces sa ukončí pri štarte
   - spusti ho ručne v termináli, chybová hláška je tam čitateľná

## Ručný test servera mimo agenta

```
npx -y @modelcontextprotocol/server-filesystem .
```

Ak proces beží a čaká na vstup, server je v poriadku a problém je v konfigurácii agenta.
Ukonči cez Ctrl+C.

## Rozdiel Claude Code vs. Codex

| | Claude Code | Codex |
|---|---|---|
| súbor | `.mcp.json` (projekt) | `~/.codex/config.toml` |
| sekcia | `mcpServers` | `[mcp_servers.<nazov>]` |
| povolenie | `enabledMcpjsonServers` | server v konfigurácii = povolený |
| výpis | `/mcp` | `codex mcp list` |

Význam polí (`command`, `args`, `env`) je v oboch prípadoch rovnaký.
