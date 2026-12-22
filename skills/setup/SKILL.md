---
name: setup
description: Set up a project for the ticket-flow plugin. Reads the project, asks only what it cannot find, and writes the Ticket flow section of AGENTS.md. Use once for each project, or when the build, test, or run commands change.
---

# setup: write the project settings of the ticket flow

## Step 1: find the facts
Read `AGENTS.md`, `CLAUDE.md`, `README`, the build files (`package.json`, `pom.xml`, or an equivalent file), the CI files, and the branch names. Do not ask the user for a fact that a file gives you.

## Step 2: ask for the rest
Ask with `AskUserQuestion`. One call holds at most 4 questions. Put the recommended option first. Ask only about items in step 3 that you could not find. Always ask about `External review`, because it sends files to an outside service. Recommend `doc`: a free model challenges each design.

## Step 3: write the section
Add this section to `AGENTS.md` of the project. If the section exists, update it. Write `none` for an item that the project does not have.

```markdown
## Ticket flow
The ticket folder layout of the `ticket-flow` plugin replaces the global `Ticket docs` rule in this project.

- Targets (in order): finish one target before you start the next.
  - `<name>`: path `<dir>`. Build `<cmd>`. Test `<cmd>`. Lint `<cmd>`. Run `<cmd>`. Port `<n>`. Health `<url>`. Conventions: <section or file>.
- Target difference log: <file, or none>
- Start services: <cmd, or none>
- Smoke: <command with <TICKET-ID>, and the folder, or none>
- Frontend tests (Playwright): <command, or none>
- Country for legal research: <country, or none>
- Performance: <command with <TICKET-ID>, and when it runs, or none>
- Ticket IDs: <prefixes and their meaning>. Plan file: <file, or none>
- Release branch: <pattern>. Release version now: <version>
- Git: <only-when-asked | never>
- External review: <off | doc>
```

Defaults: Git is `only-when-asked`. External review is `off`. Performance runs when a ticket is built and before a release.

## Step 4: set up the files
1. If `.gitignore` of a repo has no `.docs/` line, add it. Tell the user.
2. If `.claude/settings.json` of the project does not set `model` to `opus` and `effortLevel` to `medium`, ask the user before you set them. If it has `advisorModel`, ask before you remove it. Claude Code retires the advisor tool. Keep all other keys.
3. If `CLAUDE.md` does not import `AGENTS.md`, add the line `@AGENTS.md`.

## Step 5: report
Show the section that you wrote. List each item that is `none`.
