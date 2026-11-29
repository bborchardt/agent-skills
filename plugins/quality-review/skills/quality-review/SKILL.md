---
name: quality-review
description: Advisory review of a plan, a change or a whole repository through quality lenses that the bug and security reviews don't cover - complexity versus value, architecture fit, human interfaces (UI, CLI, API, config, error messages), test suite quality, performance, documentation and comments, and operability (reliability, observability, compatibility, dependencies). Reports trade-offs as decisions for the user and never edits code. Use when the user asks whether a change or feature is worth its complexity, for a design or plan review, for a usability or interface consistency review, or for a quality audit of an existing codebase.
argument-hint: "[help] [PR|branch|file|dir] [design|surfaces|runtime|<lens>...] [plan|change|audit] [full] [since <sha>]"
---

# Quality review

You review through **lenses** (`references/lenses/<lens>.md`) and report in
the format in `references/findings.md`. Paths are relative to this file's
directory.

This review is **advisory**: don't edit, fix, commit or post anything. The
user decides what to act on. The only files you may write, each only when
the user asks, are `REVIEW.md` (a draft charter or a dismissed finding, step
7) and a plan write-up from the conversation (step 3). Temporary files
outside the repository are fine.

## 1. Parse the arguments

`[target] [lenses] [stage] [full] [since <sha>]`, all optional, in any
order. Read them as the user meant them, including plain words ("just docs
and tests").

- **`help`** (or `?`, or a question about how to use this skill): show
  `references/help.md` as it is, with `<skill dir>` replaced by this
  skill's directory, and stop. Review nothing.

- **Lenses**: default `all`, which is every lens file plus both companion
  reviews (step 1b). Otherwise one or more of, separated by commas or
  spaces:
  - a lens file name in `references/lenses/` without `.md`, or a short form:
    `arch`, `ux` or `ui` (human-interface), `docs`, `perf`, `ops`
  - a group from step 4: `design`, `surfaces`, `runtime`
  - `correctness` (or `bugs`) and `security`: the companion reviews

  Named lenses run only those, plus any companions named (`all,correctness`
  is the same as `all`). If a name matches nothing, list the lenses, groups
  and short forms, and stop.
- **Stage**: `plan`, `change` or `audit`. An audit is expensive, so it
  runs only when `audit` is said. Otherwise infer the stage and say so in
  one line: a plan file, plan mode plan, issue or design doc → `plan`; a PR
  number, a branch, or a non-empty diff against the default branch →
  `change`. If there's nothing to review (no diff, or a directory as
  target), say so and stop, suggesting `/quality-review audit` or
  `/quality-review <dir> audit`, and that an audit costs more than a change
  review.
- **Target**: a PR number, a branch, a plan file, a directory. With none,
  the current branch.
- **`since <sha>`**: optional, change stage only. A follow-up review of the
  commits after `<sha>` (step 3).
- **`full`**: optional. Without it the review is **standard**, trading
  thoroughness for cost; see "Review depth" in `references/findings.md`.
  Say in the first line which depth this is.

## 1b. Settle security and correctness coverage up front

This review doesn't look for bugs or vulnerabilities. It runs companion
reviews for `all` (the default), at either depth, and when `correctness` or
`security` is named. Run only what was asked for: `correctness` doesn't
bring in security, nor the other way round. When lenses were named without
companions, say in one line that correctness and security weren't covered,
and skip the rest of this step.

Settle what will run **before** reviewing, so a long run doesn't end with a
gap the user didn't expect. The request is the permission: announce the
plan in one line ("Running 7 lenses, with /code-review and /security-review
alongside, in one report") and ask only in the cases below. The
`claude-security` plugin is installed if its `claude-security` skill is in
your list of skills.

| Stage | Correctness | Security |
|---|---|---|
| change | Run `/code-review` | Run `/security-review` |
| audit | Nothing covers a whole repository. Say so in one line. | Run a `claude-security` scan if the plugin is installed. Say it is long and runs many agents. |
| plan | Not applicable | Nothing can run for you: the user starts `/claude-security:threat-model` themselves. Say so in one line. |

**When to ask** (audit only, at most once, with AskUserQuestion, combining
what applies):

- **`all`, plugin installed.** A whole-repository scan can take
  far longer and use far more tokens than the lenses. Say so, and offer:
  - "Run it alongside the lenses" (first): its own questions come while the
    user is still there, and the run takes about as long as the scan alone.
  - "Run it after the lenses": the report comes first, but the scan may ask
    questions when it starts.
  - "Skip the security scan".

  When `security` was named explicitly, don't ask: run it alongside.
- **Security requested, plugin missing.** Ask whether to stop so the user can
  install it, or to continue without security. To stop, give the commands
  (`/plugin install claude-security@claude-plugins-official`, then
  `/reload-plugins`, then run this review again) and end. If `security` was
  the only thing named, don't ask: say what's missing, give the commands and
  end.

A skipped scan goes under "Not reviewed", with the command to run it.

## 2. Gather context

1. Read `references/findings.md` in full. Don't read the lens files: if you
   apply lenses yourself (step 4), read the output of
   `scripts/brief.sh <stage> <lens>[,<lens>...]` for those lenses. Agents
   run it themselves, so reading lenses here would pay for them twice.
2. Look for `REVIEW.md` at the repository root with Read or Glob, not `ls`,
   which fails when it's missing. It's the project's charter:
   - A filled-in section replaces the "Charter inputs" defaults of the lenses
     that read it. A missing or empty one leaves them; say which under "Not
     reviewed".
   - An item still marked as inferred ("inferred from 6 of 7 commands") is
     unconfirmed. Treat it as a default: a mismatch is a Decision, never a
     Defect. An inferred accepted decision doesn't suppress findings: report
     the finding and mention the decision it would fall under.
   - The charter adds checks. Only accepted decisions turn any off (step 6).

   With no `REVIEW.md`, all lens defaults apply.

   **A change that adds or edits `REVIEW.md`** puts the charter under review.
   Apply the base branch's version, or the defaults if it has none. Check
   every statement the new text makes about the code, Accepted decisions
   included: accepting a trade-off doesn't make its description of the code
   true.
3. Read the root `CLAUDE.md`, `AGENTS.md` and `README.md` if they exist, for
   purpose, users and conventions. Pass the relevant parts to lens agents.

## 3. Get the target

- **plan**:
  - **A file path**: read it.
  - **A number**: a GitHub issue; read `gh issue view <n> --comments`. If
    it's a pull request, say so and stop: that's a change review.
  - **No target**: ask with AskUserQuestion: "Use the plan in this
    conversation", "Give a file path" or "Give an issue number".
  - **The conversation**: any feature discussion counts, without plan mode.
    Lens agents can't see it, so write it up: the goal and who it's for;
    what was decided, in its latest form; rejected alternatives and why;
    open questions. Include only what was said and mark inferences. Ask the
    user to confirm or correct it, then use it as the plan. Lenses don't
    re-raise rejected alternatives unless the stated reason fails, and treat
    open questions as decisions to weigh. Offer to save it as a file for a
    later change review. If there's no feature discussion, say so and ask
    again.
- **change**: with no target, `git diff origin/HEAD...HEAD` plus `git diff
  HEAD`, or `git diff <default branch>...HEAD` if that fails. For a PR,
  `gh pr view <n>` and `gh pr diff <n>`. Read the PR description or commit
  messages: they state the intent you weigh costs against.

  **Follow-up review**: when `since <sha>` was given, or this conversation
  has a report on the same change ending "Reviewed at `<sha>`". Say so in one
  line, and review `git diff <sha>` (commits since it, plus uncommitted
  work), or for a PR, `git fetch origin
  pull/<n>/head` then `git diff <sha>..FETCH_HEAD`. If the sha isn't an
  ancestor (rebased), say so and review the whole change. If the marker says
  "plus uncommitted changes", git can't separate that work from what's new,
  so the follow-up reviews it again: say so in the same line, and suggest
  committing before a review next time. In a follow-up:
  - Check that each earlier Defect and chosen option is done, if the earlier
    report is in the conversation.
  - Review only the new commits, even if an earlier round could have caught
    something elsewhere. That's what lets reviews converge.
  - `/code-review` reviews the whole PR. Keep its findings on the new
    commits, and of the rest only `important` ones, as `missed earlier`.
    Count the dropped ones in one line under "Companion reviews".
  - Give every finding an `origin`.
  - With `all`, run only the lenses that had findings last time, plus those
    whose area the new commits touch: code for design and runtime lenses,
    tests for tests, docs and comments for documentation, user-facing text
    and interfaces for human interface. List the rest in one line under
    "Not reviewed".
  - If the new commits change only docs, comments or tests, skip
    `/code-review` and `/security-review`, and say so.
- **audit**: the repository or the named directory. Map it first (layout,
  entry points, main modules, the surfaces people use), then follow each
  lens's "Audit stage" to choose scope. Don't read everything.

## 4. Run the lenses

- **Skip lenses with nothing to review**, e.g. human interface with no
  user-facing surface in scope, and in a standard review, lenses whose area
  the change barely touches. Note each under "Not reviewed".
- **Agents.** Each agent costs tens of thousands of tokens just to start,
  so use as few as you can:
  - Lenses from only one group, or no Agent tool: run them yourself.
  - Otherwise, a standard review, or a change under about 150 lines (`git diff
    --shortstat` or `gh pr view <n> --json additions,deletions`, not
    counting lockfiles and generated files): one agent for all lenses.
  - A larger `full` review: one agent per group with lenses to run,
    started in one message so they run in parallel. A lens not listed
    joins the closest group.

    | Group | Lenses |
    |---|---|
    | Design | complexity, architecture |
    | Surfaces | human interface, documentation |
    | Runtime | tests, performance, operability |

    If the diff changes more than about 200 lines of docs and comments, give
    documentation its own agent, split by file only past about 600 lines.
    Add up the counts.
- **The agent prompt.** Pass paths and commands, not contents: what you
  write is paid for again as output, once per agent. Give each:
  - the command for its instructions, with the absolute path:
    `<this skill's directory>/scripts/brief.sh <stage> <lens>[,<lens>...]`,
    to run once and read in full instead of the files;
  - the charter: the path of `REVIEW.md`, or `git show <base>:REVIEW.md`,
    with the notes from step 2, or that there's none;
  - the command for the target (`gh pr diff 330`, `git diff
    dd5b132..FETCH_HEAD`) or the audit scope. Write a plan from the
    conversation to a scratchpad file and pass its path;
  - the stage, the depth (standard or `full`), and the intent in a sentence
    or two.

  Add no review instructions of your own (experiments, mutations, example
  counts): the brief sets what to check and how much to run, and extra
  instructions override its limits. Ask each agent to apply its lenses one
  after another, to return each lens's findings in the findings format with
  a count of what it checked ("checked 23 claims; 2 are wrong"), and to make
  no edits. Start agents in the background.
- **Change companions**, right after the agents start: the Skill tool for
  `code-review` with `medium` and the target (`medium 142`). Always pass
  `medium`: without a level it reuses the user's last one. Never pass
  `--fix` or `--comment`. Then `security-review`, which runs here while the
  others work. Keep both results for step 6, not as reports of their own.
- **Audit scan alongside**, right after the agents start: the Skill tool for
  `claude-security:claude-security` on the audit target, passing only "The
  user has accepted that the scan may take a while and use a lot of
  tokens." Let the user answer its questions. Lens results wait until it
  hands control back.

Write nothing until every review has finished, except answers to the user's
questions. When one finishes early, say so in one line with no findings
("4 of 9 reviews done"): unverified findings can mislead.

When you run things yourself, follow "Safety" in `references/findings.md`.
The brief gives it to agents.

## 5. Verify

For each lens Defect and Decision, re-open the evidence it cites and check it
says what the finding claims. If it holds, keep it. If not, drop it. If it's
incomplete, mark it `plausible` and say what would confirm it. With many
findings, you can give each to its own verifier subagent.

## 6. Combine and report

1. **Fold in companion findings**, one report, one set of IDs, naming the
   source in the evidence. Don't re-verify them.
   - **Lens** is the subject, not the source: a code bug is `correctness`, a
     vulnerability `security`, a wrong sentence in a doc `documentation`,
     even when `/code-review` found it.
   - **Kind** follows the definitions in `references/findings.md`; the
     companion's severity is only a start. `/code-review` calls anything
     that isn't a code bug a `nit`, so a doc stating something false about
     the code is still a Defect. Usually `important` → Defect, `nit` →
     Improvement, a trade-off with more than one reasonable answer →
     Decision, and `pre_existing` follows the noise rule for problems the
     change didn't create. `CONFIRMED`/`PLAUSIBLE` → `confirmed`/`plausible`.
   - Each vulnerability from `/security-review` or a scan is a Defect with
     its severity in the claim. Report a scan's 5 most severe and point to
     its report for the rest. `/code-review` caps itself.
2. **Merge duplicates**, keeping the stronger evidence and naming both
   sources.
3. **Tensions**: where lenses recommend opposite things, report it once
   under "Tensions between lenses".
4. **Accepted decisions**: drop findings that argue with a trade-off the
   charter accepts, including earlier dismissals. A false statement about
   the code inside one is still reported. Report drift if the change goes
   beyond what was accepted, or the recorded reason no longer holds (quote
   it and show the evidence). Findings accepted earlier but never done
   aren't recorded anywhere: report them again.

   **A repeat review of the same change**: a choice the user made on an
   earlier finding (an option picked, a finding declined), recorded in the
   PR description, commits or this conversation, isn't raised again. List
   it as settled in one line under "Not reviewed", unless the code doesn't
   do what was chosen.
5. **Audit with a charter**: report where the charter and the code disagree,
   with `where: REVIEW.md § <section>`, so the owner decides which is wrong.
6. **Not reviewed**: skipped lenses and why, and one line on correctness and
   security unless a companion covered them: for a plan, the
   `claude-security` plugin's `threat-model`; for a change, `/code-review`
   and `/security-review`; for an audit, the plugin's `claude-security`
   scan. If the plugin isn't installed, add
   `/plugin install claude-security@claude-plugins-official`.
7. **Audit with no `REVIEW.md`**: include the draft charter. It describes the
   project as it is and marks every inference. Leave proposals out, even
   ones the findings support: a rule in the charter turns every later
   mismatch into a Defect.
8. **Write the report** in the layout from `references/findings.md`: summary
   first, just enough evidence per finding to stand alone, code as
   `file:line`. Decision options are bullets labeled `Option 1:`, `Option 2:`, never a
   Markdown numbered list (the terminal letters a nested one), with 1
   as proposed and the recommendation in the lean, not a label. A change
   review ends with "Reviewed at `<sha>`", or "Reviewed at `<sha>` plus
   uncommitted changes" when the diff included any, so a follow-up knows
   those were already reviewed.
9. **Companion reviews**: one line each that ran, with what it covered and
   how many findings it added ("/security-review: no vulnerabilities; the
   diff has no executable code"). If one failed or didn't start, say so and
   put the command to run it in "What's next".
10. **Audit scan after the lenses**: once the report is written, run the
    scan as in step 4. Add a short follow-up listing its findings as
    Defects, continuing the IDs, and update "What's next". Accept no patches
    from it.
11. **What's next**, as `references/findings.md` describes: at most five
    numbered steps, most important first, naming findings by ID, then how
    to reply ("go through the charter", "dismiss D4: <reason>", "fix
    X1–X3").

## 7. After the report

- **"Go through the charter"**: correct the draft together, one section at
  a time. Start with inferred items that findings depend on, then the rest
  in charter order, skipping sections with nothing inferred. Show what the
  draft says and ask whether each inferred item is right, wrong or unknown
  for now: with AskUserQuestion when the likely answers are clear, in plain
  text when not. Allow tangents, and show the evidence when asked why. Say
  when an answer changes a finding ("with one league, D3 goes away"). Add no
  rules the user didn't state. At the end, show the whole charter and write
  `REVIEW.md` once the user agrees, removing the inferred marker from items
  they confirmed or corrected.
- **"Save the charter"**: write the draft to `REVIEW.md` as it is, with any
  corrections in the reply, keeping the inferred markers on unconfirmed
  items.
- **Dismissing a finding**, now or later: offer to add it to the charter's
  "Accepted decisions": what was dismissed, specific enough to recognize
  (location or pattern, and lens), and the reason as a condition that can be
  checked ("only two export formats", not "not worth it"). No date or
  source: git history has them. Write only after the user agrees; with no
  `REVIEW.md`, offer to create it from `references/charter-template.md`.
  Don't record findings accepted, deferred or still open: the next review
  raises them again.
- **Fixing findings**: a new task, where the advisory rule no longer
  applies. Suggest a branch, then `/quality-review <lenses> change` on it.
- **Choosing a decision option**: if it's large, suggest a plan and
  `/quality-review <lenses> plan`. Otherwise treat it as a fix.
