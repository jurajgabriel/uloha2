# CLAUDE.md

Spoločné pravidlá pre tento repozitár sú v `AGENTS.md` - platia pre Claude Code aj Codex.

@AGENTS.md

## Navyše pre Claude Code

- Subagenti sú v `.claude/agents/`, vypíšeš ich cez `/agents`.
  Vyvolávaj ich cez nástroj `Task`, keď sedí ich `description`.
- Skills sú v `.claude/skills/`, vypíšeš ich cez `/skills`.
- Vlastné príkazy: `/review`, `/commit`, `/pre-merge`, `/mcp-status`.
- Stav MCP serverov: `/mcp`.
- Pred väčšou architektonickou zmenou najprv `refactor-planner`, až potom implementácia.
- Po dokončení funkčného celku spusti `code-reviewer`; pred merge použi `/pre-merge`.
