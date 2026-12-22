# AGENTS.md

Shared instructions for any coding agent (Claude Code, Antigravity/agy, Codex, Cursor, and others).
Keep this file as the single source of truth. `CLAUDE.md` imports it.

## General behavior
- Read a file before you edit it.
- Make the smallest change that solves the task. Do not refactor unrelated code.
- Ask before any action that is hard to undo: deleting files, force-pushing, changing shared config, sending data to an outside service.
- Run the project's tests or checks before you report a task as done. Report failures as they are. Do not claim success without evidence.
- Never commit secrets, tokens, or `.env` files.
- Commit or push only when the user asks.

## Writing rules (asd-ste100 skill)
The `asd-ste100` skill is already installed on this machine at `~/.claude/skills/asd-ste100`. Do not download it again.
- Claude Code: call the skill with the Skill tool.
- Any other agent (Antigravity/agy, Codex, and others) that has no skill tool: read `~/.claude/skills/asd-ste100/SKILL.md` with your file tool, then follow it. The linter is `~/.claude/skills/asd-ste100/scripts/ste-lint.py`.

Use the `asd-ste100` skill before you finalize text that another agent or a program must parse without a human to resolve ambiguity:
- tool and function descriptions
- error messages and status reports
- system prompts and inter-agent instructions
- procedures and step lists

Rules:
- Use Strict mode for procedures, errors, and tool descriptions. Use STE-flavored mode for README, PR, and changelog prose.
- Do not apply the skill to creative or marketing copy.
- Do not remove a fact, a condition, or a scope qualifier. Do not change the strength of a hedge ("may have failed" is not "failed").
- If a simpler phrase loses precision, keep the longer phrase and add a `Kept as-is:` line.
- For a mechanical first pass, run `python3 <skill-dir>/scripts/ste-lint.py <file>`. The linter checks form only. It does not check meaning.

If the skill is not installed, follow the same principles by hand: active voice, short sentences, one instruction per sentence, no phrasal verbs, no semicolons, one word for one meaning.

## Project section
- Build: `claude plugin validate .`
- Test: `scripts/test-review.sh`
- Lint/format: `python3 ~/.claude/skills/asd-ste100/scripts/ste-lint.py agents/*.md skills/*/SKILL.md README.md`
- Layout: `skills/`, `agents/`, and `scripts/` of the `ticket-flow` plugin. `.claude-plugin/` holds the manifests.
- Conventions: project language is English.
