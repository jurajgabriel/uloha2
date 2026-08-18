---
description: Priprav commit podľa Conventional Commits a ukáž ho pred potvrdením
argument-hint: [voliteľný kontext, napr. "oprava tokenov"]
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*)
---

Stav:

- !`git status --short`
- Posledné commity: !`git log --oneline -5`

Použi skill **conventional-commit** a priprav správu ku commitu.
Dodatočný kontext od používateľa: $ARGUMENTS

Postup:

1. Preštuduj celý diff, nie len zoznam súborov.
2. Ak sú v zmenách dve nesúvisiace veci, navrhni rozdelenie na dva commity.
3. Ukáž mi navrhnutú správu a počkaj na potvrdenie. `git commit` spusti až potom.
