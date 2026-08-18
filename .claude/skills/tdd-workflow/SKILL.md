---
name: tdd-workflow
description: Vývoj riadený testami - najprv zlyhávajúci test, potom implementácia, potom refaktoring. Použi pri "TDD", "najprv testy", "test-first", alebo keď sa pridáva nová logika s jasne definovaným správaním.
allowed-tools: Read, Edit, Write, Bash, Grep, Glob
---

# TDD - červená, zelená, refaktor

## Cyklus

### 1. ČERVENÁ - napíš zlyhávajúci test

- Jeden test = jedno konkrétne správanie.
- Názov testu popisuje správanie, nie implementáciu:
  `test_vrati_401_ak_je_token_expirovany`, nie `test_auth_2`.
- **Spusti test a over, že zlyhá** - a že zlyhá zo správneho dôvodu.
  Test, ktorý si nikdy nevidel zlyhať, netestuje nič.

### 2. ZELENÁ - najmenšia implementácia, ktorá test splní

- Žiadna funkcionalita "do zásoby". Rieš len to, čo test vyžaduje.
- Škaredé riešenie je v tomto kroku v poriadku.
- Spusti **celú** sadu testov, nie len ten nový.

### 3. REFAKTOR - uprac pri zelených testoch

- Odstráň duplicitu, pomenuj veci poriadne, zjednoduš.
- Po každom kroku spusti testy.
- Ak sa niečo pokazí, vráť sa o krok späť - neopravuj naslepo.

Potom späť na krok 1 pre ďalšie správanie.

## Čo testovať

Pre každú funkciu prejdi: **šťastná cesta -> okrajové prípady -> chybové stavy**.

Okrajové prípady, na ktoré sa najčastejšie zabúda:
prázdny vstup, `null`/`None`, nula, záporné číslo, jeden prvok, veľmi veľký vstup,
diakritika a Unicode, súbežné volanie, vypršaný timeout.

## Pravidlá

- Netestuj cudzí kód (knižnice, framework) - testuj svoju logiku.
- Jeden `assert` na jedno správanie; viac assertov je v poriadku, ak overujú tú istú vec.
- Bez `sleep()` v testoch - použi falošný čas alebo čakanie na podmienku.
- Test nesmie závisieť na poradí spustenia ani na inom teste.
- Ak sa niečo veľmi ťažko testuje, je to signál o návrhu kódu, nie dôvod test vynechať.

## Výstup po dokončení

Zoznam pridaných testov a jednou vetou, ktoré správanie každý z nich chráni.
