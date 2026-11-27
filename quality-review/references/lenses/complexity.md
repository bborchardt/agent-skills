# Lens: Complexity

Asks whether a change is worth what it adds to the project's lasting cost of
understanding and change, and whether a cheaper option gives most of the same
benefit.

A request that feels small to the person asking can leave the project
permanently harder to work on: one more option to support, one more concept
to learn, one more place that must change in step with another. This lens
makes that cost visible before it's accepted.

## What counts as complexity

Complexity is anything that makes a system harder to understand or change
(John Ousterhout, *A Philosophy of Software Design*). It shows up as:

- **Change amplification**: a simple future change needs edits in many places.
- **Cognitive load**: a developer has to hold more in their head to work safely.
- **Unknown unknowns**: it isn't obvious what else a change affects.

Its causes are **dependencies** (one piece can't be understood or changed
without another) and **obscurity** (important information isn't visible where
it's needed).

## Out of scope

- Line-level simplification such as nesting, duplication and dead code. That's
  `/simplify`, and the same angles run in `/code-review`.
- Whether the design fits the overall architecture. That's the architecture
  lens. Complexity asks about cost. Architecture asks about fit.

## Charter inputs

- **Priorities** and **Complexity budget**: what is cheap here and what needs
  justification.
- **Purpose and users**: who benefits from the change, and how much that
  matters.
- **Accepted decisions**: complexity the project already chose to take on.

Where the charter doesn't cover these sections, assume that new public surface, new dependencies and new
config options need justification, and that internal changes don't.

## Plan stage

Ask before any code exists, when alternatives cost the least:

1. **What's the underlying need?** Requests often arrive as solutions ("add a
   flag to skip validation"). Restate the need ("imports of legacy data fail
   validation"). Options appear once the need is clear.
2. **What does the plan add for good?** List it using the inventory below.
3. **Who benefits, and how often?** One user once a quarter, or every user on
   every run?
4. **What are the cheaper options?** Work through the ladder below.
5. **Is this the second or third occurrence?** A general mechanism built for one
   use case usually guesses wrong. Building the specific case and generalizing
   at the third occurrence is often cheaper.

## Change stage

1. Take the inventory from the actual diff. For each item, check the reason
   given for it: an option "needed by the importer" has a caller in the
   importer, and an abstraction "for future formats" is weighed against the
   formats that exist today.
2. Compare it with the plan, if there was one. Flag drift: things added that the
   plan didn't mention, or more than was accepted.
3. Look for complexity that only a reader of the whole change would notice:
   special cases in shared code paths, state duplicated across modules, a
   concept with two names.

## Audit stage

Existing code has no single change to weigh, so the question becomes: **which
complexity isn't paying for itself?** The cost is already being paid on every
change, and the question is whether to keep paying it.

**Choose the scope.** Complexity costs most where code changes often. Find the
hotspots before reading code:

- Churn: `git log --since=1.year --format= --name-only | sort | uniq -c | sort -rn | head -30`
  lists the files that change most.
- Co-change: files that keep appearing in the same commits without a direct
  dependency between them point to hidden coupling, i.e. change amplification.
- Concentrate on frequently changed files that are also large or deeply
  nested. Code that is complex but rarely touched costs little. Mention it
  only if it blocks something.

**Look for complexity that isn't paying for itself:**

- Config options, flags or env vars that nothing in the repo sets to anything
  but the default
- Feature flags that are fully rolled out, or permanently off
- Interfaces, plugin points or base classes with a single implementation
- Modes, parameters or branches that no caller uses
- One concept with several names, or several concepts sharing one name
- Wrappers that only pass calls through
- Duplicated mechanisms: two ways to do the same thing, e.g. two HTTP
  clients, two config loaders, two retry helpers
- A common change that touches many files. Pick a routine change from the
  git history and count the files it touched.

**The ladder runs in reverse.** Options for complexity that already exists:

1. **Remove it**: delete the unused option, flag, mode or layer.
2. **Merge it**: fold the duplicate mechanism or name into the one that stays.
3. **Inline it**: replace an abstraction that has one user with direct code.
4. **Deprecate, then remove**: for anything outside users might depend on.
5. **Contain it**: keep it, but move it behind one boundary so less code
   knows about it.
6. **Keep it and write down why**: if it earns its place, add it to the
   charter's accepted decisions so future reviews don't raise it again.

**Mind what the repo can't show.** A repo can't show that config keys, flags or
public functions are unused outside it. Users, other repos and deployments
may depend on them. Mark such findings `plausible` and say what would confirm
them (usage telemetry, a search of the deployment config, asking the owners).

## Cost inventory

Count each of these, and name what was added. "3 new config options:
`retry.max`, `retry.backoff`, `retry.jitter`" is better than "adds config".

| Item | Why it lasts |
|---|---|
| New concepts (types, modes, states, lifecycle stages) | Each one is something every future contributor has to learn |
| New config options, flags, env vars | Each one doubles the combinations that need to work, and can rarely be removed once released |
| New public surface (endpoints, exported functions, CLI commands, file formats) | Others depend on it, so changing it later is a breaking change |
| New dependencies (libraries, services, infrastructure) | Upgrades, vulnerabilities, licenses, things to install and run |
| New couplings between modules | Change amplification. Grep for the new cross-module imports and calls. |
| Special cases in shared code | They make the general path harder to read and to change |
| New operational burden (jobs, migrations, caches, queues) | Someone has to run, monitor and recover it |
| Reversibility | Is it behind a flag, internal, and easy to delete? Or is it permanent once shipped? |

Lines of code and number of files touched are weak signals. Report them only
next to the items above.

## Ladder of cheaper options

From cheapest to most expensive. Suggest the cheapest options that still meet
the need, and say what each one gives up.

1. **Don't change the code**: document a workaround or an existing way to do it.
2. **Use an existing mechanism**: configure, compose or extend something already
   there.
3. **Build a narrower version**: the 20% of the feature that covers 80% of the
   need.
4. **Generalize an existing mechanism** instead of adding a special case beside
   it.
5. **Use a well-maintained library** instead of building and maintaining it.
6. **Make it reversible**: ship it internally or behind a flag, and decide on the
   permanent version when there's real usage.
7. **Do the change as proposed.**

An option that doesn't fully meet the request is still worth offering if it
meets the need behind it. Say plainly what it gives up.

## Evidence

- Grep the diff for new exports, config keys, env vars, CLI flags, routes and
  dependency manifest changes. Report the counts and names.
- For couplings, list the cross-module imports and calls the change adds.
- For change amplification, name a likely future change ("add a fourth
  retry policy") and count the places it would touch.
- For "an existing mechanism could do this", name the mechanism, point to its
  location, and give a short sketch of how it would be used.

## When to report

- **Decision** (the usual case): the change adds lasting cost that is large
  compared with its benefit, or a cheaper option exists. Offer options from
  the ladder.
- **Defect**: the change breaks a rule in the charter's Complexity budget
  ("new runtime dependencies need a decision note" and there isn't one), or it
  goes beyond an accepted decision.
- **Improvement**: a small reduction that keeps the benefit, such as merging
  two new options into one.

In an audit, most findings are decisions: removing something that is public or
can be configured has its own cost. Removing something internal with
no users is usually an improvement.

Don't report:

- Cost that is local, internal and easy to remove later.
- Complexity the charter already lists as accepted.
- Complexity that comes with the problem itself. A tax calculator is allowed to
  know about taxes. Ask whether the solution is more complex than the problem.

## Example

```
kind: decision
lens: complexity
where: plan § "Export formats"
claim: Adding a plugin system for export formats is a large lasting cost for
  one new format (Parquet).
evidence: The plan adds a FormatPlugin interface, a registry, a discovery step
  at startup, and a config key `export.plugins`. CSV and JSON are the only
  formats today, both in exporter.py.
cost: Every contributor learns the plugin lifecycle. Startup gains a discovery
  step. The interface is public and hard to change once a plugin depends on it.
options:
  1. Plugin system as planned: any future format without core changes.
  2. Add Parquet next to CSV/JSON in exporter.py (~60 lines): no new concepts.
     A fourth format means editing exporter.py again.
  3. Option 2 now, extract an interface when a third format arrives: same cost
     as 2 today, and the interface is designed from three real cases.
lean: 3. Two formats in eight months doesn't suggest a stream of new ones.
confidence: confirmed
```
