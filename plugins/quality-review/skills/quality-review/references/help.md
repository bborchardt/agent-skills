**quality-review** looks past bugs: whether a change is worth its
complexity, fits the design, and works for the people who use it. It's
advisory: it reports findings and options, and never edits code.

**Usage**: `/quality-review [target] [lenses] [stage] [full] [since <sha>]`,
all optional, in any order.

| Command | Does |
|---|---|
| `/quality-review` | Reviews the current branch through every lens, with `/code-review` and `/security-review` |
| `/quality-review 340` | The same for PR 340 |
| `/quality-review 340 docs,tests` | Only those lenses |
| `/quality-review 340 full` | Checks everything instead of sampling. Costs more. |
| `/quality-review plan` | Reviews a plan before code exists. It asks whether the plan is in this conversation, a file or an issue; give a file or issue number to skip the question. |
| `/quality-review audit` | Reviews the whole repository, or `<dir> audit` for part of it. Costs the most. |

**Lenses**: all of them by default. Name some to run only those.

| Name | Asks |
|---|---|
| `complexity` | Is it worth what it adds? Is there a cheaper option? |
| `arch` | Does it fit the design? |
| `ux` | Are the UI, CLI, API, config and messages consistent and clear? |
| `docs` | Are the docs and comments accurate and written for their reader? |
| `tests` | Would the tests catch a break? Are they reliable and fast? |
| `perf` | Does it affect the performance that matters here? |
| `ops` | Timeouts, failure handling, logging, compatibility, dependencies |
| `bugs` | Correctness bugs: runs `/code-review` |
| `security` | Vulnerabilities: runs `/security-review` |

Groups: `design` (complexity, arch), `surfaces` (ux, docs), `runtime`
(tests, perf, ops).

**Follow-ups**: after fixing, run the same review again in the same
conversation, and it reviews only the new commits. In a new conversation,
add `since <sha>` from the last report's "Reviewed at" line.

**Charter**: a `REVIEW.md` at the repository root tells the review what
matters for the project. `/quality-review audit` drafts one if there's none.

Details are in the README: `<skill dir>/README.md`.
