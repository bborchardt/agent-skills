# quality-review

Code review that looks past bugs. Claude Code's built-in reviews find
correctness bugs (`/code-review`), exploitable vulnerabilities
(`/security-review`) and local cleanups (`/simplify`). They don't ask whether
a change is worth what it costs, whether it fits the design, or whether the
people who use it will find it intuitive. This skill asks those questions.

The reviews are advisory. Most of what they find is a trade-off, so they set
out the costs and options and leave the decision to you.

## Correctness and security come from other reviews

This skill doesn't look for bugs or vulnerabilities. Other tools do that
better, so run them alongside it:

| Stage | Correctness | Security |
|---|---|---|
| `plan` | — | `/claude-security:threat-model` creates or updates the repository's threat model, so a plan can be checked against it. Needs the `claude-security` plugin. |
| `change` | `/code-review` (built in) | `/security-review` (built in) |
| `audit` | No whole-repository bug review exists. The tests lens's mutation spot-checks show where bugs would go unnoticed. | `/claude-security:claude-security` scans the whole repository or part of it. Needs the `claude-security` plugin. |

`/code-review` and `/security-review` come with Claude Code. The `claude-security`
plugin is installed separately:

```
/plugin install claude-security@claude-plugins-official
/reload-plugins
```

For security checks while you write code, the `security-guidance` plugin adds
hooks that check edits, each finished turn and each commit.

By default, and whenever you name `security` or `correctness`, the skill
also runs the matching companion reviews: `/code-review` and `/security-review` for a
change, and a `claude-security` scan for an audit. It says up front what it
will run, starts them alongside the lenses, and folds their findings into
the one report, with the same IDs and the same "What's next". `/code-review` always runs at `medium` effort. For a deeper bug
review, run `/code-review high` (or another level) yourself. It asks only in two cases, both in audits:

- **All lenses, with the plugin installed**: a whole-repository security scan can
  cost far more than the lenses, so it asks first: run the scan alongside the
  lenses, after them, or not at all. Naming `security` explicitly skips this
  question and runs the scan alongside. Alongside is the better choice when
  you'll step away: the scan asks its own questions as it starts.
- **The plugin isn't installed**: it asks whether to stop so you can install
  it, or to continue without security.

Anything left uncovered is named in the report's "Not reviewed" section, with
the tool to run.

## Usage

```
/quality-review [PR|branch|file|dir] [lenses] [plan|change|audit] [full] [since <sha>]
```

Everything is optional and can come in any order. With nothing, it reviews
the current branch through every lens, with `/code-review` and
`/security-review`. An audit runs only when you say `audit`, since it costs
far more than a change review.

```
/quality-review help
/quality-review 142
/quality-review 142 docs,tests
/quality-review 142 design full
/quality-review docs/plans/export-formats.md complexity
/quality-review src/cli ux audit
```

Lenses are all of them by default. Name some to run only those:

| Name | Runs |
|---|---|
| `design` | complexity, architecture |
| `surfaces` | human-interface (`ux`), documentation (`docs`) |
| `runtime` | tests, performance (`perf`), operability (`ops`) |
| `correctness` (`bugs`) | `/code-review` |
| `security` | `/security-review` |

Naming lenses leaves out the companion reviews unless you name them too:
`docs,bugs`.

| Stage | Reviews | Use it |
|---|---|---|
| `plan` | A plan, design or issue | Before writing code, when alternatives cost the least |
| `change` | A diff, branch or PR | Before merging |
| `audit` | Existing code | To see the cost already being paid, and to draft a charter |

If the stage is left out, it's inferred from the target: plan or change, never audit.

For a plan review, the target is a file path or a GitHub issue number. With
no target, the skill asks whether to use the plan in the conversation, a file
or an issue. The conversation doesn't need to be in plan mode: a discussion
about a feature works. The skill writes the plan up from it (decisions,
rejected alternatives, open questions) and checks it with you before
reviewing.

**Standard and full reviews.** By default a review trades thoroughness for
cost. It checks the costly things in full (the charter, public interfaces,
writes to outside systems, error handling, the README), samples the rest,
runs no mutations, and runs all the lenses in one agent. The report says
what was sampled, and defects in the sampled parts can get through. Add
`full` for risky changes or a merge that matters: it checks everything and
runs the lenses in parallel groups.

**Follow-up reviews.** A change review ends with "Reviewed at `<sha>`". After
you fix the findings, run the same review again in that conversation, or
pass `since <sha>` in a new one. The follow-up covers only the new commits,
checks the earlier defects are fixed, and labels each new finding as
from a fix, missed earlier or pre-existing. Problems the change didn't
create get one line, not a finding. With all lenses, a follow-up runs only the
lenses that found something last time or whose area the new commits touch,
and skips the companion reviews when the commits change only docs or tests. What's next says when another review
isn't needed, so the rounds end.

Every report ends with **What's next**: up to five steps, most important
first, naming findings by ID (D for decisions, X for defects, I for
improvements). Reply with what you want:

- "go through the charter": correct the draft charter in conversation, one
  section at a time, then save it as `REVIEW.md`
- "save the charter": save the draft as it is and edit the file yourself
- "dismiss D4: <reason>": record a dismissal so it isn't raised again
- "fix X1–X3": start fixing. That's a separate task, and you can check the
  fix with a change review.

To install, see the [repository README](../../../../README.md): either the
plugin (`/quality-review:quality-review`) or a linked folder
(`/quality-review`).

## How it fits together

- **Lenses** (`references/lenses/`): each lens is one aspect of quality. A lens
  file defines what to ask at each stage, how to gather evidence, and what it
  leaves to other reviews. The same file applies at every stage, so a concern
  raised while planning is checked again in the PR.
- **Charter** (`references/charter-template.md`): a per-project `REVIEW.md`
  that tells the lenses what matters for that project: its users, its
  priorities and the decisions already made. An audit drafts one if the
  project has none.
- **Findings** (`references/findings.md`): one report format for every lens.
  It sorts findings into Defects, Decisions and Improvements.
- **Brief** (`scripts/brief.sh <stage> <lenses>`): prints what a lens agent
  reads, the parts of `findings.md` that lenses use and each lens file
  without the other stages' sections, so agents don't carry text that
  doesn't apply.

## Lenses

| Lens | Status |
|---|---|
| [Complexity](references/lenses/complexity.md) | Whether a change is worth what it adds, and cheaper options |
| [Architecture](references/lenses/architecture.md) | Fit with the design, and when the design should change |
| [Human interface](references/lenses/human-interface.md) | Every surface people touch: UI, CLI, APIs, config, messages |
| [Tests](references/lenses/tests.md) | Coverage of risk, test quality, flakiness, pyramid shape, suite speed |
| [Performance](references/lenses/performance.md) | The performance that matters for this project, weighed against complexity |
| [Documentation](references/lenses/documentation.md) | Docs and code comments: audience, grounding, present state, voice |
| [Operability](references/lenses/operability.md) | Reliability, observability, compatibility, dependencies |
| Correctness | `/code-review` |
| Security | `/security-review` for changes, the `claude-security` plugin for audits |

All lenses are drafts until they've been tried on real projects.

To add a lens, create `references/lenses/<name>.md` with the same sections as
the existing ones, keeping the headings `## Plan stage`, `## Change stage` and
`## Audit stage` exactly, since the brief script finds them by name. The skill finds it by file name. Add it to a group in
`SKILL.md` step 4, so it shares an agent with the lenses closest to it.

## Ideas not tried yet

Ways to cut cost further, not yet tried:

- Run the lens agent on a cheaper model (Sonnet), keeping the main session
  on the user's model for folding findings and writing the report. Plan
  reviews may need the stronger model.
- A custom agent type with only the tools the lenses need.
