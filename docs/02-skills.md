# Skills

Skill je zabalený postup - zložka so súborom `SKILL.md`, prípadne s referenčnými
materiálmi a skriptami. Agent si z frontmatteru drží v kontexte len `name` a `description`;
celý obsah načíta až vtedy, keď je téma relevantná. Tomu sa hovorí **progresívne načítanie**
a je to dôvod, prečo môže byť skillov veľa bez toho, aby zaberali kontext.

## Zostava

| Skill | Kedy sa spustí | Obsahuje navyše |
|---|---|---|
| `conventional-commit` | commit, "sprav commit", "commit message" | `references/types.md` - tabuľka typov a semver dopad |
| `pr-description` | pred otvorením pull requestu | - |
| `tdd-workflow` | "najprv testy", "TDD", nová logika | - |
| `mcp-doctor` | "MCP nefunguje", "nevidím nástroje" | `scripts/check-mcp.ps1` - diagnostika |
| `agent-scaffold` | "vytvor subagenta", "pridaj skill" | `templates/` - šablóny pre agenta a skill |

Zdroj: [`.claude/skills/`](../.claude/skills/)

## Štruktúra

```
.claude/skills/
└── conventional-commit/
    ├── SKILL.md              # povinné, s YAML frontmatterom
    ├── references/           # dlhšie materiály, načítajú sa na vyžiadanie
    │   └── types.md
    └── scripts/              # spustiteľné pomôcky
```

Frontmatter:

```yaml
---
name: conventional-commit          # = názov adresára, kebab-case
description: Vytvorí správu ku commitu podľa Conventional Commits...
allowed-tools: Bash, Read, Grep    # voliteľné, obmedzí nástroje počas skillu
---
```

## Prečo je `description` najdôležitejšie pole

Model sa podľa neho rozhoduje, či skill vôbec načíta. Preto tam patrí **kedy sa má
použiť**, nie čo to je - a spolu so spúšťacími frázami, ktoré používateľ reálne píše.
V tomto repozitári sú uvedené slovenské aj anglické varianty, lebo sa v praxi
striedajú v jednej vete.

Zle: `description: Skill na commity.`
Dobre: `description: Vytvorí správu ku commitu podľa Conventional Commits. Použi vždy, keď sa má commitovať, alebo pri "commit", "sprav commit", "commit message".`

## Kedy skill a kedy subagent

| | skill | subagent |
|---|---|---|
| kontext | zdieľa hlavný | vlastný, oddelený |
| návratová hodnota | pokračuje hlavná relácia | vráti zhrnutie |
| model | ten istý | môže byť iný |
| nástroje | `allowed-tools` počas použitia | vlastná sada |
| typické použitie | "rob to takto" | "urob to bokom a povedz mi záver" |

## Jeden zdroj, dvaja agenti

Formát `SKILL.md` je pre Claude Code aj Codex rovnaký. Rozdiel je len v umiestnení:

- Claude Code: `.claude/skills/` (projekt) alebo `~/.claude/skills/` (globálne)
- Codex: `~/.codex/skills/`

`scripts/install-codex.ps1` skopíruje skills z `.claude/skills/` do `~/.codex/skills/`,
takže sa udržiavajú na jednom mieste.

## Pravidlá písania

- `SKILL.md` je pokyn pre model, nie manuál pre človeka - píš stručne a rozkazovacím spôsobom.
- Drž ho pod ~500 riadkov. Čo je dlhšie, patrí do `references/`.
- Konkrétne príkazy sú lepšie než opisy ("spusti `git diff --staged`", nie "pozri si zmeny").
- Uveď aj to, čo sa robiť **nemá** - modely to potrebujú počuť explicitne.
- Skript v `scripts/` je lacnejší než dlhý postup v texte: model ho spustí namiesto toho,
  aby postupoval krok po kroku a míňal kontext.

## Pridanie nového skillu

Použi `agent-scaffold` (v agentovi stačí napísať "vytvor skill na ..."), alebo ručne:

1. `.claude/skills/<nazov>/SKILL.md` podľa šablóny
   `.claude/skills/agent-scaffold/templates/skill-template.md`
2. `scripts/verify-setup.ps1` - overí frontmatter aj to, že odkazované skripty existujú
3. riadok do tabuľky v tomto súbore a v `README.md`
