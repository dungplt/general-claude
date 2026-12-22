# CLAUDE.md

@AGENTS.md

## Claude Code specifics
- The line above imports `AGENTS.md`. Claude Code reads `CLAUDE.md`, not `AGENTS.md`, so keep the import.
- Put shared rules in `AGENTS.md`. Put only Claude-only rules in this file.
- Skills: call the `asd-ste100` skill with the Skill tool when the writing rules in `AGENTS.md` apply. If it is installed as a plugin, the name may be `asd-ste100:asd-ste100`.
- For a rule that must run every time, use a hook in `settings.json`. A line in this file is guidance, not a guarantee.
