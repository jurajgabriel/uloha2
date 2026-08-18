---
description: Recenzia rozpracovaných zmien subagentom code-reviewer
argument-hint: [cesta alebo rozsah, napr. src/ alebo HEAD~3]
allowed-tools: Bash(git status:*), Bash(git diff:*), Task
---

Aktuálny stav repozitára:

- Vetva a stav: !`git status --short --branch`
- Rozsah zmien: !`git diff --stat HEAD`

Spusti subagenta **code-reviewer** nad zmenami v rozsahu: $ARGUMENTS
(ak je rozsah prázdny, recenzuj všetko nezacommitované).

Výsledok mi zhrň: najprv počty nálezov podľa závažnosti, potom samotné nálezy.
Nič neopravuj - chcem najprv vidieť zoznam.
