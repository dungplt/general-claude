---
name: ticket
description: Run one ticket from user story to final review, in semi-auto or auto-pilot mode. Use when the user starts a new ticket, feature, change request, or bug ticket, or names a mode for a ticket.
---

# ticket: the flow of one ticket

The main session (the orchestrator) runs this skill. The other agents do not.

Before you start, read the `Ticket flow` section of `AGENTS.md`. If it does not exist, run the `ticket-flow:setup` skill first.

## Roles
| Role | Does |
|---|---|
| User | Gives the requirement. Reviews at the end. |
| Orchestrator | Writes the user story and the design, runs the agents, checks findings, reports. |
| Free model | Challenges the design through the review script. |
| `ticket-flow:reviewer` | Reviews the design and the finished work of a risky ticket. Never edits. |
| `ticket-flow:dev` | Changes code and writes tests for one task. |
| `ticket-flow:qc-be` | Checks backend changes: build, tests, smoke, performance. Never edits. |
| `ticket-flow:qc-fe` | Checks frontend changes: build, tests, Playwright. Never edits. |
| `ticket-flow:security` | Attacks the change on paper. Never edits. |
| `ticket-flow:lawyer` | Research on the rules of the country. Not legal advice. |
| `ticket-flow:finder` | Fast keyword search in code or web. |

A **risky ticket** touches money, locks or concurrency, login, roles, or security.

## Step 1: set the mode, the ticket, and the branch
1. The user names the mode: `semi-auto` or `auto-pilot`. If the user names no mode, ask.
2. Get the ticket ID from the user or from the plan file. Do not invent an ID.
3. If the ticket branch does not exist, ask once if you may create it. Ask in the same call as item 1 and item 2.
4. If you must create the branch, do this only after the user says yes. This applies to each Git setting. Cut the branch from the release branch: `<type>/<TICKET-ID>-<kebab-title>`. Never cut it from another ticket branch.

| | semi-auto | auto-pilot |
|---|---|---|
| Open questions | The user answers the `ticket-flow:grill-us` interview | The orchestrator answers |
| Design approval | Orchestrator, see "Design approval" | Orchestrator, see "Design approval" |
| User review | Final review | Final review |

## Ticket folder
`.docs/releases/<version>/<TICKET-ID>-<kebab-title>/` holds `US.md`, `SDS.md`, `SDS.html`, and `decisions.md`.

`decisions.md` has one line for each choice that the user did not give you: `D<n>. <what you chose> - <reason>`. Add **check first** to a choice if a wrong choice causes a large rework. Add each review result.

## Step 2: write the user story
- semi-auto: run `ticket-flow:grill-us`. The approved summary of the interview approves `US.md`.
- auto-pilot: answer your open questions. Write each answer in `decisions.md`. If there is no clear answer, choose the option with the smallest code change. Mark each answer about money, personal data, or law **check first**. Write `US.md` in the format of `ticket-flow:grill-us` with `Status: draft, written in auto-pilot mode.`

Write `US.md` in both modes. Add the line `Mode: <mode>`.

## Step 3: design
1. Write `SDS.md`. The first line is a link to the ticket. Headings: Problem, Decision, Alternatives rejected, Impact, Diagrams, API, Data, Tasks, How to verify.
2. Diagrams use Mermaid. Draw a sequence diagram for each main flow, a state diagram when a status changes, and an ER diagram when a table changes.
3. Tasks: give each task an ID, the files that it changes, and a `Depends on:` line with task IDs or `none`. Two tasks that can run at the same time must not change the same file. If the ticket changes a feature, add a smoke task and a performance task. Add each one only if the project has that test.
4. How to verify: name each API test. Cover valid input, each validation error, login and role, not found, and conflict. Name one flow test for each sequence diagram.
5. Write `SDS.html`, a view of `SDS.md` for the user. `SDS.md` is the source. Publish the view only if the user asks.
6. If the ticket touches personal data, money, tax, or consumer rights, and the project names a country, start `ticket-flow:lawyer`. Put the conflicts in `decisions.md`. Mark each one **check first**.
7. If External review is `doc`, run the review (see "External review"). Do this for each design.
8. If the ticket is risky, start `ticket-flow:reviewer` on the design. Give it the findings that you rejected in item 7.
9. Approve the design (see "Design approval").

If the plan contradicts itself, choose the reading with the smallest code change. Mark it **check first**.

## Step 4: build
Run the `ticket-flow:implement-sds` skill. If the design changes, update `SDS.md` and `SDS.html` first.

## Step 5: final review
1. If the ticket is risky, start `ticket-flow:reviewer` on the finished work. Repair each correct finding and check again.
2. Send one message to the user with:
   - the result of each target: pass or fail, with the commands and the totals
   - the finished tasks
   - each decision line, **check first** items first, including choices of agents
   - each open conflict or issue
   - at most one question

## Design approval
You defend the design against each finding.
1. Check each finding against the files.
2. Write it in `decisions.md`: accepted and repaired, or rejected with the reason.
3. Discuss a disputed finding of a Claude agent with `SendMessage` to the same agent. Use at most 2 rounds. Then decide and write both views. The free model gets no second round.
4. If a dispute about money, personal data, law, or scope stays open, ask the user.
5. If no free model and no `reviewer` reviewed the design, write `design not independently reviewed` in `decisions.md` as **check first**. Then ask the user to approve the design before the build.
6. A risky ticket needs a `reviewer` report with a `Result:` line. A report without it is never a pass.

## External review
The script is `scripts/openrouter-review.sh` in the plugin folder. If `${CLAUDE_PLUGIN_ROOT}` is empty, use the folder two levels above the base directory of this skill.

The script sends `US.md` and `SDS.md` to OpenRouter and the model provider. They can log the text. Run it only if External review of the project is `doc`.

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/openrouter-review.sh" --dry-run doc <ticket-folder>
"${CLAUDE_PLUGIN_ROOT}/scripts/openrouter-review.sh" doc <ticket-folder>
```

1. Always do the dry run first. Read the file list. Send only if no file holds a secret or personal data.
2. Run the send in the background. One model can take more than 5 minutes. Wait for the result before you start the `reviewer` or approve the design.
3. Never use a paid model.
4. Write the model and the result in `decisions.md`. Do not act on a finding that the files do not support.
5. If all models fail, report it. Do not try again in a loop.

## Emergency
An emergency is a case where a wait costs money, data, or work that you cannot undo:
- A call needs credit (exit code 4 of the review script).
- The review script reports a possible secret (exit code 3).
- The next step deletes data or files, rewrites history, resets a database, or changes a shared branch.
- A `qc` agent fails three times on the same problem.
- The build environment is broken and you cannot repair it.
- The previous ticket is not in the release branch.

In an emergency, stop all work and start no agent. Send one `PushNotification` with the ticket, the event, and what you need. If it is not sent, write the same line in the chat. Wait for the user. A normal question is not an emergency: it waits for the final review.
