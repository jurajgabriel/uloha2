---
name: pr-description
description: Pripraví popis pull requestu - zhrnutie, motivácia, zoznam zmien, postup testovania. Použi pri "sprav PR", "popis pull requestu", "PR description", pred otvorením pull requestu.
allowed-tools: Bash, Read, Grep, Glob
---

# Popis pull requestu

Recenzent má z popisu pochopiť zmenu **skôr, než otvorí diff**.

## Postup

1. Zisti základnú vetvu: `git symbolic-ref refs/remotes/origin/HEAD` (zvyčajne `main`).
2. `git log --oneline origin/main..HEAD` - commity vo vetve.
3. `git diff origin/main...HEAD --stat` - rozsah zmien.
4. Prečítaj podstatné časti diffu - popis musí sedieť s realitou.
5. Ak je v repozitári `.github/pull_request_template.md`, riaď sa ním a túto šablónu ignoruj.

## Šablóna

```markdown
## Zhrnutie
2-3 vety: čo sa mení a prečo. Bez zoznamu súborov.

## Motivácia
Aký problém to rieši. Ak existuje ticket, odkáž naň.

## Zmeny
- `cesta/modul.py` - čo sa zmenilo a prečo
- `cesta/test_modul.py` - aké prípady pokrýva

## Ako to otestovať
1. Konkrétne kroky, ktoré si recenzent vie zopakovať.
2. Očakávaný výsledok.

## Riziká a dopady
Spätná kompatibilita, migrácie dát, výkon, potrebné zmeny konfigurácie.
Ak žiadne nie sú, napíš "žiadne".

## Čo zámerne nie je súčasťou
Veci, ktoré si všimol, ale patria do samostatného PR.
```

## Pravidlá

- Názov PR v rovnakom tvare ako Conventional Commit: `feat(auth): obnova relácie cez refresh token`.
- Nepíš, že je niečo "otestované", ak si testy nespustil.
- Neuvádzaj v popise obsah `.env` ani žiadne tokeny.
