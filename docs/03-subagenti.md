# Subagenti

Subagent je samostatná inštancia agenta s **vlastným kontextovým oknom**, vlastným
systémovým promptom, vlastnou sadou nástrojov a prípadne iným modelom. Hlavná relácia
mu zadá úlohu a dostane späť zhrnutie - nie celý priebeh.

Prečo to má zmysel:

- **Kontext sa nezanáša.** Recenzia, ktorá prečíta dvadsať súborov, spotrebuje kontext
  subagenta, nie hlavnej relácie.
- **Práva sa dajú obmedziť.** `code-reviewer` nemá `Edit` ani `Write` - nemôže začať
  "opravovať" počas recenzie.
- **Model podľa náročnosti.** Bezpečnostný audit dostane silnejší model než spúšťač testov.
- **Paralelizmus.** Testy, recenzia a audit môžu bežať naraz.

## Zostava

| Subagent | Model | Nástroje | Kedy |
|---|---|---|---|
| `code-reviewer` | sonnet | čítacie + `mcp__git__*` | po väčšej zmene, pred commitom |
| `test-runner` | sonnet | čítacie + `Edit`/`Write` + `Bash` | po zmene kódu |
| `security-auditor` | opus | čítacie + `mcp__fetch` | pred merge, pred releasom |
| `docs-writer` | sonnet | čítacie + `Edit`/`Write` | po dokončení funkcionality |
| `refactor-planner` | opus | čítacie + `sequential-thinking` + `memory` | pred architektonickou zmenou |

Zdroj: [`.claude/agents/`](../.claude/agents/)

## Formát

```yaml
---
name: code-reviewer          # = názov súboru bez prípony
description: Recenzent kódu. Použi PROAKTÍVNE po každej väčšej zmene...
tools: Read, Grep, Glob, Bash, mcp__git__git_diff
model: sonnet                # sonnet | opus | haiku | inherit
---

Systémový prompt subagenta - postup, pravidlá, formát výstupu.
```

Poznámky k poliam:

- `description` rozhoduje, či hlavná relácia subagenta vyvolá. Slovo **PROAKTÍVNE**
  je signál, že sa má spúšťať sám, bez vyzvania.
- `tools` vymenuj explicitne. Ak pole vynecháš, subagent zdedí **všetky** nástroje
  vrátane MCP - to je zvyčajne priveľa.
- `model: inherit` zoberie model hlavnej relácie; hodí sa pre pomocné, lacné úlohy.

## Rozsahy

| Rozsah | Umiestnenie | Priorita |
|---|---|---|
| projektový | `.claude/agents/` | vyššia |
| používateľský | `~/.claude/agents/` | nižšia |

Pri zhode názvov vyhráva projektový. `scripts/install-claude-code.ps1` vie
subagentov nainštalovať globálne, aby boli dostupní aj mimo tohto repozitára.

## Ako sa spúšťajú

- **Automaticky** - keď hlavná relácia usúdi, že sedí `description`.
- **Explicitne** - "použi subagenta code-reviewer na tento diff".
- **Cez vlastný príkaz** - `/review` spustí `code-reviewer`,
  `/pre-merge` spustí `test-runner`, `code-reviewer` a `security-auditor` naraz.

Zoznam a úprava: `/agents`.

## Codex nemá subagentov - ako to riešiť

Codex nemá ekvivalent `.claude/agents/`. Rovnaký efekt (oddelený kontext, vlastný
systémový prompt) sa dá dosiahnuť spustením ďalšej inštancie Codexu v neinteraktívnom
režime:

```bash
# recenzia diffu v samostatnom procese, s vlastným kontextom
git diff HEAD | codex exec --profile hlboky "Si recenzent kódu. Prejdi tento diff a nájdi chyby, bezpečnostné problémy a porušenia konvencií. Výstup: nálezy zoradené podľa závažnosti."

# bezpečnostný audit vetvy
git diff main...HEAD | codex exec --profile hlboky "Bezpečnostný audit tohto diffu. Hľadaj tajomstvá v kóde, injection, path traversal, slabú kryptografiu. Ku každému nálezu uveď útočný scenár."
```

Rozdiely oproti Claude Code:

- prompt subagenta nie je v súbore, ale v príkaze (dá sa uložiť ako skill alebo shell funkcia)
- nástroje sa neobmedzujú per-agent, ale profilom (`sandbox_mode`, `approval_policy`)
- volanie treba spustiť ručne, Codex si ho sám nevyvolá

Profily `rychly`, `hlboky` a `ci` v `codex/config.toml` sú presne na toto - nahrádzajú
voľbu modelu, ktorú má Claude Code v poli `model` subagenta.

## Pravidlá pre písanie subagentov

- Jedna zodpovednosť na subagenta. "Recenzuj a oprav a zdokumentuj" je zle.
- Daj mu **presný formát výstupu**. Komunikuje s hlavným agentom, nie s človekom -
  výstup má byť hutný a strojovo prehľadný.
- Napíš, čo nesmie. `test-runner` má výslovne zakázané pridávať `skip`, aby test prešiel.
- Nedávaj `Write`/`Edit` subagentovi, ktorý má len analyzovať.
- Povedz mu, čo má urobiť, keď si nie je istý - inak si domyslí.
