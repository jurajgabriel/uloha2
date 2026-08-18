# Typy commitov

| Typ        | Kedy použiť                                                       | Verzia (semver) |
|------------|-------------------------------------------------------------------|-----------------|
| `feat`     | nová funkcionalita pre používateľa                                | MINOR           |
| `fix`      | oprava chyby                                                      | PATCH           |
| `docs`     | iba dokumentácia                                                  | -               |
| `style`    | formátovanie, medzery, bodkočiarky - bez zmeny správania          | -               |
| `refactor` | zmena štruktúry kódu bez zmeny správania                          | -               |
| `perf`     | zmena zameraná na výkon                                           | PATCH           |
| `test`     | pridanie alebo oprava testov                                      | -               |
| `build`    | build systém, závislosti (npm, NuGet, pip)                        | -               |
| `ci`       | CI konfigurácia (GitHub Actions, pipelines)                       | -               |
| `chore`    | údržba, ktorá nespadá inam                                        | -               |
| `revert`   | vrátenie predchádzajúceho commitu                                 | -               |

## Breaking change

Nekompatibilná zmena sa označuje dvoma spôsobmi (stačí jeden, pokojne oba):

```
feat(api)!: presunúť endpoint /v1/users na /v2/users

BREAKING CHANGE: klienti na /v1/users musia prejsť na /v2/users.
```

## Rozsah (scope)

Používaj názvy, ktoré v repozitári existujú - adresár, modul, službu.
Ak sa zmena týka viacerých modulov naraz, rozsah radšej vynechaj, alebo zváž rozdelenie commitu.
