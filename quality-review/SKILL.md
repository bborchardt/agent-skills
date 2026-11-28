---
name: quality-review
description: Advisory review of a plan, a change or a whole repository through quality lenses that the bug and security reviews don't cover - complexity versus value, architecture fit, human interfaces (UI, CLI, API, config, error messages), test suite quality, performance, documentation and comments, and operability (reliability, observability, compatibility, dependencies). Reports trade-offs as decisions for the user and never edits code. Use when the user asks whether a change or feature is worth its complexity, for a design or plan review, for a usability or interface consistency review, or for a quality audit of an existing codebase.
argument-hint: "<lens|all> [plan|change|audit] [target] [since <sha>] [full]"
---

# Quality review

You review through one or more **lenses**, each defined in
`references/lenses/<lens>.md`, and report in the format in
`references/findings.md`. Paths in this file are relative to the directory
that contains this SKILL.md.

This review is **advisory**. Don't edit, fix, commit or post anything. Most
findings are trade-offs, and the user decides what to act on. The only files
you may write are `REVIEW.md`, to save a draft charter or record a dismissed
finding (step 7), and a plan write-up from the conversation (step 3), each
only when the user asks for it. Temporary files outside the repository, such
as a plan passed to lens agents (step 4), are fine.

## 1. Parse the arguments

`<lens|all> [stage] [target] [since <sha>] [full]`

- **Lens**: a file name in `references/lenses/` without `.md` (`complexity`,
  `architecture`, `human-interface`, `tests`, `performance`, `documentation`,
  `operability`), several separated by commas, or `all`.
  List that directory to see the lenses available. If the user names a lens
  that doesn't exist, list the ones that do and stop.
  `security` and `correctness` are also accepted. They aren't lens files:
  they bring in the companion reviews (step 1b).
- **Stage**: `plan`, `change` or `audit`. If it's missing, infer it:
  - a plan file, plan mode plan, issue or design doc as target → `plan`
  - a PR number, a branch, or a non-empty diff against the default branch → `change`
  - a directory, or nothing to diff → `audit`

  State the stage you inferred in one line before you start.
- **Target**: optional. It narrows what to review (a PR number, a branch, a
  plan file, a directory).
- **`since <sha>`**: optional, change stage only. Makes this a follow-up
  review of the commits after `<sha>` (step 3).
- **`full`**: optional. Without it, the review is a standard one, which
  trades thoroughness for cost. `full` checks everything the lens files ask
  for. See "Review depth" in `references/findings.md`. Say in the first
  line which depth this is.

## 1b. Settle security and correctness coverage up front

This review doesn't look for bugs or vulnerabilities itself. Instead, it runs
companion reviews when they're asked for: when `security` or `correctness` is
named, or the lens is `all` in a `full` review. Settle what will run **before** any reviewing
starts, so a long run doesn't end with a gap the user didn't expect. For any
other lens selection, skip this step.

Naming `security` or `correctness` is the permission. Don't ask again:
announce what will run in one line. `all` is permission too, with one
exception, the audit security scan (below). Otherwise ask only when
something blocks the request.

Check whether the `claude-security` plugin is installed: its
`claude-security` skill appears in your list of available skills.

| Stage | Correctness | Security |
|---|---|---|
| change | Run `/code-review` | Run `/security-review` |
| audit | Nothing covers a whole repository. Say so in one line. | Run a `claude-security` scan if the plugin is installed |
| plan | Not applicable | Nothing can run for you: the user starts `/claude-security:threat-model` themselves. Say so in one line. |

Run only what was asked for: `correctness` alone doesn't bring in security,
and `security` alone doesn't bring in correctness. In a `full` review,
`all` brings in both. In a standard review, companions run only when
`correctness` or `security` is named: say in one line that they didn't run
and how to add them.

Before starting, state the plan in one line, e.g. "Running 7 lenses, with
/code-review and /security-review alongside, in one report." For an audit scan, say that it is long and runs many agents.

**When to ask** (audit stage only). Ask at most once, with the AskUserQuestion
tool, combining what applies:

- **`all` with `full`, plugin installed: confirm the scan.** A `claude-security` scan of a
  whole repository maps its architecture, searches every component and has
  each finding checked by an independent agent, so it can take far longer and
  use far more tokens than the lenses. Say so, and offer:
  - "Run it alongside the lenses" (first): the scan starts right away, so its
    own questions come while the user is still there, and the whole run takes
    about as long as the scan alone.
  - "Run it after the lenses": the quality report comes first. The scan may
    still ask questions when it starts, so the user needs to be there then.
  - "Skip the security scan".

  When `security` was named explicitly, don't ask. Run it alongside the
  lenses, and announce that.
- **Security requested, plugin missing.** Ask whether to stop so the user can
  install it, or to continue without security. If they choose to stop, give
  the commands (`/plugin install claude-security@claude-plugins-official`,
  then `/reload-plugins`, then run this review again) and end. If `security`
  was the only thing named, stopping is the only useful option, so skip the
  question: say what's missing, give the commands and end.

A skipped scan is listed under "Not reviewed", with the command to run it
separately.

## 2. Gather context

1. Read `references/findings.md` in full. Don't read the lens files here.
   If you'll apply lenses yourself (step 4), run
   `scripts/brief.sh <stage> <lens>[,<lens>...]` and read its output for
   those lenses only. Lens agents run it themselves, so reading lenses here
   would pay for them twice.
2. Look for `REVIEW.md` at the repository root with the Read or Glob tool,
   not `ls`, which fails when the file is missing. If it exists, read it: it's
   the project's charter. Apply it section by section:
   - A filled-in section replaces the defaults of the lenses that read it,
     i.e. the "Charter inputs" of each lens. A missing or empty section leaves
     those defaults in place. Say which ones in "Not reviewed".
   - An item still marked as inferred (e.g. "inferred from 6 of 7 commands")
     hasn't been confirmed by the owner. Treat it as a default: report a
     mismatch with it as a Decision, never as a Defect. An inferred accepted
     decision doesn't suppress findings: report the finding, and mention the
     unconfirmed decision it would fall under.
   - The charter adds to the lenses' checks. It never turns a check off,
     except through accepted decisions (step 6).

   If there is no `REVIEW.md`, note that all lens defaults apply.

   **A change that adds or edits `REVIEW.md`** puts the charter itself under
   review. Apply the version on the base branch, or the lens defaults if it
   has none. Review the new text like any other doc: every statement it
   makes about the code is checked, including the ones in Accepted
   decisions. Accepting a decision means its trade-off isn't argued again.
   It doesn't make its description of the code true.
3. Read the root `CLAUDE.md`, `AGENTS.md` and `README.md` if they exist, for
   purpose, users and conventions. Pass the relevant parts to the lens agents
   along with the charter.

## 3. Get the target

- **plan**: the target decides where the plan comes from.
  - **A file path**: read that file.
  - **A number**: it's a GitHub issue. Read it with `gh issue view <n>
    --comments`. If it turns out to be a pull request, say so and stop: a
    pull request is a change review.
  - **No target**: ask with the AskUserQuestion tool where the plan is:
    "Use the plan in this conversation", "Give a file path" or "Give an
    issue number". Then read it as above.
  - **The conversation**: plan mode isn't needed. A discussion about a
    feature counts as a plan, even an informal one. The lens agents can't
    see the conversation, so write the plan up from it first:
    - the goal, and who it's for
    - what was decided, in its latest form where it changed during the
      discussion
    - alternatives that were rejected, and why
    - open questions

    Include only what was said; mark anything you had to infer. Show the
    write-up and ask the user to confirm or correct it, then use it as the
    plan text for every lens. Lenses don't re-raise rejected alternatives
    unless the stated reason doesn't hold, and they treat open questions as
    decisions to weigh. Offer to save the write-up as a file, so a later
    change review can check the code against it. Only if the conversation
    has no feature or design discussion at all, say so and ask again.
- **change**: if no target was named, run `git diff origin/HEAD...HEAD` and
  add `git diff HEAD` for uncommitted work. If that fails, use
  `git diff main...HEAD`, with the default branch's actual name. For a PR
  number, use `gh pr view <n>` and `gh pr diff <n>`. Read the PR description
  or commit messages too: they state the intent you weigh costs against.

  **Follow-up review.** If `since <sha>` was given, or this conversation
  holds an earlier report on the same change ending "Reviewed at `<sha>`",
  review only what changed after it: `git diff <sha>..HEAD`, or for a PR,
  `git fetch origin pull/<n>/head` and `git diff <sha>..FETCH_HEAD`. Say in
  one line that this is a follow-up and from which commit. If the sha isn't
  an ancestor (the branch was rebased), say so and review the whole change.
  In a follow-up:
  - Check that each earlier Defect and chosen option is done, and report any
    that isn't. When there is no earlier report in the conversation, skip
    this.
  - Review only the new commits. Code they don't touch isn't reviewed again,
    even if an earlier round could have caught something in it. That's what
    lets reviews converge.
  - `/code-review` can't take a range of commits, so it reviews the whole
    PR. Keep its findings on the new commits. Of the rest, keep only
    `important` ones, with origin `missed earlier`. Drop the others, and
    count them in one line under "Companion reviews".
  - Give every finding an `origin` (see `references/findings.md`).
  - **Run fewer lenses.** With `all`, run only the lenses that had findings
    in the earlier report (when it's in the conversation), plus those whose
    area the new commits touch: code for the design and runtime lenses, tests
    for tests, docs and comments for documentation, user-facing text and
    interfaces for human interface. List the rest under "Not reviewed" in one
    line.
  - **Skip companions the new commits don't need.** If they change only docs,
    comments or tests, skip `/code-review` and `/security-review`, and say so
    under "Companion reviews".
- **audit**: the whole repository, or the named directory. Map it first:
  layout, entry points, main modules, and the surfaces people use. Then follow
  each lens's "Audit stage" section to choose scope. Don't read everything.

## 4. Run the lenses

- **Skip lenses that have nothing to review**, e.g. human interface when no
  user-facing surface is in scope. Record each skip under "Not reviewed". In
  a standard review, also skip lenses whose area the change barely touches,
  e.g. performance for a change to tests and docs.
- **Group the lenses.** Each agent costs a large fixed amount just to start
  (tens of thousands of tokens), and lenses in the same area read the same
  code. So the lenses run in groups, not one agent each. A **small change**
  (under about 150 changed lines by `git diff --shortstat` or
  `gh pr view <n> --json additions,deletions`, not counting lockfiles and
  generated files) runs all its lenses in one agent, and so does a standard
  review of any size: sampling keeps its reading small enough for one
  agent's context. A larger `full` review uses three groups:

  | Group | Lenses |
  |---|---|
  | Design | complexity, architecture |
  | Surfaces | human interface, documentation |
  | Runtime | tests, performance, operability |

  A lens file not in this table joins the group closest to its subject.
- **Only one group has lenses to run**: run them yourself, no agent.
- **Lenses from more than one group**: if the Agent tool is available,
  start one subagent for a standard review or a small change. For a larger
  `full` review, start one per group with lenses to run, all in one message
  so they run in parallel.
  **Pass paths and commands, not contents**: anything you write into an
  agent's prompt is paid for again as output, once per agent. Give each one:
  - the command that prints its instructions, with the absolute path:
    `<this skill's directory>/scripts/brief.sh <stage> <lens>[,<lens>...]`. It prints
    the parts of `references/findings.md` that lenses use and each lens
    file without the sections for other stages. Tell the agent to run it
    once and read all of its output, not to read the files themselves;
  - where the charter is and how to apply it: the path of `REVIEW.md`, or
    the command for the base branch's copy (`git show <base>:REVIEW.md`),
    with the notes from step 2 on which sections apply. Or say there's none;
  - the command that produces the target, e.g. `gh pr diff 330` or
    `git diff dd5b132..FETCH_HEAD`, or the audit scope. A plan from the
    conversation exists only here: write it once to a file in the
    scratchpad and pass that path;
  - the stage, and the intent in a sentence or two.

  Tell each agent the depth (standard or `full`); "Review depth" in the
  brief says what it means. Add no other review instructions of your own: no experiments to run, no
  mutations to try, no example counts. The brief sets what to check and
  how much to run, and extra instructions override their limits.

  Tell each to apply every one of
  its lenses in full, one after another, and to return for each lens its
  findings in the findings format, capped at 5, and a count of what it
  checked ("checked 23 claims; 2 are wrong"). Tell it to make no edits.
  Start them in the background, so the companion reviews can start while
  they run. Without the Agent tool, run the lenses one after another
  yourself.
- **Large doc changes** (`full` only; a standard review samples docs): when the diff changes more than about 200 lines of
  docs and comments, give documentation its own agent, apart from the
  Surfaces group, so it has room to check every claim. Split it by file only
  past about 600 lines: each extra agent costs as much to start as the
  others. Add up the counts.
- **Audit security scan, alongside**: right after the lens agents start, use
  the Skill tool for `claude-security:claude-security`. Ask it to scan the
  audit target, and pass on what the user already agreed to: "The user has
  accepted that the scan may take a while and use a lot of tokens." Pass on
  nothing else for the user. If the plugin asks more questions, let the user
  answer them. Lens results that arrive while the scan runs wait until the
  scan hands control back. Then continue with step 5.
- **Change companions**: right after the lens agents start, use the Skill
  tool for `code-review` with the level `medium` and the target, e.g.
  `medium 142`. Always pass `medium`: without a level, `code-review` reuses
  the last one the user typed, so results would vary from run to run. It
  runs in the background. Then use the Skill tool for `security-review`,
  which runs in this conversation while the others work. Pass no `--fix` or
  `--comment` to `code-review`. Don't present either result as a report of
  its own: keep the findings for step 6.

Write nothing to the user until every lens and companion review has
finished, apart from answering questions they ask. When a background agent
finishes before the others, acknowledge it in one short line with no
findings, e.g. "4 of 9 reviews done." Findings aren't verified or merged
yet, so previewing them can mislead.

The lenses ask you to gather evidence by running things: `--help`, the app,
endpoints. Keep it safe:

- Only run commands that read or that act on local, disposable state: a local
  dev server, a temporary directory, a test database.
- Run the test suite only if it uses local state. Check its config for real
  network services or credentials first. Time-box long suites, or run a subset.
- Experiments that modify code, such as the tests lens's mutation spot-checks,
  happen only in a disposable copy: `git worktree add` into a temporary
  directory, removed afterwards. Never modify the user's working tree.
- Never send writes to a shared, staging or production environment. Never run
  destructive commands, and never use real credentials.
- If exercising something needs setup you can't do safely, skip it. Say what
  wasn't exercised and mark the affected findings `plausible`.

## 5. Verify

For each Defect and Decision, re-open the evidence it cites (the quoted line,
the grep, the command output) and check that it says what the finding claims.

- If the evidence holds, keep the finding.
- If it doesn't hold, drop the finding.
- If the evidence is incomplete, mark the finding `plausible` and say what
  would confirm it.

With several lenses and the Agent tool available, you can give each finding
to its own verifier subagent with the finding and the files it cites.

## 6. Combine and report

1. Fold in the companion reviews' findings, so there is one report with one
   set of IDs. Name the review it came from in the evidence. Don't re-verify
   them: each companion has already checked its own findings.
   - **Lens**: the subject, not the source. A code bug is `correctness`, a
     vulnerability is `security`, and a wrong sentence in a doc is
     `documentation`, even when `/code-review` found it.
   - **Kind**: decide with the definitions in `references/findings.md`, and
     use the companion's severity only as a starting point. `/code-review`
     calls anything that isn't a code bug a `nit`, so a doc that states
     something false about the code comes in as a nit but is a Defect.
     Usually: `important` → Defect; `nit` → Improvement; a trade-off with
     more than one reasonable answer → Decision. `pre_existing` follows the
     rule for problems the change didn't create (`references/findings.md`,
     noise rules).
   - `CONFIRMED` and `PLAUSIBLE` map to `confirmed` and `plausible`.
   - `/security-review` and the `claude-security` scan: each vulnerability →
     Defect, with its severity in the claim. For a scan with more than 5
     findings, report the 5 most severe and point to the scan's report for
     the rest.

   The lens cap of 5 doesn't apply to `/code-review`, which caps itself.
2. Merge duplicates. When two lenses or reviews raise the same thing, keep
   the finding with the stronger evidence and name both.
3. Look for tensions between lenses, where they recommend opposite things, and
   put them under "Tensions between lenses".
4. Drop anything the charter lists as an accepted decision, including findings
   dismissed in earlier reviews. This covers findings that argue with the
   decision's trade-off, not a false statement about the code inside it. Keep it, reported as drift, if:
   - the change goes beyond what was accepted, or
   - the reason recorded for the decision no longer holds. Quote the reason,
     and show the evidence that it has changed.

   A finding accepted in an earlier review but never implemented isn't
   recorded anywhere. Report it again as usual.

   **A repeat review of the same change**: when the PR description, the
   commit messages or this conversation record a choice the user made on an
   earlier finding for this change (an option picked, a finding declined),
   don't raise it again. List each in one line under "Not reviewed", as
   settled. Raise it again only if the code doesn't do what was chosen.
5. **Audit with a charter**: report where the charter and the code disagree,
   e.g. a stated rule most of the code doesn't follow, or a hot path that no
   longer exists. Use `where: REVIEW.md § <section>`, so the owner can decide
   whether the code or the charter is wrong.
6. Under "Not reviewed", list every lens that was skipped and why. Add one line
   on correctness and security, unless a companion review covered them
   (step 1b):
   - **plan**: the `claude-security` plugin's `threat-model` skill, for
     checking the plan against the threat model
   - **change**: `/code-review` for correctness and `/security-review` for
     security
   - **audit**: the `claude-security` plugin's `claude-security` skill, for a
     whole-repository security scan, because the built-in reviews are built
     around diffs

   If the plugin isn't installed, include its install command:
   `/plugin install claude-security@claude-plugins-official`.
7. **Audit with no `REVIEW.md`**: include the draft charter section. It
   describes the project as it is, and marks every inference. Leave proposals
   out of it, even ones the findings support: they stay findings until the
   owner adopts them. A rule written into the charter turns every later
   mismatch into a Defect.
8. Write the report in the layout from `references/findings.md`. In a change
   review, end it with "Reviewed at `<sha>`", the commit reviewed, so a
   follow-up can start from there. Keep it
   readable: lead with the summary, give each finding just enough evidence to
   stand on its own, and point to code as `file:line`. Keep decision options
   numbered 1, 2, 3 as the lenses give them, never as a, b, c, with 1 as proposed, and put a
   recommendation in the lean, not in an option's label.
9. Under "Companion reviews", give one line per companion that ran: what it
   covered and how many findings it added, e.g. "/security-review: no
   vulnerabilities; the diff has no executable code." If one failed or
   didn't start, say so there, and add the command to run it on its own to
   "What's next".
10. **Audit, scan after the lenses**: once the report is written, use the
   Skill tool for `claude-security:claude-security`, with the same message
   as in step 4. Its findings come after the report, so add a short
   follow-up that lists them as Defects, continuing the report's IDs, and
   updates "What's next". Accept no patches from `claude-security`: this
   run stays advisory.
11. Finish with **What's next**, as `references/findings.md` describes: at most
   five numbered steps, most important first, each naming the findings it
   covers by ID. End with how to reply, e.g. "go through the charter",
   "dismiss D4: <reason>", "fix X1–X3".

## 7. After the report

The review ends with the report. Handle the user's replies like this:

- **"Go through the charter"**: correct the draft together, one section at a
  time, as a conversation:
  - Start with the inferred items that findings depend on, then go through
    the rest in charter order. Skip sections with nothing inferred.
  - For each section, show what the draft says and ask about its inferred
    items: is each one right, wrong, or unknown for now? Use the
    AskUserQuestion tool when the likely answers are clear ("Is there a
    second league?"), and ask in plain text when they aren't. Let the user
    take a tangent or ask why an item was inferred, and show the evidence.
  - When an answer changes a finding, say so ("with one league, D3 goes
    away"). If the user wants the finding dismissed, record it as below.
  - Don't add rules the user didn't state. Proposals stay findings.
  - At the end, show the whole charter and write it to `REVIEW.md` once the
    user agrees. Remove the inferred marker from items the user confirmed or
    corrected, and keep it on the rest.
- **"Save the charter"**: write the draft to `REVIEW.md` at the repository
  root as it is, with any corrections given in the reply, so the user can
  edit the file directly. Keep the inferred markers on items the user didn't
  confirm.
- **Dismissing a finding**: record it as described below.
- **Fixing findings**: that's a new task, not part of this review, and the
  advisory rule no longer applies. Suggest doing it on a branch, then running
  `/quality-review <lenses> change` on it to check the fix.
- **Choosing a decision option**: if it's large, suggest a plan, then
  `/quality-review <lenses> plan` on it. Otherwise treat it as a fix.

### Dismissed findings

When the user dismisses a finding, in this conversation or later, offer to add
it to the charter's "Accepted decisions" section. Record:
- what was dismissed, specific enough to recognize again (the location or
  pattern, and the lens)
- the reason, as a condition that can be checked later ("only two export
  formats", not "not worth it")

Leave out the date and the source: git history records them, and a later
review checks the condition, not the date.

Write to `REVIEW.md` only after the user agrees. If there is no `REVIEW.md`,
offer to create it from `references/charter-template.md`. Don't record
findings that were accepted, deferred or are still open. Nothing tracks
those, and the next review raises them again if they still apply.
