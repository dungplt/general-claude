---
name: implement-sds
description: Build an approved design (SDS.md), with dev and qc agents, one target at a time. Use in the build step of the ticket skill, or when the user asks to implement an SDS.
---

# implement-sds: build a reviewed design

The main session runs this skill. It uses no worktrees, no merges, and no commits by agents.
Read the `Ticket flow` section of `AGENTS.md` for targets and commands.

## Step 1: check the input
1. Read `US.md` and `SDS.md` in the ticket folder.
2. Check that `decisions.md` shows that the design passed "Design approval" of the `ticket` skill, or that the user approved the design. If not, do "Design approval" first.
3. Check that each task has an ID, its files, and a `Depends on:` line. Check that two tasks that can run at the same time do not change the same file. If a check fails, repair the design first.

## Step 2: run the task graph on the first target
The frontier is the set of open tasks whose dependencies are done.
1. Start one `ticket-flow:dev` agent for each task in the frontier. Send all calls in one message.
2. Give each agent: the ticket ID, the target path, the path of `SDS.md`, the task ID, the files, and the check command. Do not copy the design text.
3. For a smoke task, start the services and the app first, give the agent the URL, and stop your processes at the end.
4. When a task is done, start the tasks that become ready.
5. If an agent reports failed or blocked, repair the spec or the design. Then start a new agent.

## Step 3: check the work
1. Start `ticket-flow:qc-be` for backend changes and `ticket-flow:qc-fe` for frontend changes. Give each one the SDS path, the target, and the changed files. Tell it to run the smoke or Playwright tests if the project has them. Only one agent at a time can start the app.
2. If the change touches login, roles, money, personal data, user input, file upload, secrets, or dependencies, start `ticket-flow:security`.
   A report without a `Result:` line, for example a refusal, means that the area is not checked. It is never a pass.
3. If an agent reports fail, check each finding. Give all correct problems to one new `dev` agent. Then run step 3 again.
4. If an agent fails three times on the same problem, stop. This is an emergency (see the `ticket` skill).

## Step 4: do the next targets
Start a target only after step 3 passes on the previous target.
1. Do step 2 and step 3 again. Each `dev` agent starts from the code of the first target.
2. Each difference from the first target gets one entry in the difference log: ticket, file, symptom, cause, fix.
3. Use the same smoke and performance tests for all targets. If a test fails on one target only, do not change the test to hide the failure. Report the failure.

## Step 5: finish
1. Run the performance test if the project rule says so. Run the targets one at a time with the same config.
2. Write `.changes/<TICKET-ID>.md` with one line for users. Do this only if the ticket ships a change for users.
3. Commit or push only if Git is `only-when-asked` and the user asks.
