# Nastavenie kódovacieho agenta

Zdieľateľná konfigurácia kódovacieho agenta pre **Claude Code** a **OpenAI Codex** -
MCP servery, skills, subagenti, hooky a povolenia, celé v súboroch v repozitári.

**Bez pluginov a bez marketplace.** Všetko sú obyčajné textové súbory: dajú sa prečítať,
recenzovať v pull requeste a vrátiť cez `git revert`. Žiadna závislosť na externom
katalógu rozšírení.

Úloha č. 2, kurz práce s kódovacími agentmi.

---

## Rýchly štart

```bash
git clone https://github.com/jurajgabriel/uloha2.git
cd uloha2
claude                 # Claude Code načíta konfiguráciu z repozitára sám
```

Globálna inštalácia (subagenti a skills vo všetkých projektoch) a nastavenie Codexu:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-claude-code.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-codex.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-setup.ps1
```

---

## Čo je vnútri

### MCP servery (5)

Samostatné procesy, ktoré agentovi dodávajú nástroje cez Model Context Protocol.

| Server | Načo je |
|---|---|
| `filesystem` | operácie so súbormi - presuny, hromadné úpravy, výpis stromu |
| `git` | `diff`, `log`, `blame` ako nástroje, nie ako parsovanie textu zo shellu |
| `memory` | znalosti, ktoré prežijú koniec relácie |
| `sequential-thinking` | rozklad zložitého problému na kroky s možnosťou revízie |
| `fetch` | stiahnutie stránky a prevod na markdown - dokumentácia knižníc |

Voliteľné (`github`, `playwright`, `context7`, `postgres`, `time`) sú pripravené
v [`examples/mcp-optional.json`](examples/mcp-optional.json).

→ podrobne: [`docs/01-mcp-servery.md`](docs/01-mcp-servery.md)

### Subagenti (5)

Samostatné inštancie s vlastným kontextom, vlastnou sadou nástrojov a vlastným modelom.

| Subagent | Model | Kedy |
|---|---|---|
| `code-reviewer` | sonnet | po väčšej zmene, pred commitom - iba číta, needituje |
| `test-runner` | sonnet | po zmene kódu - dostane testy do zeleného stavu |
| `security-auditor` | opus | pred merge - tajomstvá, injection, kryptografia |
| `docs-writer` | sonnet | po dokončení funkcionality - README, CHANGELOG |
| `refactor-planner` | opus | pred architektonickou zmenou - plán, nie zásah |

→ podrobne: [`docs/03-subagenti.md`](docs/03-subagenti.md)

### Skills (5)

Postupy, ktoré sa načítajú do kontextu až vtedy, keď sú relevantné.

| Skill | Spúšťa sa pri |
|---|---|
| `conventional-commit` | "sprav commit", "commit message" |
| `pr-description` | príprava pull requestu |
| `tdd-workflow` | "najprv testy", "TDD", nová logika |
| `mcp-doctor` | "MCP nefunguje", "nevidím nástroje" |
| `agent-scaffold` | "vytvor subagenta", "pridaj skill" |

→ podrobne: [`docs/02-skills.md`](docs/02-skills.md)

### Vlastné príkazy (4)

| Príkaz | Čo urobí |
|---|---|
| `/review` | recenzia zmien subagentom `code-reviewer` |
| `/commit` | správa ku commitu podľa Conventional Commits, s potvrdením |
| `/pre-merge` | testy + recenzia + bezpečnostný audit naraz, jeden záver |
| `/mcp-status` | diagnostika MCP konfigurácie |

### Hooky (2)

Vlastné skripty spustené agentom v definovaných bodoch behu.

| Hook | Bod | Čo robí |
|---|---|---|
| `guard-bash.ps1` | `PreToolUse` (Bash) | zablokuje `rm -rf /`, `--force` push, čítanie `.env`, `curl \| sh` |
| `log-edit.ps1` | `PostToolUse` (Edit/Write) | audit stopa každej zmeny súboru |

### Povolenia

Trojúrovňové: `allow` (bez pýtania), `ask` (vyžiada súhlas - `git push`, `git commit`, `fetch`),
`deny` (nikdy - `.env`, `*.pem`, `rm -rf`, force push).

---

## Štruktúra

```
.mcp.json                      MCP servery pre Claude Code
AGENTS.md                      spoločné pravidlá (číta Codex aj Claude Code)
CLAUDE.md                      odkaz na AGENTS.md + špecifiká Claude Code

.claude/
  settings.json                model, povolenia, premenné, hooky
  settings.local.json.example  šablóna pre lokálne (neverzované) nastavenia
  agents/                      5 subagentov
  skills/                      5 skillov (SKILL.md + references/ + scripts/)
  commands/                    4 vlastné príkazy
  hooks/                       guard-bash.ps1, log-edit.ps1

codex/
  config.toml                  ekvivalent pre Codex - MCP servery, profily, sandbox

docs/
  01-mcp-servery.md
  02-skills.md
  03-subagenti.md
  04-claude-code-vs-codex.md
  05-instalacia.md

scripts/
  install-claude-code.ps1
  install-codex.ps1
  verify-setup.ps1

examples/
  mcp-optional.json            voliteľné servery vyžadujúce token alebo službu
```

---

## Ako to funguje pre oboch agentov naraz

| Prvok | Claude Code | Codex |
|---|---|---|
| pravidlá | `CLAUDE.md` → `@AGENTS.md` | `AGENTS.md` |
| MCP | `.mcp.json` | `[mcp_servers.*]` v `config.toml` |
| skills | `.claude/skills/` | `~/.codex/skills/` (kopíruje inštalátor) |
| subagenti | `.claude/agents/` | `codex exec` s vlastným promptom |
| bezpečnosť | `permissions` + hooky | `sandbox_mode` + `approval_policy` |

Skills sú písané raz a používajú sa v oboch agentoch - formát `SKILL.md` je rovnaký.
Symetriu MCP serverov medzi `.mcp.json` a `codex/config.toml` kontroluje `verify-setup.ps1`.

→ podrobné porovnanie: [`docs/04-claude-code-vs-codex.md`](docs/04-claude-code-vs-codex.md)

---

## Bezpečnosť

- V repozitári nie sú žiadne tokeny ani kľúče - iba `${PREMENNA}` a `${PREMENNA:-default}`.
- Lokálne hodnoty patria do `.claude/settings.local.json` (je v `.gitignore`).
- Čítanie `.env`, `*.pem`, `*.key` a adresára `secrets/` je v `deny`.
- `git push` a `git commit` sú v `ask` - agent si vypýta súhlas.
- Hook `guard-bash.ps1` blokuje deštruktívne príkazy skôr, než sa spustia.
- `verify-setup.ps1` prehľadá repozitár na vzory tokenov a kľúčov.

---

## Overenie

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify-setup.ps1
```

Kontroluje platnosť JSON/TOML, frontmatter subagentov a skillov, existenciu
odkazovaných skriptov, symetriu MCP konfigurácií, neprítomnosť pluginov
a neprítomnosť tajomstiev. Chyba = návratový kód `1`.
