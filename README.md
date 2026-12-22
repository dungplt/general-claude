# ticket-flow

A Claude Code plugin for a ticket workflow: user story, design, build, check, and your final review.
It is the general form of the birdnest-market Java migration workflow.

## Install

In the project that you want to use it in, run these commands in Claude Code:

```
/plugin marketplace add ~/src/general-claude
/plugin install ticket-flow@general-claude --scope project
```

In the desktop app, use a terminal instead:

```bash
claude plugin marketplace add ~/src/general-claude
```

```bash
claude plugin install ticket-flow@general-claude --scope project
```

Then run `/ticket-flow:setup` once. Start a ticket with `/ticket-flow:ticket`, for example `CR-6 auto-pilot`.

## Parts

| Part | Use |
|---|---|
| `ticket-flow:setup` | Writes the `Ticket flow` section of the project `AGENTS.md` |
| `ticket-flow:ticket` | Runs one ticket in `semi-auto` or `auto-pilot` mode |
| `ticket-flow:grill-us` | Interviews you and writes `US.md` |
| `ticket-flow:implement-sds` | Builds the design with the agents below |
| `ticket-flow:dev` | Writes code and tests (Sonnet, medium) |
| `ticket-flow:reviewer` | Design and finished work of risky tickets only (Opus, medium) |
| `ticket-flow:qc-be`, `ticket-flow:qc-fe` | Check backend and frontend (Haiku, high) |
| `ticket-flow:security` | Red team review (Sonnet, medium) |
| `ticket-flow:lawyer` | Research on the rules of the country, not legal advice (Sonnet, medium) |
| `ticket-flow:finder` | Fast keyword search (Haiku, medium) |
| `scripts/openrouter-review.sh` | Optional free-model challenge of each design. Off by default |

The plugin cannot set the session model. The setup skill asks before it sets `model: opus` and `effortLevel: medium` in the project.

## External review

A free model challenges the design, and the session model accepts or rejects each finding. The script sends only `US.md` and `SDS.md`. It sends no code.

It needs the `openrouter` plugin and `OPENROUTER_API_KEY`. Set `OPENROUTER_SCRIPT` if the script does not find `openrouter.mjs`.

## Check

```bash
claude plugin validate .
```

```bash
scripts/test-review.sh
```
