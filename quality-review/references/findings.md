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

- `kind`: `defect`, `decision` or `improvement`
- `lens`: the lens that raised it, e.g. `complexity`
- `where`: `file:line`, a plan section, or a named interface (`POST /orders`,
  `--output` flag)
- `claim`: one sentence stating the issue
- `evidence`: what was observed, measured or run. Quote the line, the output or
  the count. A claim with no evidence isn't a finding.
- `cost`: the concrete consequence, i.e. who pays, when and how much. This is
  the counterpart of `/code-review`'s `failure_scenario`.
- `options` (decisions only): two to four choices, always including the change
  as proposed. Give each one's cost and what it gives up.
- `lean` (optional): which option the reviewer would pick, and why, in one
  sentence. It's advice, not a verdict.
- `confidence`: `confirmed` (the evidence settles it) or `plausible` (the
  mechanism is real but depends on something unverified; say what would
  confirm it)

## Report layout

```
## Summary
One paragraph: what the change does, and the two or three things most worth the
reader's attention.

## Decisions
## Defects
## Improvements

## Tensions between lenses
Where lenses pull in different directions, e.g. performance wants a cache and
complexity wants no new state. Name the tension once, here, instead of
reporting contradictory findings.

## Not reviewed
Lenses that were skipped, and why (e.g. "human interface: no user-facing
surface changed"). In an audit, also the parts of the repo that were
sampled or left out.

## Draft charter (audit, only when there is no REVIEW.md)
A filled-in charter-template.md based on what the audit found. Mark every
inference as one ("inferred from 6 of 7 commands"), so the owner can correct it.
```

Leave out empty sections. Order the findings within each section by cost, the
highest first. In an audit, cost includes how often it's paid: a burden on
every change to a frequently changed module ranks above a larger one in code
nobody touches.

## Noise rules

- Respect the charter. Don't re-raise anything listed under accepted
  decisions, including findings dismissed in earlier reviews. Raise it
  again as drift only if the change goes further than what was accepted, or
  the recorded reason no longer holds.
- Each review stands alone. Nothing records findings that were accepted but
  not done, so raise them again if they still apply.
- Raise a pattern once, and list the other places it occurs.
- Leave correctness bugs to `/code-review`, vulnerabilities to
  `/security-review`, and line-level cleanup to `/simplify`. When a lens
  notices one in passing, it adds a single line under "Not reviewed" pointing
  to the right tool.
- Each lens has a cap on findings (5 by default). If more survive, report the
  costliest and say how many were left out.
