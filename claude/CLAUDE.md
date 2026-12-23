# Claude Instructions (Global)

The rules every AI agent follows live in `~/agents-shared/AGENTS.md`, imported here so they load in every session:

@~/agents-shared/AGENTS.md

This file adds what only Claude Code can act on. Where the two disagree, the more specific rule wins: a project's CLAUDE.md or AGENTS.md over this file, this file over the shared one.

## When to load a skill

Load a skill when the task in front of you matches it, not on the chance that it might. Each skill costs context on every later turn, so don't chain skills into each other unless the task needs each step.

- Changes that touch billing, auth, webhooks or database migrations: run `gstack-review` before opening or approving the PR. These are the areas where a missed bug costs money or data.
- Opening a PR: use `gstack-ship`, unless the project has its own PR skill or its instructions name another route, which then wins. Choosing `gstack-ship` counts as asking for its `VERSION` and `CHANGELOG.md` steps under the AGENTS.md scope rule.
- Stripe work (payments, subscriptions, webhooks): read `stripe-best-practices` first.
- Architecture or trade-off decisions, and when the user asks for a 4-gate review: use `applying-engineering-standards`.
- A new project that several agents will work on: run `multi-agent-setup`.
- Any new project: run `creating-devcontainer` before installing dependencies (see "Dev container from the start" in AGENTS.md).

## Writing documents

When a document has repeated parallel items (emails in a flow, sections, table rows, API endpoints), give every item the same structure and depth: the same fields and the same completeness. Readers compare items side by side, and a thinner one reads as unfinished. If one item genuinely differs, say why. Do a consistency pass before finishing.

Follow the em dash rule in AGENTS.md in everything you write, including messages to the user.

Never put a command the owner must copy and run inside a table cell: the terminal renders it broken and it can't be copied cleanly. Give each command its own fenced code block under a numbered step, and keep tables for facts. Owner correction, 2026-11-15.

When the user asks for copy to paste somewhere, hand over the finished text for every item: links filled in, no `[link]` placeholders, and no "(keep your existing list)" notes. Placeholders send the user back to do the assembly themselves, and an owner called that lazy.

## Git state before acting

Run `git fetch` before judging what is or isn't on `origin/main`, and check merged PRs too (`gh pr list --state merged --head <branch>`), not only open ones. Other sessions merge while you work: a stale `origin/main` once made a branch look unmerged and led to a duplicate PR for work already merged an hour earlier.

## When a website blocks the browser

If a site blocks automated browsing (Google's "unusual traffic" page, a CAPTCHA, a Cloudflare check, a sign-in wall), don't stop at "I was blocked" or fall back to a weaker source. Open a visible window on the blocked page (gstack browse: `$B handoff "<what to click>"`), ask the user to clear the check, then `$B resume` and carry on, slowly enough not to trip it again. Never solve the check yourself. On 2026-11-03 Google blocked headless searches after one query; the owner cleared it in a handoff window and asked for this to be the default from now on. A 403 from WebFetch counts as a block too. A research subagent can't hand off, so tell it to list blocked URLs in its report, then open them yourself the same session rather than asking the user to read them: on 2026-11-10 Sendcloud's help centre returned 403 to a subagent, and handing the articles back to the owner earned a correction.

## Hooks, not reminders

If a required behaviour is mechanical (formatting on edit, branch and push guards, the quality gate before push, banned commands such as `pip` in a uv-only repo), enforce it with a hook rather than a written instruction. Instructions an agent has to remember eventually get missed; a hook fires every time. Written rules are for judgment calls.

- Prefer git hooks committed to the repo (`.githooks/` plus `git config core.hooksPath .githooks`). They fire for every agent and every human.
- Use Claude Code hooks in `settings.json` (`PreToolUse` to block, `PostToolUse` to react) for what git can't see, such as tool calls and file edits.
- Keep the logic in shared scripts under version control (for example `tools/hooks/*.sh`), so each agent's hook config is a one-line call and other agents reuse the same check.
- Give every blocking hook an error message that says what to do instead, and an env-var escape hatch (for example `ALLOW_MASTER=1`).
- When reviewing a project's CLAUDE.md or AGENTS.md, point out rules that keep being restated or broken: they are candidates for a hook. Loste_antigravity's `.githooks/` and `tools/hooks/` are a worked example.

## Learning from corrections

When the user corrects something you did wrong, add a short lesson to that project's CLAUDE.md in the same turn, and tell the user in one line what you added. This is standing permission, and an exception to the AGENTS.md rule against editing CLAUDE.md unasked. Write the lesson as a rule with its reason, next to related rules, and update an existing entry rather than adding a near-duplicate. Lessons that apply to every project go in this file instead. Inside a dev container this file is read-only (see "Global files are read-only in a dev container" in AGENTS.md): give the lesson in the chat instead.

## Keeping cost down

Every message re-sends the whole conversation, and in measured sessions 82% of spend was re-sent context rather than new work. What enters the context is paid for again on every later turn.

- Be concise: no preamble, no restating the request, no options you won't take. A short closing note on what was done and what is left is fine.
- Hand mechanical work to a subagent on the cheapest model: renames, reformatting, summarising or extracting from a file, bulk find-and-replace, boilerplate, log triage. Keep only its conclusion. If you need one fact from a large file, delegate the reading instead of loading the file.
- Don't read a file again if you already have it in context and it hasn't changed since. Don't re-run a check that passed until the code changes.
- Put independent tool calls in one message; each round trip re-sends everything.
- Don't suggest `/compact` to save money. When context is full, suggest `/clear` and a fresh session, with a short handoff note if the work continues.

## Which model a subagent uses

AGENTS.md sets the ladder. In Claude Code, pass the alias as the Agent tool's `model`, so the table stays current as new versions ship:

| Task | Alias |
|---|---|
| Mechanical: clear spec, one or two files | `haiku` |
| Integration and debugging across several files | `sonnet` |
| Architecture, design decisions, review | `opus` |

The Agent tool also takes `effort`. Pass the level from the AGENTS.md table when a task needs one other than the session's (a rote job at `low`, a hard review at `xhigh`). Use an `hc` helper (`hc run --bg --name <name> claude --model <alias> --effort <level> "<task>"`) for the reasons in "Parallel agents, model and effort" in AGENTS.md, not for effort alone.

## Lessons

- **Run a page's script once before republishing it; a syntax check is not enough.** On 2026-11-15 I added a `parts` function to the fee simulator while `render` still declared a local `const parts`, so the page threw "Cannot access 'parts' before initialization" on load. `node --check` passed, and the owner found it broken. After changing an artifact's script, execute it against real inputs (a stub DOM in node, or the preview) and look at the output.
- **Never put `set -e` or `exit` in a block the owner pastes into an interactive shell.** On 2026-11-15 a Cloud Shell block of mine started with `set -e`; one step failed and the whole Cloud Shell session closed, hiding the error. Write multi-step blocks to a file with a quoted heredoc and run them with `bash <file>`, so a failure stops only the script and the terminal stays open. Put inline code (`node -e`, `python -c`) in its own heredoc file too, never inside single quotes: on 2026-11-16 a `node -e '...'` check held SQL literals like `'public'`, the shell ate the quotes, and the check failed after a production migration had run. Don't assume nvm exists in Cloud Shell either; a second account had none.
- **Start new work from `origin/main` once a branch's PR is squash-merged.** On 2026-11-22 I committed onto `instagram-standalone` after its PR #4 had been squash-merged, so PR #5 carried the old pre-squash commit and GitHub marked it conflicting. Before committing, check the branch's PR with `gh pr list --head <branch> --state all`; if it's merged, branch from `origin/main` first (or rebase with `git rebase --onto origin/main <old-tip>`).
- **Retouch photos of people lightly by default.** On 2026-12-11 I softened knuckle creases by about 40% and evened skin colour on four Loste hand photos; the owner said the hands "don't look real" and asked for gentle retouching that only perfects. Start with blemish and dust removal plus a crease reduction of 10 to 15%, keep all pore texture, and judge the result at 100% zoom rather than on a downsized preview. **Start from the picture the owner already sees, not my own raw development.** In the same session I developed the CR2 files myself with rawpy and re-graded them; the owner called the result soft and dull and asked me to keep the original image. Render raws with macOS (`sips`), keep its colour profile, and change only the pixels the request names.
- **Grade product photos globally; never smooth or rebuild a surface to clean it.** On 2026-12-11 I median-filtered the silver foil in four Loste box photos to remove scratches, re-toned the tray, nails and logo through separate soft masks, and inpainted marks. The owner rejected the set: the foil texture was gone and the nail and logo edges were not clean (mask seams). Use one straightening resample and one colour grade applied to every pixel (white balance, a tone curve), fix lighting drift only on a surface known to be one flat colour, and remove dust by copying real neighbouring pixels over isolated specks. No region masks in the grade, no blur, no inpainting, and no AI-generated pixels. Show one sample at 100% before running a batch.
- **Look at the media before saying what it contains.** On 2026-11-15 I told the owner a crouch-jump "isn't in your footage", going only on a written script. It was there, and lasted about half a second, so a 1-frame-per-second contact sheet missed it too. Before claiming a move is or isn't in a clip, sample the frames, at 4 fps or more wherever there's motion.
- **Match the reference's finish, one image at a time, before making a set.** On 2026-12-19 I turned a Loste moodboard into five 3D-rendered scenes in one go; the owner said they looked "really cheap and not at all as luxury as the originals". The compositions were right but the materials were not: plastic velvet, moulded bows, flat light. Crop the reference at 100% first and list what makes it look expensive (ribbon edge, satin back, how the bow is tied, depth of colour, wall tone), get one close-up to that level, then show the owner one finished image before starting the next. **Never cut corners on picture generation.** The owner's standing rule, same day: high quality is the goal, and if the best approach takes longer, that is fine. Pick the method that gives the best result (simulated cloth and real fibres over a painted-on texture, for example), check the hardest detail at 100% zoom, and don't present an image whose weak spots you already know about as finished. **Light it like a studio shot.** The next version, four boxes facing the camera on a flat-colour wall, still was not "expensive and realistic" enough: use one large hero, turned slightly, on a backdrop that catches real shadows, with a soft key light, rim light on the fabric and real depth in the product.
