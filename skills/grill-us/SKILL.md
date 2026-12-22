---
name: grill-us
description: Interview the user in rounds of pop-up questions, then write the user story (US.md) of one ticket. Use in semi-auto mode, or when the user asks for a new or changed user story. Use it before the design.
---

# grill-us: interview the user, then write US.md

The main session runs this skill. The other agents do not.
The user story holds the requirement in the words of the user. It does not hold the design.

## Step 1: read the facts
Do not ask the user for a fact that a file can give you. Read `AGENTS.md`, the plan file, the `US.md` and `SDS.md` of earlier tickets, and the code that the ticket changes.
If `US.md` of this ticket exists, each item in it is settled. Ask only about the gaps.

## Step 2: build the decision tree
The frontier is the set of open decisions whose prerequisites are settled.
Round 1 asks for the ticket ID, the release version, and the title, if you do not have them.
Later rounds cover these items when they apply: actor and role, goal, scope, and out of scope. Also cover requirements, business rules (units, money, time, limits), status flow, error cases, and dependencies.

## Step 3: ask in rounds
1. Use `AskUserQuestion`. One call holds at most 4 questions. Make more calls if the frontier is larger.
2. Do not ask a question that depends on another open question of the same round.
3. Give 2 to 4 options. Put the recommended option first and add "(Recommended)".
4. Each question must be clear without other text.
5. After each round, update the tree and ask the next frontier.
6. If the user answers "raise later", choose the recommended option. Write it in `decisions.md`.

Without the `AskUserQuestion` tool, ask in the chat with numbered questions and wait.

## Step 4: confirm
When the frontier is empty, show a short summary of the decisions. Ask the user to confirm it. Do not write `US.md` before the user confirms.

## Step 5: write US.md

```markdown
Ticket: <TICKET-ID> (<tracker link, or "no tracker link yet">)

# <TICKET-ID> <Title>: user story

Status: approved.
Release: <version>
Mode: <mode>

## Story
As <actor>, I want <capability>,
so that <value>.

## Requirements
1. <one requirement that a test can prove>

## Out of scope
- <item> (<ticket that does it, if known>).
```

Use the words and the units of the user and the project. Do not add design detail. Write short sentences.
