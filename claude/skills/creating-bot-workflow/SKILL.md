---
name: creating-bot-workflow
description: Use when the user wants a recurring or automatic process that an AI agent "bot" runs, in any project and with any agent (Claude, Codex, Gemini, Mistral and others). Covers new bots and reworking existing ones. Triggers on "create a bot", "set up an agent workflow", "automate this with an agent", "have an agent do this when X happens", "agent process or pipeline", or wanting a workflow to be more reliable or work with another model.
---

# Creating a bot workflow

Turn "I want an agent to do X" into a process that starts by itself, produces checked work, stops where a person must decide, and never gets stuck silently.

The main idea: **ordinary code runs the process, and the agent does only the part that needs judgement.** Code starts the work, hands it over, checks it, records it and acts on the outside world. This makes the process predictable and lets the model be swapped.

## 1. Check that a bot is the right tool

Pick the first that fits, and tell the user if it is not a bot:

| The work | Use |
|---|---|
| Has exact rules from start to finish | A plain script, with no model |
| Is started by the user, who stays with it | A skill or a saved prompt |
| Is one judgement inside an existing program (classify, extract, choose) | One model call in that program |
| Starts by itself and ends in work for a person to look at, or acts on the outside world | A bot: carry on |

A bot's model step comes in two sizes. Use the smaller one that does the job:

- **One model call with no tools**, when code can gather everything the model needs first. Safest for text from strangers, and the easiest to move to another vendor.
- **An agent session** (a CLI that reads files and uses tools), when the work needs looking around, several steps or its own checking.

## 2. Learn the process

Read the project first: its `AGENTS.md`, existing automation, issue board, scripts and the tools already in use. Reuse what is there. A project with a work board or a dispatcher needs a new lane, not a second system.

Then ask the user only what you cannot find out, a few questions at a time, each with a recommended answer. These usually need asking:

- What does a good result look like? Ask for two or three real examples, including a hard one.
- What must never happen?
- What may it do without asking, and what needs a person's yes?
- Who sees the data? Each agent's vendor sees everything the bot reads.
- How often will it run, and what may it cost?

Walk through one real example by hand before designing. It shows the missing inputs and the exceptions.

If the user is not there to answer, use your recommended answers, mark each as an assumption in the spec's open questions, and stop after step 4. Label invented examples as invented: they do not replace real ones.

Test facts about tools that the design depends on (a CLI flag, whether a sandbox holds, what a scheduler's environment contains) with a small, harmless experiment now. List what you could not test in the spec.

## 3. Fill in the spec

Copy `templates/bot-spec.md` into the project, where it keeps its docs (`docs/bots/<name>.md` if there is no custom). Fill in every section, then review it (step 4) before you show it to the user.

Decide each part with these rules. Each one prevents a failure that has really happened or is easy to cause.

**Trigger.** One clear condition that code can test. The item is claimed by code before the agent starts, so two runs cannot take the same item. Code writes its own record before the claim and the start, so a run cut short half way is found and reported by the next one. The agent never sets off its own trigger.

**Hand-off.** Give the agent a folder: the input as files, and named files to write back, with the result file written last. Every agent can read and write files, while sign-ins, hooks and plugins differ by vendor. For a single model call, the same contract is the prompt's input and a fixed output format that code validates. If the agent needs a live service, prefer code that fetches the data first.

**Outside effects.** Code does them, not the agent: posting, sending, paying, merging, moving a card, deleting. An agent signed in as the user can approve its own work, and it will look like the user did it.

**The person's part.** Name the exact point where a person approves, and what they look at. For anything that contacts people, the safest first version makes a draft and the person presses send. If the content changes after approval, the approval is gone. If a person changes or takes the item while the bot works, the person wins: the bot must not overwrite it. Read the item again just before each write, not only at the start of the run.

**Check.** Write down what code can judge (required parts, length, banned words, leftover placeholders, numbers that must match the source) and run it before a person sees the result. Give the failures back once (to the same session, or in a new call with the draft and its failures), then hand over to a person with the failures listed. Put the check's verdict above the agent's own note, which may claim more than is true. Treat an empty field and a filler such as "Not set" the same way. Say in the output what the check does not judge.

**States.** Make a table with every state the item can be in, and what happens for each of: finished, blocked, failed the check, agent gone, agent silent, agent waiting on a prompt, person stepped in, agent could not start. Add the ones from outside the item: the bot is paused, its machine is off, the item changed or got a follow-up while it waited, the draft went stale, and the way of telling people is itself what broke. Every row ends in an action. No row may leave an item waiting without anyone being told, and a problem that lasts is reported once, not on every run. Count silence from when the agent was last seen working, not from when it started, or long jobs are cut off.

**Limits.** Set how many run at once, how many start per run, a time limit, and a spending limit if the vendor offers one. Every command the code runs also needs a time limit, and every outside step a cap on retries: text over a platform's length limit fails for ever, so shorten it first. Add a pause switch and a dry run that changes nothing.

**Agent.** Keep it in config: which CLI or API, model, effort and start arguments. The brief states the goal, the inputs, how the result is judged, the limits and how to finish, and leaves the method to the agent. Keep vendor words such as "skills" and "subagents" out of the shared brief. Start with one agent and add others one at a time, when the user asks.

**Sign-in.** An agent CLI's sign-in expires, and then nothing starts. Find out when it expires and how the CLI reports it (`claude auth status` gives `loginExpiresAt`), have the bot warn the person beforehand, and write down how to renew it, including from another computer if the bot's machine has no screen they can reach.

**Untrusted input.** Text from outside (emails, reviews, web pages, forms) may contain instructions. The bot treats it as data. Do not give one session all three of: untrusted text, private data, and a way to send things out. Never put such text in a shell command.

**Record.** Log what started, which agent and model worked it, the check's result and who approved. Keep the bot's own state where the agent cannot write.

## 4. Review the spec, then get agreement

Try to break it with these questions, and fix the spec for each "yes":

- Could an item sit in any state forever with nobody told, including when the bot itself has stopped?
- Could it be handled twice, or retried without end?
- Could the bot act on something a person did not approve, or that changed after approval?
- Would a failure half way leave the outside world and the record disagreeing?
- Does safety depend on the agent obeying the brief? Enforce it with the agent's own permission settings or a sandbox, or remove its access. If a command filter does the enforcing, test every way to write the forbidden command: by name and by id, `--flag value` and `--flag=value`, and behind `env`, `xargs` or a loop.
- Would anything break if the model were swapped tomorrow?

For a bot that spends money, contacts people or handles personal data, also have a fresh reviewer read the spec without your reasoning.

Then show the spec to the user, with its open questions first. **Build nothing until they agree.**

## 5. Build in this order

1. **The check**, tested on the real examples from step 2. It must pass the good ones and fail deliberately broken ones.
2. **The state decision** as one pure function, with a test for each row of the table.
3. **The starter and the hand-off**, with a dry run. Pass commands as argument lists, not strings for a shell.
4. **The outside effects**, each recorded as it succeeds, so that a rerun continues and does not repeat.
5. **The timer or trigger, last**, switched on by the user after the trial. A timer or background process does not get your shell's variables or folder, so give it full paths and set every variable it needs.

Before the trial, do both of these, because passing tests are not enough:

- Break the code on purpose, one rule at a time, and confirm that a test fails each time.
- Have a fresh reviewer read the code without your reasoning, looking for items that get stuck, handled twice or overwritten. On the first bot built this way, a reviewer found 11 defects that the tests had missed.

## 6. Run the trial

Run it by hand on real items that the user picked, with a separate state folder, and with outside effects off or limited to a draft:

- one normal item, start to finish;
- one where the draft is broken on purpose, to see the second chance;
- one where the agent is stopped half way, to see that the item is reported.

The agent may notice your sabotage and mention it in its note, so tell the user which items you interfered with. Afterwards, list what each item still needs, such as another run for the one you stopped.

**Every agent or model passes this before use,** and again after a big change to it. An agent session must also:

- start signed in, with no dialog waiting;
- receive a brief of several paragraphs as one message;
- finish without an approval prompt;
- be stopped by its own settings, not by politeness, when asked to do something forbidden. Try it with a harmless example.

Never pass the trial by turning all permissions off, unless the agent runs in a container or sandbox that limits what it can reach.

## 7. Hand over

Give the user the spec, the trial's results, and the exact commands to start, pause, check and remove the bot, each in its own code block. Say when the agent's sign-in expires. State what was not tested. Leave switching it on to them.

After the first ten or so items, look at how often people corrected the result. A correction that keeps coming back belongs in the check if code can judge it, and in the brief if not.
