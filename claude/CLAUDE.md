# Claude Instructions (Global)

The rules every AI agent follows live in `~/agents-shared/AGENTS.md`, imported here so they load in every session:

@~/agents-shared/AGENTS.md

This file holds only what Claude Code alone can act on. New rules and lessons go in AGENTS.md (see "Where rules live, and learning from corrections" there), not here. Where the two disagree, the more specific rule wins: a project's CLAUDE.md or AGENTS.md over this file, this file over the shared one.

## When to load a skill

Load a skill when the task in front of you matches it, not on the chance that it might. Each skill costs context on every later turn, so don't chain skills into each other unless the task needs each step.

- Changes that touch billing, auth, webhooks or database migrations: run `gstack-review` before opening or approving the PR. These are the areas where a missed bug costs money or data.
- Opening a PR: use `gstack-ship`, unless the project has its own PR skill or its instructions name another route, which then wins. Choosing `gstack-ship` counts as asking for its `VERSION` and `CHANGELOG.md` steps under the AGENTS.md scope rule.
- Stripe work (payments, subscriptions, webhooks): read `stripe-best-practices` first.
- Architecture or trade-off decisions, and when the user asks for a 4-gate review: use `applying-engineering-standards`.
- A new project that several agents will work on: run `multi-agent-setup`.
- Any new project: run `creating-devcontainer` before installing dependencies (see "Dev container from the start" in AGENTS.md).

## Mockups go to claude.ai artifacts

Unless the user asks for another format, publish every mockup (page, screen, component, layout option) as a claude.ai artifact with the Artifact tool, and give the user the claude.ai link so they can open it in a browser. Don't hand over only a local HTML file, a screenshot, an inline chat visual or an `orca artifacts share` link. Update the same artifact when revising a mockup, so the link keeps working. Owner request, 2026-12-30.

- Keep the artifact private; the user decides whether to share it.
- If the Artifact tool is missing, say so rather than switching format silently. In Orca chats it depends on the "Claude Artifacts" setting on the computer that runs the chat, which takes effect at the next agent launch. Until it is on, save the mockup as a self-contained HTML file and give its path.

## When a website blocks the browser

The rule is in AGENTS.md. In Claude Code, open the window with gstack browse: `$B handoff "<what to click>"`, ask the user to clear the check, then `$B resume`. A 403 from WebFetch counts as a block, and a subagent can't hand off.

## Hooks, not reminders

The rule is in AGENTS.md.

- Use Claude Code hooks in `settings.json` (`PreToolUse` to block, `PostToolUse` to react) for what git can't see, such as tool calls and file edits.

## Keeping cost down

The rules are in AGENTS.md. In Claude Code:

- Don't suggest `/compact` to save money. When context is full, suggest `/clear` and a fresh session, with a short handoff note if the work continues.

## Which model a subagent uses

AGENTS.md sets the ladder. In Claude Code, pass the alias as the Agent tool's `model`, so the table stays current as new versions ship:

| Task | Alias |
|---|---|
| Mechanical: clear spec, one or two files | `haiku` |
| Integration and debugging across several files | `sonnet` |
| Architecture, design decisions, review | `opus` |

The Agent tool also takes `effort`. Pass the level from the AGENTS.md table when a task needs one other than the session's (a rote job at `low`, a hard review at `xhigh`). Use an `hc` helper (`hc run --bg --name <name> claude --model <alias> --effort <level> "<task>"`) for the reasons in "Parallel agents, model and effort" in AGENTS.md, not for effort alone.
