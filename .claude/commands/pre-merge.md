---
description: Kontrola pred zlúčením - testy, recenzia a bezpečnostný audit naraz
argument-hint: [cieľová vetva, predvolene main]
allowed-tools: Bash(git:*), Task
---

Vetva: !`git branch --show-current`
Zmeny oproti cieľovej vetve: !`git diff --stat origin/main...HEAD`

Priprav vetvu na zlúčenie do vetvy: $ARGUMENTS (ak je prázdne, ide o `main`).

Spusti **súbežne** týchto troch subagentov:

1. `test-runner` - nech sadu testov dostane do zeleného stavu
2. `code-reviewer` - recenzia diffu oproti cieľovej vetve
3. `security-auditor` - bezpečnostná kontrola diffu

Potom mi daj jedno spoločné zhrnutie:

- stav testov (pred/po)
- kritické a vážne nálezy z recenzie
- bezpečnostné nálezy s vysokou závažnosťou
- **záver: zlúčiť / nezlúčiť**, s odôvodnením

Ak niektorý z agentov nič nenašiel, napíš to - nevynechávaj ho zo súhrnu.
