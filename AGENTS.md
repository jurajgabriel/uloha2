# Pokyny pre kódovacieho agenta

Tento súbor číta **Codex** aj **Claude Code** (cez `CLAUDE.md`, ktorý sem odkazuje).
Je to jediné miesto, kde sú spoločné pravidlá práce v tomto repozitári.

## O čo v repozitári ide

Repozitár nie je aplikácia - je to **konfigurácia kódovacieho agenta**:
MCP servery, skills, subagenti, hooky a povolenia. Zmeny sa preto testujú tým,
že sa konfigurácia načíta v agentovi a overí sa jeho správanie, nie unit testami.

## Štruktúra

```
.mcp.json                 MCP servery pre Claude Code (projektový rozsah)
.claude/settings.json     model, povolenia, premenné, hooky
.claude/agents/           subagenti (5)
.claude/skills/           skills (5)
.claude/commands/         slash príkazy (4)
.claude/hooks/            PowerShell skripty pre hooky
codex/config.toml         ekvivalentná konfigurácia pre Codex
docs/                     dokumentácia k jednotlivým častiam
scripts/                  inštalácia a overenie
```

## Pravidlá pre prácu v tomto repozitári

1. **Bez pluginov a marketplace.** Všetko je v súboroch v repozitári. Ak niečo
   nefunguje bez plugin-u, nepatrí sem.
2. **Žiadne tajomstvá v repozitári.** Tokeny a kľúče iba cez premenné prostredia
   (`${NAZOV}`) a `.claude/settings.local.json`, ktorý je v `.gitignore`.
3. **Symetria oboch agentov.** Keď pribudne MCP server do `.mcp.json`, musí pribudnúť
   aj do `codex/config.toml`. Keď pribudne skill, funguje pre oboch (rovnaký `SKILL.md`).
4. **Dokumentácia je súčasťou zmeny.** Nový subagent alebo skill = riadok v `README.md`
   a v príslušnom súbore v `docs/`.
5. **Cesty píš s dopredným lomítkom** (`.claude/hooks/guard-bash.ps1`) - funguje to
   na Windows aj inde.

## Konvencie

- Jazyk dokumentácie a promptov: **slovenčina**. Názvy súborov, kľúčov a príkazov: angličtina.
- Názvy súborov subagentov a adresárov skillov: `kebab-case`, zhodné s poľom `name` vo frontmatteri.
- Commity: Conventional Commits (`feat`, `fix`, `docs`, `chore`...), pozri skill `conventional-commit`.
- Markdown: nadpisy `##`, riadky do ~100 znakov, príklady v ohraničených blokoch.

## Overenie zmeny

Po úprave konfigurácie spusti:

```
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-setup.ps1
```

Skript overí platnosť JSON/TOML, existenciu odkazovaných skriptov a frontmatter
všetkých subagentov a skillov. Bez zeleného výstupu zmenu nepushuj.

## Čo agent robiť nemá

- Nemeniť `.claude/settings.local.json` (patrí používateľovi, nie repozitáru).
- Nepridávať MCP server, ktorý vyžaduje token, do `.mcp.json` bez toho, aby bol
  token v premennej prostredia a bez záznamu v `docs/01-mcp-servery.md`.
- Nespúšťať `git push` bez vyžiadania - v `settings.json` je na to `ask`.
