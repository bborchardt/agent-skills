# Findings format

Every lens reports in this format, so one report can combine them.

## Stages

- **Plan**: reviews a plan, design or issue before code exists. Findings point
  to plan sections. This is when alternatives cost the least, so options matter
  most here.
- **Change**: reviews a diff or PR. Findings are about what the change adds or
  breaks, and about drift from the plan or charter.
- **Audit**: reviews existing code with no change in view. Findings are about
  cost that is already being paid. `cost` describes the ongoing burden
  ("every new export format touches 5 files"), and options describe ways to
  reduce it. An audit also drafts a charter if the project has none.

## Kinds of finding

- **Defect**: something is wrong by the project's own standards. Examples: a
  breaking change to a public interface that nobody intended, a charter rule
  broken, an error message that points users to a flag that doesn't exist.
  Even a defect is reported, not fixed. The report says what fixing it would
  take.
- **Decision**: a trade-off the human should make knowingly. The change works,
  but it has a cost that someone could reasonably decline, and there are
  alternatives. Most complexity and architecture findings are decisions.
- **Improvement**: optional. It's worth knowing about, and ignoring it does no
  harm.

When unsure between Defect and Decision, choose Decision. A reviewer that
overstates findings gets ignored.

## Fields

Each finding has:

- `id`: `D1`, `D2`… for decisions, `X1`… for defects, `I1`… for improvements,
  numbered in report order. IDs only last for one report. They let the user
  reply "dismiss D4" or "fix X1–X3".
- `kind`: `defect`, `decision` or `improvement`
- `lens`: the lens that raised it, e.g. `complexity`
- `where`: `file:line`, a plan section, or a named interface (`POST /orders`,
  `--output` flag)
- `claim`: one sentence stating the issue
- `evidence`: what was observed, measured or run. Quote the line, the output or
  the count. A claim with no evidence isn't a finding.
- `cost`: the concrete consequence, i.e. who pays, when and how much. This is
  the counterpart of `/code-review`'s `failure_scenario`.
- `options` (decisions only): two to four choices, numbered 1, 2, 3, with
  option 1 always the change as proposed. Give each one's cost and what it
  gives up, option 1's included. In the report, write each as a bullet that
  starts with its label (`- Option 1: …`), not as a Markdown numbered list:
  the terminal shows a numbered list nested under a bullet as a, b, c. Refer to them by the same numbers everywhere: in the lean, in
  other options ("option 2, plus…"), in tensions and in What's next.
- `lean` (optional): which option the reviewer would pick, and why, in one
  sentence. It's advice, not a verdict.
- `origin` (follow-up reviews only): `from a fix` (code or text added since
  the last review), `missed earlier` (in the earlier diff, and an earlier
  round could have caught it) or `pre-existing` (older than the change). It
  shows whether the fixes need more care, the first round was too shallow,
  or the scope is too wide.
- `confidence`: `confirmed` (the evidence settles it) or `plausible` (the
  mechanism is real but depends on something unverified; say what would
  confirm it)

## Report layout

```
## Summary
One paragraph: what the change does, how much each lens checked ("checked
23 claims; 2 are wrong"), and the two or three things most worth the
reader's attention.

## Defects
## Decisions
## Improvements

## Tensions between lenses
Where lenses pull in different directions, e.g. performance wants a cache and
complexity wants no new state. Name the tension once, here, instead of
reporting contradictory findings.

## Not reviewed
Lenses that were skipped, and why (e.g. "human interface: no user-facing
surface changed"). In an audit, also the parts of the repo that were
sampled or left out.

## Companion reviews (only when any ran)
One line each: what `/code-review`, `/security-review` or the
`claude-security` scan covered, and how many findings it added. Their
findings sit in the sections above with everyone else's, tagged
`lens: correctness` or `lens: security`.

## Draft charter (audit, only when there is no REVIEW.md)
A filled-in charter-template.md based on what the audit found. It describes the
project as it is. Mark every inference as one ("inferred from 6 of 7
commands"), so the owner can correct it. Leave out proposals: those stay in
the findings.

## What's next
At most five numbered steps, most important first. Each one names its
findings by ID, says what the user does, and gives the command or reply to
use. Then one line on how to reply.
```

### What's next

This is how the review hands over to the user. Choose the steps that apply, in
this order:

1. **Charter** (audit, no `REVIEW.md`): go through the draft together, then
   save it. This comes first, because it shapes every later review. Name the
   inferred items that findings depend on, since those are the ones to settle
   first.
2. **Defects**: fix them. Group the ones that can be fixed together. Suggest
   a follow-up review only when a fix adds logic, and only for the lenses
   it concerns (`/quality-review <lenses> change`, which picks up from
   "Reviewed at"). Wording and comment fixes don't need one.
3. **Decisions**: choose an option for each, or dismiss it with a reason so it
   isn't raised again. Name the ones to settle first. Suggest a plan review for
   any option that is a project of its own.
4. **Coverage gaps**: the companion reviews or checks that didn't run, each
   with its command.
5. **Improvements**: optional. Do them when that code is next touched.

For example:

```
1. Go through the draft charter. Reply "go through the charter" to take it
   one section at a time, starting with whether a second league exists
   (D3 depends on it). Or reply "save the charter" to save it as it is and
   edit REVIEW.md yourself.
2. Fix X1–X3: three missing tests for rules the job enforces on MFL. Then run
   /quality-review tests change on the branch.
3. Settle D1 and D3. They're the costliest. D2 and D4–D10 can wait.
4. Run the security scan on its own: /claude-security:claude-security.

Reply "go through the charter", "dismiss D4: <reason>" or "fix X1–X3".
```

What's next must agree with the kinds. If a step says a finding should be
fixed before merging, that finding is a Defect, so reclassify it rather than
calling an Improvement required.

The steps follow the stage. In a change review, fixes and decisions come
before merging. When there are no Defects and no open Decisions, say so
plainly as the first step: "Nothing blocks merging. The rest is optional,
and another review isn't needed." Don't suggest another review for
Improvements. In a plan review, the plan is updated with the chosen
options, and a change review follows once the plan is implemented.

Leave out empty sections. Order the findings within each section by cost, the
highest first. In an audit, cost includes how often it's paid: a burden on
every change to a frequently changed module ranks above a larger one in code
nobody touches.

## Safety

Lenses gather evidence by running things: `--help`, the app, endpoints,
tests. Keep it safe:

- Run only commands that read or act on local, disposable state: a local dev
  server, a temporary directory, a test database.
- Run the test suite only if it uses local state: check its config for
  network services or credentials first. Time-box long suites, or run a
  subset.
- Modify code, e.g. for mutations, only in a disposable `git worktree` in a
  temporary directory, removed afterwards. Never the user's working tree.
- Never write to a shared, staging or production environment, run
  destructive commands, or use real credentials.
- If something needs setup you can't do safely, skip it, say so, and mark
  the affected findings `plausible`.

## Review depth

A review is **standard** unless it was run with `full`. A `full` review
applies the lens files as written. A standard review trades thoroughness for
cost, so it changes them as follows, overriding any "check every" or "not a
sample" in a lens file for the parts it samples:

- **Check the costly things in full.** These are checked as thoroughly as
  in a full review: the charter (`REVIEW.md`), public interfaces and stored
  formats, anything that writes to an outside system or to shared data,
  error handling and failure paths, security-relevant code, and the README.
- **Sample the rest.** Internal comments, guides and other docs, internal
  code with no outside effect: check a handful of each, the riskiest first.
- **No experiments**, except one that settles whether a Defect is real. No
  mutations.
- **Say what was sampled**, in the summary ("checked all 12 charter claims,
  sampled 10 of 30 guide claims") and in "Not reviewed", so the user knows
  what a full review would still cover.

Defects in the sampled parts can get through, and follow-up reviews don't
go back for them. Run `full` for risky changes, or before a merge that
matters.

## Noise rules

- **Check everything, report what fails.** In a `full` change review,
  check all of what the diff adds in your lens's area, not a sample. A
  standard review samples as "Review depth" says. That includes claims the PR description and commit messages make
  ("no behavior change", "faster", "needed by the importer"). A check that
  passes isn't a finding. Say in the summary how much you checked ("checked
  23 claims; 2 are wrong"), so the user can see the coverage without a list
  of things that were fine. Reading is exhaustive; experiments aren't. Running
  code, mutations and test runs stay within each lens's own limits.
- **Report only what would change what the user does.** Before keeping a
  finding, name its consequence: who is affected, how, and when. If you
  can't name one ("could be cleaner", "might confuse someone"), drop it.
  Then ask whether a careful maintainer, knowing the project's priorities,
  would fix it or knowingly accept it because of this finding. If they'd
  shrug, drop it.
  - A `plausible` finding needs a high cost if true. One with a small cost
    is dropped, not reported with a hedge.
  - An Improvement needs a concrete payoff: a cost that recurs, a likely
    mistake, or a reader misled. Wording preferences, alternative styles
    and "consider" suggestions don't qualify.
  - An edge case is reported only if it's likely to happen or costly when
    it does, and the fix is in proportion to the risk.
- The cap is a backstop, not a target. A lens with nothing that clears the
  bar above reports nothing.

- Respect the charter. Don't re-raise anything listed under accepted
  decisions, including findings dismissed in earlier reviews. Raise it
  again as drift only if the change goes further than what was accepted, or
  the recorded reason no longer holds.
- Each review stands alone. Nothing records findings that were accepted but
  not done, so raise them again if they still apply.
- Raise a pattern once, and list the other places it occurs.
- **"Not reviewed" lists only gaps and problems**: what wasn't checked, and
  pre-existing problems worth an issue. Nothing that was checked and is
  fine.
- **Stay inside the change.** A problem the change didn't create is a finding
  only if the change makes it worse or newly depends on it. Otherwise give
  it one line under "Not reviewed" ("pre-existing: the season start is
  decided in five places; worth an issue"), not a Defect or Decision. This
  includes `/code-review`'s `pre_existing` findings. Audits are the place
  for the rest.
- Leave correctness bugs to `/code-review`, vulnerabilities to
  `/security-review`, and line-level cleanup to `/simplify`. When a lens
  notices one in passing, it adds a single line under "Not reviewed" pointing
  to the right tool.
- Each lens has a cap on findings (5 by default). If more survive, report the
  costliest and say how many were left out.
