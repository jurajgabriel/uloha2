---
name: conventional-commit
description: Vytvorí správu ku commitu podľa Conventional Commits (feat/fix/docs/refactor...). Použi vždy, keď sa má commitovať, alebo keď používateľ píše "commit", "sprav commit", "commit message", "zapíš zmeny".
allowed-tools: Bash, Read, Grep
---

# Conventional Commits

Cieľom je správa, z ktorej je o pol roka jasné **čo a prečo** sa zmenilo.

## Postup

1. `git status` - čo je rozpracované a čo je v indexe.
2. `git diff --staged` (ak je index prázdny, `git diff`) - **prečítaj celý diff**, nie len názvy súborov.
3. `git log --oneline -10` - prispôsob sa štýlu, ktorý sa v repozitári používa.
4. Rozhodni, či ide o jednu logickú zmenu. Ak sú v diffe dve nesúvisiace veci, navrhni ich rozdeliť do dvoch commitov.
5. Zostav správu podľa formátu nižšie a ukáž ju používateľovi **pred** spustením `git commit`.

## Formát

```
<typ>(<rozsah>): <predmet>

<telo - prečo, nie čo>

<päta>
```

- **typ** - povinný, zoznam v `references/types.md`
- **rozsah** - voliteľný, modul či adresár (`api`, `auth`, `mcp`, `docs`)
- **predmet** - rozkazovací spôsob, malé písmeno na začiatku, bez bodky, max 72 znakov
- **telo** - dopĺň iba vtedy, keď dôvod nie je zrejmý z predmetu; riadky do 100 znakov
- **päta** - `BREAKING CHANGE: ...` alebo `Refs: #123`

## Príklady

```
fix(auth): ošetriť vypršaný token pri obnove relácie

Pri vypršaní refresh tokenu server vracal 500 namiesto 401,
takže klient sa nepokúsil o opätovné prihlásenie.
```

```
feat(mcp): pridať sequential-thinking server do .mcp.json
```

## Čoho sa vyvarovať

- `update`, `fix bug`, `zmeny`, `wip` - nič nehovoria
- vymenovanie súborov v predmete - to už je v diffe
- miešanie refaktoringu s opravou chyby v jednom commite
