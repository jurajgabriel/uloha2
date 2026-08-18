# Inštalácia a overenie

## Predpoklady

| Nástroj | Načo | Overenie |
|---|---|---|
| Node.js 18+ | MCP servery cez `npx` | `node -v` |
| uv / uvx | MCP servery písané v Pythone | `uvx --version` |
| Git | `git` MCP server, verzovanie | `git --version` |
| Claude Code | prvý agent | `claude --version` |
| Codex CLI | druhý agent | `codex --version` |

Ak `uvx` chýba:

```bash
powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

## Claude Code

### Variant A - len tento projekt (nič sa neinštaluje)

```bash
git clone https://github.com/jurajgabriel/uloha2.git
cd uloha2
claude
```

Claude Code sám načíta `.mcp.json`, `.claude/settings.json`, subagentov, skills
aj príkazy. Pri prvom spustení sa opýta, či dôveruje MCP serverom z repozitára - potvrď.

### Variant B - subagenti a skills globálne

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-claude-code.ps1
```

Skopíruje `.claude/agents`, `.claude/skills` a `.claude/commands` do `~/.claude/`,
takže sú dostupné v každom projekte. Existujúce súbory sa nechajú tak, prepis
vynútiš prepínačom `-Force`.

MCP servery globálne (voliteľné):

```bash
claude mcp add --scope user git -- uvx mcp-server-git --repository .
claude mcp add --scope user memory -- npx -y @modelcontextprotocol/server-memory
```

### Overenie

V spustenom agentovi:

```
/mcp        # bežiace MCP servery a ich nástroje
/agents     # subagenti
/skills     # skills
/mcp-status # vlastný príkaz - plná diagnostika
```

## Codex

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-codex.ps1
```

Skript:

1. zazálohuje existujúci `~/.codex/config.toml` na `config.toml.bak-<časová-značka>`
2. nainštaluje `codex/config.toml` (prepis existujúceho len s `-Force`)
3. skopíruje skills z `.claude/skills/` do `~/.codex/skills/`

Ak už máš vlastný `config.toml` a nechceš oň prísť, spusti len:

```bash
powershell -File scripts/install-codex.ps1 -SkillsOnly
```

a sekcie `[mcp_servers.*]` si z `codex/config.toml` prenes ručne.

### Overenie

```bash
codex mcp list
codex --profile hlboky
```

## Kontrola celej konfigurácie

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-setup.ps1
```

Skript overí platnosť JSON a TOML, frontmatter všetkých subagentov a skillov,
existenciu skriptov, na ktoré sa odkazuje, symetriu MCP serverov medzi oboma agentmi,
neprítomnosť pluginov a to, že v repozitári nie sú tokeny ani kľúče.
Návratový kód `1` znamená chybu.

## Lokálne nastavenia

Veci, ktoré patria len tebe (absolútne cesty, tokeny), nepatria do verzovaných súborov:

```bash
copy .claude\settings.local.json.example .claude\settings.local.json
```

Súbor je v `.gitignore`. Premenné pre MCP servery sa dajú nastaviť aj v prostredí:

```powershell
$env:MCP_FS_ROOT = "D:/@KURZ/uloha2"
$env:GITHUB_PERSONAL_ACCESS_TOKEN = "..."   # len ak pridáš github server
```

## Riešenie problémov

| Príznak | Príčina | Riešenie |
|---|---|---|
| server je `failed` v `/mcp` | `npx`/`uvx` nie je v `PATH` | over `npx --version`, `uvx --version` |
| server sa zasekne pri štarte | prvé sťahovanie balíka trvá | počkaj, prípadne spusti `npx -y <balík>` ručne |
| nástroje servera nevidno | server nie je v `enabledMcpjsonServers` | doplň do `.claude/settings.json` |
| subagent sa nikdy nevyvolá | slabý `description` | doplň spúšťacie frázy a slovo PROAKTÍVNE |
| skill sa nenačíta | `name` != názov adresára | zjednoť, spusti `verify-setup.ps1` |
| hook nič nerobí | zlá cesta ku skriptu | `verify-setup.ps1` kontroluje aj toto |
| Codex nevidí skills | zlé umiestnenie | musia byť v `~/.codex/skills/<nazov>/SKILL.md` |
