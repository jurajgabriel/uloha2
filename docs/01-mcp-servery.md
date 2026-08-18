# MCP servery

**Model Context Protocol** je otvorený protokol, cez ktorý agent dostáva nástroje
od samostatných procesov (serverov). Server beží mimo agenta, komunikuje cez stdio
alebo HTTP a agentovi ponúka zoznam nástrojov, ktoré môže volať.

Prečo to je lepšie než "nech si to spraví cez shell":

- nástroj má definované vstupy a výstupy, model si ich nevymýšľa
- server sa dá vymeniť bez zásahu do promptov
- rovnaká sada nástrojov funguje v Claude Code aj v Codexe

## Nasadená zostava

| Server | Balík | Načo je |
|---|---|---|
| `filesystem` | `@modelcontextprotocol/server-filesystem` | operácie so súbormi mimo bežného čítania - presuny, hromadné úpravy, výpisy stromu |
| `git` | `mcp-server-git` (uvx) | `diff`, `log`, `blame`, `show` ako nástroje, nie ako parsovanie textu zo shellu |
| `memory` | `@modelcontextprotocol/server-memory` | graf entít a vzťahov, ktorý prežije koniec relácie |
| `sequential-thinking` | `@modelcontextprotocol/server-sequential-thinking` | rozklad zložitého problému na kroky s možnosťou revízie |
| `fetch` | `mcp-server-fetch` (uvx) | stiahnutie webovej stránky a prevod na markdown - dokumentácia knižníc |

Konfigurácia:

- Claude Code: [`.mcp.json`](../.mcp.json) - projektový rozsah, verzuje sa spolu s repozitárom
- Codex: [`codex/config.toml`](../codex/config.toml), sekcie `[mcp_servers.*]`

## Prečo práve tieto

`filesystem` a `git` pokrývajú to, čo agent robí najčastejšie, a robia to spoľahlivejšie
než textový výstup zo shellu. `memory` rieši najväčšiu slabinu práce s agentom - to, že
po zatvorení okna zabudne všetko, na čo prišiel. `sequential-thinking` sa vypláca pri
návrhu architektúry a pri hľadaní príčiny chyby. `fetch` odstraňuje hádanie API knižníc
z pamäte modelu.

Zámerne tam **nie sú** servery, ktoré vyžadujú token alebo bežiacu službu - tie sú
voliteľné a nájdeš ich v [`examples/mcp-optional.json`](../examples/mcp-optional.json):
`github`, `playwright`, `context7`, `postgres`, `time`.

## Rozsahy konfigurácie v Claude Code

| Rozsah | Kde | Platí pre |
|---|---|---|
| projektový | `.mcp.json` v repozitári | každého, kto repozitár naklonuje |
| používateľský | `claude mcp add --scope user ...` | všetky projekty daného používateľa |
| lokálny | `claude mcp add ...` (predvolené) | len tento projekt a používateľa |

Do repozitára patrí **projektový** rozsah. Preto je `.mcp.json` verzovaný a preto
sú v ňom cesty relatívne a tokeny cez premenné.

## Premenné prostredia

`.mcp.json` podporuje dosadzovanie premenných:

```json
"args": ["-y", "@modelcontextprotocol/server-filesystem", "${MCP_FS_ROOT:-.}"]
```

- `${NAZOV}` - povinná premenná, bez nej server nenaštartuje
- `${NAZOV:-default}` - s náhradnou hodnotou

Predvolené hodnoty sú nastavené v `.claude/settings.json` v sekcii `env`.
Vlastné (napr. absolútne cesty alebo tokeny) patria do `.claude/settings.local.json`,
ktorý je v `.gitignore`.

**Token nikdy nepíš priamo do `.mcp.json`.** Repozitár je verejný.

## Povolenie serverov

Samotná prítomnosť v `.mcp.json` nestačí - server musí byť povolený:

```json
"enabledMcpjsonServers": ["filesystem", "git", "memory", "sequential-thinking", "fetch"]
```

Alternatívne `"enableAllProjectMcpServers": true`, čo ale znamená, že sa automaticky
zapne aj server, ktorý niekto pridá v budúcom pull requeste. Explicitný zoznam je bezpečnejší.

## Riadenie prístupu k nástrojom

MCP nástroje sa v `permissions` uvádzajú ako `mcp__<server>` (celý server)
alebo `mcp__<server>__<nastroj>` (jeden nástroj):

```json
"allow": ["mcp__git", "mcp__filesystem"],
"ask":   ["mcp__fetch"]
```

`fetch` je v `ask` zámerne - je to jediný server v zostave, ktorý siaha na internet.

## Overenie

```
powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/mcp-doctor/scripts/check-mcp.ps1
```

alebo v agentovi `/mcp-status`, prípadne vstavané `/mcp` (Claude Code) a `codex mcp list` (Codex).

## Pridanie ďalšieho servera

1. Blok do `mcpServers` v `.mcp.json`.
2. Názov servera do `enabledMcpjsonServers` v `.claude/settings.json`.
3. Zodpovedajúca sekcia `[mcp_servers.<nazov>]` do `codex/config.toml`.
4. Riadok do tabuľky v tomto súbore.
5. `scripts/verify-setup.ps1` - skript kontroluje aj to, či sú obe konfigurácie symetrické.
