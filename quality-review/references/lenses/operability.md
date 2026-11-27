# Lens: Operability

Asks whether the software keeps working when things around it fail, whether
anyone can tell when it doesn't, and whether it can be changed and released
safely.

Code that is correct on the happy path can still be hard to live with. It
hangs on a slow dependency, fails silently, fills a disk, breaks clients on
upgrade, or ships a migration nobody can roll back. This lens covers
four areas:

- **reliability**: behaving well under failure
- **observability**: being able to see what's happening
- **compatibility and change safety**: changing without breaking whoever
  depends on it
- **dependencies**: the health of the code the project relies on

It also covers what `/security-review` deliberately excludes: resource
exhaustion, leaks and outdated dependencies.

## Which areas apply

The project type decides which areas matter most. Skip what doesn't apply, and
say so.

| Project type | Emphasis |
|---|---|
| Service or backend | All four areas |
| Library or SDK | Compatibility and dependencies. Reliability only for the I/O it does. |
| CLI | Reliability (timeouts, partial failure), observability (exit codes, `--verbose`), compatibility of flags and output formats |
| Client app | Reliability (offline use, slow networks), observability (crash and error reporting), compatibility of stored data |
| Data pipeline | Reliability (retries, idempotency, partial runs), observability, schema compatibility |

## Out of scope

- Exploitable vulnerabilities (`/security-review`, or the `claude-security`
  plugin for a whole repository).
- Single-line error-handling bugs, such as an exception swallowed in one
  `catch`. `/code-review` already looks for these. This lens looks at the
  policy: how the system handles failure across its boundaries.
- Performance when nothing is failing (the performance lens).

## Charter inputs

- **Purpose and users**: the project type, and who operates it.
- **Human interfaces**: which public interfaces and formats need
  compatibility.
- **Accepted decisions**: known risks that were accepted.

Where the charter doesn't cover these sections, infer the project type, and treat every published interface
and stored format as needing compatibility.

## What to check

**Reliability**
- Every call across a boundary (network, disk, subprocess, external service)
  has a timeout.
- Retries use backoff and a limit, and only repeat operations that are safe
  to repeat (idempotent).
- Failures are handled or reported, never swallowed. A fallback that hides a
  failure is reported as one.
- A failure halfway through leaves state consistent: transactions, cleanup, or
  a safe way to resume.
- Resources have limits: queues, caches, buffers, connection pools, file
  handles, memory per request. Anything acquired is released on every path,
  including errors.
- Shutdown is graceful: in-flight work finishes or is safely abandoned.
- When an optional dependency is down, the system degrades instead of failing
  as a whole.

**Observability**
- When something fails, the operator can tell what, where and why: errors are
  logged once, at the right level, with context such as IDs and inputs.
- Logs contain no secrets or personal data.
- The key operations have metrics, or at least logs that can be counted, and
  services have health checks.
- For CLIs and libraries, the equivalents are meaningful exit codes, errors
  that are raised and not printed and swallowed, and a debug or verbose mode.

**Compatibility and change safety**
- Public interfaces don't change in ways that break existing users: APIs,
  CLI flags and output, config keys, file formats, events, database schemas.
  An intended break is versioned, announced and documented.
- Data migrations are safe on production-size data (no long locks or full
  rewrites of large tables in one step), can be reversed or rolled forward,
  and work during deployment, while old code and the new schema run side by
  side.
- Risky behavior changes can be rolled out gradually (feature flag,
  configuration) and rolled back without a data repair.

**Dependencies**
- Each new dependency is needed. The complexity lens weighs that cost; this
  lens checks the dependency's health.
- Dependencies are maintained (recent releases, issues being answered), have
  compatible licenses, and are pinned through a lockfile.
- There are no known vulnerabilities: run the ecosystem's audit tool if it is
  installed (`npm audit`, `pip-audit`, `cargo audit`, `govulncheck`,
  `osv-scanner`).
- No two packages do the same job, and there is no large transitive tree for a
  small need.

## Plan stage

1. **Failure modes**: for each new external call or component, what happens
   when it is slow, down, or returns nonsense?
2. **Visibility**: how will anyone know it works in production, and how will
   they notice when it stops?
3. **Rollout**: migrations, deployment order, flags, and how to roll back.
4. **Compatibility**: does the plan change anything others depend on? If so,
   what is the transition for them?
5. **New dependencies**: their health, their license, and what else could do
   the job.

## Change stage

Apply the checks above to what the diff adds or changes. List every new call
across a boundary and check each one for a timeout and failure handling, not
a sample. Look hardest at:

- new calls across boundaries
- new background work, queues or caches
- changes to public interfaces and stored formats
- migration files
- changes to dependency manifests and lockfiles

## Audit stage

1. **Dependencies**: run the audit tool, check the lockfile, list unmaintained
   packages (no release in two or more years) and license types, and find
   packages that do the same job.
2. **Boundaries**: inventory the external calls (HTTP clients, database
   access, subprocesses, file I/O in services) and check timeouts and retry
   policy for each.
3. **Error handling**: grep for empty or log-only `catch` and `except` blocks,
   and broad catches (`except Exception`, `catch (e) {}`). Report the counts
   and the worst cases on hot or critical paths.
4. **Observability**: check how logging is configured and used. Look for a
   consistent logger, levels and context, any metrics or health checks, and
   secrets or personal data being logged.
5. **Change safety**: review recent migrations for unsafe patterns, check that
   public interfaces are versioned, and look for a release process
   (changelog, version numbers).
6. **Rank by impact**: problems on critical paths and in code that changes
   often come first.

## Evidence

- Quote the call with no timeout, the `catch` that swallows, the unbounded
  structure.
- For dependencies, give the audit tool's output, or the date of the last
  release and where you found it.
- For a compatibility break, quote the old and new interface, and show a
  caller that would break, inside the repo or as documented usage.
- For migrations, quote the statement and the table size, if it's known.

## When to report

- **Defect**: an external call with no timeout on a critical path; a failure
  that is swallowed or hidden by a silent fallback; an unbounded resource; an
  unintended breaking change; an unsafe or irreversible migration; a dependency
  with a known vulnerability; secrets in logs.
- **Decision**: an intended breaking change and its transition; adding a
  dependency, or replacing one; a rollout strategy; how much observability to
  build.
- **Improvement**: better log context, a missing health check, consolidating
  duplicate dependencies.

Don't ask for production-grade operations in a prototype, script or tool the
charter says is internal. Scale the expectations to the project type.

## Example

```
kind: defect
lens: operability
where: sync/partner_client.py:31
claim: The partner API client has no timeout, so the hourly sync can hang
  indefinitely.
evidence: `requests.get(url, headers=auth)` at partner_client.py:31 passes no
  `timeout`, and requests waits indefinitely by default. The scheduler
  (jobs/schedule.py:12) skips a run while the previous one is still active.
cost: One stalled connection to the partner stops every later sync with no
  error, and nothing alerts on it. The charter names partner data freshness as
  the top priority.
lean: Add `timeout=(5, 30)` and let the existing job-failure alert fire on the
  exception.
confidence: confirmed
```
