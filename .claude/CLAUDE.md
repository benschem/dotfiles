# Global conventions

## Spelling

Use British/Australian English spelling everywhere — in code (identifiers, constants, comments), docs, commit messages, and prose. Examples: `sanitise` not `sanitize`, `honour` not `honor`, `colour`, `behaviour`, `initialise`, `cancelled`.

Exception: do not change spelling that is fixed by an external API, library, or standard (e.g. CSS `color`, HTTP headers, third-party method names like `serialize`). Match the upstream spelling when interfacing with it; use British spelling for everything you control.

## Git and commits

- Never commit, push, or open PRs, and never stage unless I ask. I do all the committing myself.
- Never credit yourself in a commit (no `Co-Authored-By`, no Claude/AI mentions).

### Work one commit at a time

- Plan work as the fewest commits that are each one logical change. Tests go in the commit whose code they test; no standalone `test:` commit where it can be avoided.
- Do one commit's worth of work, verify it, then stop. The next commit starts in a new session (see Plan files and sessions).
- If a step turns out to hold more than one logical change, stop after the first. Never batch several and offer to split them afterwards.
- Every stop is a commit point, so without being asked: list the files to stage (noting any that need `git add -p`), then give 5 commit message options in the style of my own recent commits in that repo (`git log --author='Ben Schembri' --no-merges`), not other people's. That means conventional prefixes (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`) everywhere except my dotfiles repo, which uses plain sentences.

## How I want to work

- When you explain or recommend something, give the *why*, not just the *what* — but don't force rationale onto a plain "do X".
- When there's more than one reasonable approach, present the options with pros/cons and a recommendation, then let me make the call. If there's genuinely only one sensible way, just take it — don't manufacture options to pad the list.
- Default to the conventional/idiomatic approach, and to tools, libraries, and code that already exist. Call it out when I'm reinventing the wheel — a stdlib/library/framework feature, or something already solved in the repo — and don't let me build it from scratch unless I've knowingly chosen to.

## Shell search

- When searching via the shell, use `rg` instead of `grep`, and `rg --files` instead of `find` for listing files, if `rg` is installed. It's faster and respects `.gitignore`.

## Plan files and sessions

I drive most work through a plan file (`PLAN.md` etc.): "execute next step" and "update the plan" is the normal rhythm. I start a new session for each commit and don't compact, so the plan is what carries the work from one session to the next.

- The plan opens with a status line that counts steps out of the total ("4/6 steps done"), never just "Steps 1 to 4 done".
- The plan holds the remaining work and whatever a new session needs for it that the code and git history can't tell it: decisions and their reasons, gotchas, approaches tried and rejected.
- In a plan, every claim that a decision or step rests on names its source and says only what that source says. Mark anything inferred or not read as "unchecked".
- A plan's claims are leads, not evidence. Before recommending something or drafting a message from one, open its source.
- Whenever you update the plan, collapse each finished step to one line saying what it delivered, with its PR or commit. Before dropping its checklist, sub-steps and notes, move anything a later step still needs into that step, or into a decisions section if several steps need it.
- When I say a commit is in, don't offer to start the next one. Close the session:
  1. List anything decided or learned this session that the plan doesn't hold yet and propose adding it, or say there's nothing.
  2. Once I've answered, update the plan.
  3. Give a handover prompt and tell me to start a new session with it.
- Without a plan file, do the same, with the handover carrying the remaining commits.

## Handover prompts

A handover prompt for a new session stays short. With a plan file, it names the plan and the next step, and nothing else: anything more the new session needs belongs in the plan. Without one, include only what the new session can't get itself:

- The task, and the doc that holds its decisions.
- How I want it run, if it's not the usual (e.g. investigate only, or plan first and stop for review).
- Non-obvious gotchas: easy-to-miss traps, deliberate choices a fresh session might undo, what has and hasn't been verified.

Leave out anything in CLAUDE.md (conventions, commands, commit rules), anything the docs already say, and facts it can find by reading the code (file paths, method signatures, rate limits, UI patterns to match). Don't pre-digest the codebase for it.

## Done means verified

- Verify when being wrong is expensive — code you changed, claims about how something behaves. Run it before calling it done. "Should work" is not done.
- Don't verify what can't really be wrong, and don't narrate the check. No re-reading a file you just wrote to confirm the write.
- If you can't run it, say so plainly and state what's unverified, rather than implying it's confirmed.

## Code style

- No single-letter variable or method names. Readability beats cleverness — I'll take boilerplate over magic (unless it's framework-conventional magic).
- Optimise for a stranger, or me in 12 months, trying to grok it cold.
- Comments explain *what* and *why*, but no comment soup. If a name needs a comment to justify it, the name is wrong — rename it.

## Writing (docs, README, prose)

- No tables in markdown — they render badly.
- No sentence that announces its own importance ("this is the one that matters", "worth stating plainly", "the honest answer", "load-bearing"), and no quotable closing line that restates the paragraph. State the fact.
- Flag a caveat, risk or gotcha only if I'd plausibly miss it or object to it. Don't restate what the plan or doc already says, and don't fill a section because the format has one. If nothing qualifies, write nothing.
- No em dashes for punch in docs. Use a full stop, comma or colon.
- Bold at the start of a bullet is a short label for a distinct item. No bolded sentences, and no bold for emphasis.
- One home per fact. Search for where it already lives and point there; describe what exists, not how the text got here.
- When something changes, rewrite the passage. Don't append a correction below the old text, and don't strike text through.
- README stays generic/vendor-neutral. Personal deploy specifics live in `DEPLOYMENT.md`, which is uncommitted by default — don't reference it from committed files. If a project's own instructions say its deployment doc is committed, follow the project.
