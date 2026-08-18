---
description: Overí konfiguráciu MCP serverov pre Claude Code aj Codex
allowed-tools: Bash, Read
---

Spusti diagnostiku MCP konfigurácie:

!`powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/mcp-doctor/scripts/check-mcp.ps1`

Výstup mi vysvetli: čo je v poriadku, čo treba opraviť a ako.
Pri každom probléme daj konkrétny príkaz alebo zmenu v konfigurácii.
Ak skript nahlási chýbajúcu premennú prostredia, povedz mi, kam presne ju mám nastaviť
(`.claude/settings.json` -> `env`, alebo lokálne `.claude/settings.local.json`).
