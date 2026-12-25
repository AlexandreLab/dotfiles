# Bot: <name>

**Status:** draft | agreed on <date> | live since <date>
**Owner:** <the person who approves its work and is told about problems>

## Open questions and assumptions

| Question for the owner | Assumed answer | What changes if it is wrong |
|---|---|---|
| | | |

**Not verified yet:** <facts about tools, data or vendors that the design relies on, and how each will be tested>

## Purpose

<One or two sentences: what it does, for whom, and what it replaces.>

**A good result:** <what the owner judges it by>
**It must never:** <the short list>

## Examples

| Real item | Expected result | Why it is here |
|---|---|---|
| <link or file> | <result> | Normal |
| <link or file> | <result> | Hard, or must be refused |

## Trigger and claim

- **Starts when:** <a condition code can test>
- **Claimed by:** <what code does so that no second run takes it>
- **Runs on:** <machine, timer or event>

## Hand-off

| File | Written by | Holds |
|---|---|---|
| `<input>` | Code | <the item> |
| `<draft>` | Agent | <the work> |
| `<result>` (written last) | Agent | <finished or blocked, and the note for the person> |

## Check

| Rule | Fails when | Source |
|---|---|---|
| <name> | <condition> | <where the rule comes from> |

**Not judged by the check:** <tone, truth, looks and so on, and who judges them>

## States

| Situation | What happens | Who is told |
|---|---|---|
| Finished, and the check passes | | |
| Finished, and the check fails the first time | | |
| Fails again | | |
| The agent says it is blocked | | |
| The agent has gone, or stopped without a result | | |
| The agent is waiting on a prompt, or over time | | |
| The agent could not start | | |
| The run was cut short between the claim and the start | | |
| The agent's sign-in is about to expire, or has expired | | |
| The bot is paused, or its machine is off | | |
| A follow-up arrives, or the draft goes stale, while it waits | | |
| The way of telling people is what broke | | |
| A person changed or took the item | | |
| An outside step failed half way | | |

## Outside effects and approval

| Effect | Done by | Needs a yes from | Can it be undone? |
|---|---|---|---|
| <post, send, move> | Code | <person and place> | <yes, how, or no> |

## Data and access

- **Reads:** <sources>
- **Untrusted text:** <where outside text comes in, or "none">
- **Vendors that see it:** <agent vendors, agreed by the owner on <date>>
- **Kept for:** <how long inputs, drafts and logs are kept, and who deletes them>
- **The agent can reach:** <folders and network>
- **What stops it going further:** <permission setting or sandbox, not the brief>

## Limits

- At once: <n>. Per run: <n>. Time: <minutes>. Spend: <amount, or how it is bounded>
- Each command: <seconds>. Retries of an outside step: <n>. Longest text the platform accepts: <n>
- **Pause:** <how>
- **Dry run:** <command>

## Agent

| Agent | CLI and version, or API | Model | Effort | Start arguments | Passed the trial on |
|---|---|---|---|---|---|
| | | | | | |

**Sign-in:** expires <when, or how to find out>. Renewed by: <who, and the steps, including from another computer>

## Record

- **Log:** <path>
- **State:** <path the agent cannot write to>

## Trial results

| Test | Date | Result |
|---|---|---|
| Normal item | | |
| Broken draft | | |
| Agent stopped half way | | |
| Forbidden action refused by its settings, in every way of writing it | | |

## Later

<What is left out of the first version, and what would have to be true to add it>
