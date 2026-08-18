---
name: nazov-skillu
description: Čo skill rieši a KEDY sa má načítať. Uveď spúšťacie frázy v slovenčine aj angličtine.
allowed-tools: Read, Bash
---

# Názov skillu

Jedna až dve vety o tom, aký problém rieši.

## Postup

1. Konkrétny krok.
2. Konkrétny krok.

## Pravidlá

- Krátke, jednoznačné pravidlá.
- Čo sa nemá robiť.

## Príklad

Ukážka správneho výstupu alebo použitia.

---

Poznámky k štruktúre:

- súbor musí byť `.claude/skills/<nazov-skillu>/SKILL.md`
- `name` vo frontmatteri = názov adresára
- dlhšie referenčné materiály daj do `references/`, skripty do `scripts/`
  a v texte na ne odkáž - načítajú sa až vtedy, keď sú naozaj potrebné
- SKILL.md drž pod ~500 riadkov; je to pokyn pre model, nie manuál pre človeka
