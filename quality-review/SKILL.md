---
name: quality-review
description: Advisory review of a plan, a change or a whole repository through quality lenses that the bug and security reviews don't cover - complexity versus value, architecture fit, human interfaces (UI, CLI, API, config, error messages), test suite quality, performance, documentation and comments, and operability (reliability, observability, compatibility, dependencies). Reports trade-offs as decisions for the user and never edits code. Use when the user asks whether a change or feature is worth its complexity, for a design or plan review, for a usability or interface consistency review, or for a quality audit of an existing codebase.
argument-hint: "<lens|all> [plan|change|audit] [target]"
---

# Quality review

You review through one or more **lenses**, each defined in
`references/lenses/<lens>.md`, and report in the format in
`references/findings.md`. Paths in this file are relative to the directory
that contains this SKILL.md.

This review is **advisory**. Don't edit, fix, commit or post anything. Most
findings are trade-offs, and the user decides what to act on. The one file you
may offer to write is `REVIEW.md`: a draft charter (step 6) or a dismissed finding (step 7), and only after the user
agrees.

## 1. Parse the arguments

`<lens|all> [stage] [target]`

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

## 1b. Settle security and correctness coverage up front

This review doesn't look for bugs or vulnerabilities itself. Instead, it runs
companion reviews when they're asked for: when the lens is `all`, or `security`
or `correctness` is named. Settle what will run **before** any reviewing
starts, so a long run doesn't end with a gap the user didn't expect. For any
other lens selection, skip this step.

Asking for them is the permission. Don't ask again. Announce what will run in
one line, and ask only when something blocks the request.

Check whether the `claude-security` plugin is installed: its
`claude-security` skill appears in your list of available skills.

| Stage | Correctness | Security |
|---|---|---|
| change | Run `/code-review` | Run `/security-review` |
| audit | Nothing covers a whole repository. Say so in one line. | Run a `claude-security` scan if the plugin is installed |
| plan | Not applicable | Nothing can run for you: the user starts `/claude-security:threat-model` themselves. Say so in one line. |

Run only what was asked for: `correctness` alone doesn't bring in security,
and `security` alone doesn't bring in correctness. `all` brings in both.

Before starting, state the plan in one line, e.g. "Running 7 lenses, then
/code-review and /security-review on this diff. These add time and run their
own agents." For an audit scan, say that it is long and runs many agents.

**The one case that needs a question**: an audit with security requested and
the `claude-security` plugin missing. Ask once, with the AskUserQuestion tool,
whether to stop so the user can install it, or to continue without security.
If they choose to stop, give the commands
(`/plugin install claude-security@claude-plugins-official`, then
`/reload-plugins`, then run this review again) and end. If `security` was the
only thing named, stopping is the only useful option, so skip the question:
say what's missing, give the commands and end.

## 2. Gather context

1. Read `references/findings.md` and each selected lens file in full.
2. Look for `REVIEW.md` at the repository root. If it exists, read it: it's the
   project's charter. Apply it section by section:
   - A filled-in section replaces the defaults of the lenses that read it,
     i.e. the "Charter inputs" of each lens. A missing or empty section leaves
     those defaults in place. Say which ones in "Not reviewed".
   - An item still marked as inferred (e.g. "inferred from 6 of 7 commands")
     hasn't been confirmed by the owner. Treat it as a default: report a
     mismatch with it as a Decision, never as a Defect.
   - The charter adds to the lenses' checks. It never turns a check off,
     except through accepted decisions (step 6).

   If there is no `REVIEW.md`, note that all lens defaults apply.
3. Read the root `CLAUDE.md` and `README.md` if they exist, for purpose,
   users and conventions.

## 3. Get the target

- **plan**: read the plan, issue or design doc. If none was given and none is
  in the conversation, ask for it.
- **change**: if no target was named, run `git diff origin/HEAD...HEAD` and
  add `git diff HEAD` for uncommitted work. If that fails, use
  `git diff main...HEAD`, with the default branch's actual name. For a PR
  number, use `gh pr view <n>` and `gh pr diff <n>`. Read the PR description
  or commit messages too: they state the intent you weigh costs against.
- **audit**: the whole repository, or the named directory. Map it first:
  layout, entry points, main modules, and the surfaces people use. Then follow
  each lens's "Audit stage" section to choose scope. Don't read everything.

## 4. Run the lenses

- **Skip lenses that have nothing to review**, e.g. human interface when no
  user-facing surface is in scope. Record each skip under "Not reviewed".
- **One lens**: run it yourself.
- **Several lenses**: if the Agent tool is available, start one subagent per
  lens, all in one message so they run in parallel. Give each one: the full
  text of its lens file and of `references/findings.md`, the charter (or a
  note that there is none), the stage, the target (diff, plan text or audit
  scope), and the intent. Tell each to return findings in the findings format,
  capped at 5, and to make no edits. Without the Agent tool, run the lenses one
  after another yourself.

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

1. Merge duplicates. When two lenses raise the same thing, keep the finding
   with the stronger evidence and name both lenses.
2. Look for tensions between lenses, where they recommend opposite things, and
   put them under "Tensions between lenses".
3. Drop anything the charter lists as an accepted decision, including findings
   dismissed in earlier reviews. Keep it, reported as drift, if:
   - the change goes beyond what was accepted, or
   - the reason recorded for the decision no longer holds. Quote the reason,
     and show the evidence that it has changed.

   A finding accepted in an earlier review but never implemented isn't
   recorded anywhere. Report it again as usual.
4. **Audit with a charter**: report where the charter and the code disagree,
   e.g. a stated rule most of the code doesn't follow, or a hot path that no
   longer exists. Use `where: REVIEW.md § <section>`, so the owner can decide
   whether the code or the charter is wrong.
5. Under "Not reviewed", list every lens that was skipped and why. Add one line
   on correctness and security, unless a companion review is about to cover
   them (step 1b):
   - **plan**: the `claude-security` plugin's `threat-model` skill, for
     checking the plan against the threat model
   - **change**: `/code-review` for correctness and `/security-review` for
     security
   - **audit**: the `claude-security` plugin's `claude-security` skill, for a
     whole-repository security scan, because the built-in reviews are built
     around diffs

   If the plugin isn't installed, include its install command:
   `/plugin install claude-security@claude-plugins-official`.
6. **Audit with no `REVIEW.md`**: include the draft charter section.
7. Write the report in the layout from `references/findings.md`. Keep it
   readable: lead with the summary, give each finding just enough evidence to
   stand on its own, and point to code as `file:line`.
8. Run the companion reviews settled in step 1b: use the Skill tool
   for `code-review` and `security-review`, and for
   `claude-security:claude-security` with the same target, asking it for a
   scan. Pass no `--fix` or `--comment` to `code-review`, and accept no patches
   from `claude-security`: this run stays advisory. Their output follows this
   report under its own heading, because each one has its own format. If a
   companion review fails, say so in one line.
9. **Audit with no `REVIEW.md`**: last of all, ask whether to save the draft
   charter as `REVIEW.md` at the repository root.

## 7. Dismissed findings

End the report with one line: findings the user dismisses can be recorded so
future reviews don't raise them again.

When the user dismisses a finding, in this conversation or later, offer to add
it to the charter's "Accepted decisions" section. Record:
- what was dismissed, specific enough to recognize again (the location or
  pattern, and the lens)
- the reason, as a condition that can be checked later ("only two export
  formats", not "not worth it")
- the date, and the review or PR it came from

Write to `REVIEW.md` only after the user agrees. If there is no `REVIEW.md`,
offer to create it from `references/charter-template.md`. Don't record
findings that were accepted, deferred or are still open. Nothing tracks
those, and the next review raises them again if they still apply.
