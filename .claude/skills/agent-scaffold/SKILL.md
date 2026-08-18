---
name: agent-scaffold
description: Vytvorí nového subagenta alebo novú skill podľa konvencií tohto repozitára (frontmatter, štruktúra, umiestnenie). Použi pri "vytvor subagenta", "pridaj skill", "new agent", "nová zručnosť", "scaffold agenta".
allowed-tools: Read, Write, Edit, Glob, Bash
---

# Vytvorenie subagenta alebo skillu

## Najprv sa rozhodni, čo z toho vlastne treba

| Potrebujem... | Použi |
|---|---|
| oddelený kontext, iná sada nástrojov, iný model, beží ako "kolega" | **subagenta** (`.claude/agents/`) |
| postup či znalosť, ktorá sa načíta do hlavnej relácie, keď je téma relevantná | **skill** (`.claude/skills/`) |
| pevný, opakovane spúšťaný príkaz, ktorý vyvolá používateľ | **slash command** (`.claude/commands/`) |

Ak je odpoveď "chcem, aby model niečo vedel a robil to rovnako zakaždým" -> skill.
Ak je odpoveď "chcem, aby to niekto urobil bokom a vrátil mi záver" -> subagent.

## Postup

1. Pozri existujúce súbory v cieľovom adresári a drž sa ich štýlu.
2. Skopíruj šablónu z `templates/` a vyplň ju.
3. Over frontmatter: `name` musí byť malými písmenami so spojovníkmi a musí sa
   zhodovať s názvom súboru (subagent) alebo adresára (skill).
4. Odovzdaj používateľovi cestu k novému súboru a jednu vetu, ako sa spúšťa.

## Pravidlá pre `description`

Toto pole rozhoduje, či agent zručnosť/subagenta vôbec nájde. Preto:

- píš, **kedy** sa má použiť, nie čo to je
- uveď spúšťacie slová, ktoré používateľ reálne napíše (aj slovenské aj anglické)
- pri subagentovi, ktorý sa má vyvolávať sám, pridaj slovo **PROAKTÍVNE**

Zle: `description: Nástroj na prácu s testami.`
Dobre: `description: Spustí testy a opraví zlyhania. Použi PROAKTÍVNE po zmene kódu, pri "spusti testy", "padajú testy".`

## Pravidlá pre nástroje

- Subagentovi daj **len tie nástroje, ktoré naozaj potrebuje**.
  Recenzent kódu nemá mať `Edit` ani `Write` - nemá čo prepisovať.
- MCP nástroje sa uvádzajú v tvare `mcp__<server>__<nastroj>`.
- Ak `tools` vynecháš, subagent zdedí všetky nástroje hlavnej relácie - zvyčajne nechceš.

## Šablóny

- `templates/agent-template.md` - subagent
- `templates/skill-template.md` - skill

## Overenie

Po vytvorení:

- subagenta vidno v Claude Code cez `/agents`
- skill vidno cez `/skills` a spúšťa sa buď sám, alebo cez `/<nazov-skillu>`
- ak sa nová vec neponúka, na 90 % je chyba v `description` alebo v `name`
