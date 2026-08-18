# Claude Code vs. Codex - porovnanie konfigurácie

Obaja agenti stoja na rovnakých stavebných prvkoch (súborové inštrukcie, MCP servery,
skills), ale rozdielne ich pomenúvajú a ukladajú. Táto tabuľka je mapa medzi nimi.

## Prehľad

| Prvok | Claude Code | Codex |
|---|---|---|
| projektové inštrukcie | `CLAUDE.md` (podporuje aj `AGENTS.md`) | `AGENTS.md` |
| globálne inštrukcie | `~/.claude/CLAUDE.md` | `~/.codex/AGENTS.md` |
| nastavenia | `.claude/settings.json` (JSON) | `~/.codex/config.toml` (TOML) |
| lokálne prepisy | `.claude/settings.local.json` | `~/.codex/config.toml` + `--config` |
| MCP servery | `.mcp.json` → `mcpServers` | `config.toml` → `[mcp_servers.*]` |
| skills | `.claude/skills/<n>/SKILL.md` | `~/.codex/skills/<n>/SKILL.md` |
| subagenti | `.claude/agents/*.md` | nie sú - rieši sa cez `codex exec` |
| vlastné príkazy | `.claude/commands/*.md` → `/nazov` | prompty v `~/.codex/prompts/` |
| hooky | `settings.json` → `hooks` | nie sú (obmedzenia rieši sandbox) |
| povolenia | `permissions.allow/ask/deny` | `approval_policy` + `sandbox_mode` |
| profily | `--model`, `/model` | `[profiles.*]` + `--profile` |
| výpis MCP | `/mcp` | `codex mcp list` |
| neinteraktívny beh | `claude -p "..."` | `codex exec "..."` |

## Kde sú skutočné rozdiely

### Povolenia vs. sandbox

Claude Code rieši bezpečnosť **zoznamom pravidiel** - ktorý nástroj a s akým argumentom
je povolený, na ktorý sa treba pýtať a ktorý je zakázaný:

```json
"deny": ["Read(./.env)", "Bash(rm -rf:*)"]
```

Codex rieši to isté **izoláciou procesu**: `sandbox_mode = "workspace-write"` znamená
zápis len do pracovného adresára a vypnutú sieť, bez ohľadu na to, aký príkaz agent vymyslí.
`approval_policy` potom určuje, kedy si vypýta súhlas.

Dôsledok: v Claude Code sa dá presne povedať "toto áno, toto nie", v Codexe sa dá
povedať "sem môžeš, sem nie". Preto sú v tomto repozitári pravidlá `deny` doplnené
o hook `guard-bash.ps1` - ten zachytí nebezpečné príkazy, ktoré by prešli cez vzory.

### Hooky

Claude Code vie spustiť vlastný skript v presne definovaných bodoch behu
(`PreToolUse`, `PostToolUse`, `SessionStart`, `Stop`...) a návratovým kódom `2`
volanie zablokovať. Codex takýto mechanizmus nemá.

Čo z toho v repozitári funguje pre oboch: `AGENTS.md`, MCP servery, skills.
Čo je len pre Claude Code: subagenti, hooky, `permissions`, slash príkazy.

### Subagenti

Podrobne v [`03-subagenti.md`](03-subagenti.md#codex-nemá-subagentov---ako-to-riešiť).
Zhrnutie: v Codexe sa nahrádzajú spustením `codex exec` s vlastným promptom a profilom.

## Čo je v tomto repozitári spoločné

- `AGENTS.md` - jediný zdroj pravidiel, `CLAUDE.md` naň iba odkazuje cez `@AGENTS.md`
- `SKILL.md` súbory - rovnaký formát, inštalačný skript ich skopíruje pre Codex
- rovnaká zostava piatich MCP serverov v oboch konfiguráciách
  (symetriu kontroluje `scripts/verify-setup.ps1`)

## Prečo bez pluginov a marketplace

Zadanie ich zakazuje, ale dôvod je aj praktický: plugin je závislosť na externom
zdroji, ktorý sa môže zmeniť alebo zmiznúť, a jeho obsah nie je v repozitári vidieť.
Všetko v tejto konfigurácii je obyčajný textový súbor - dá sa prečítať, recenzovať
v pull requeste a vrátiť cez `git revert`.

MCP servery sú niečo iné než pluginy: nie sú to rozšírenia agenta, ale samostatné
procesy s definovaným protokolom, ktoré si tento repozitár explicitne vymenúva
a ktoré sa dajú kedykoľvek vymeniť za iné.

Poznámka: Codex má predinštalované vlastné bundled pluginy (`browser`, `documents`...).
Tie sa tejto konfigurácie netýkajú - `codex/config.toml` žiadne `[plugins.*]` ani
`[marketplaces.*]` sekcie neobsahuje a `verify-setup.ps1` to kontroluje.
