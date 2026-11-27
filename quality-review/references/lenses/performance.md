# Lens: Performance

Asks whether a change affects the performance that matters for this project,
and whether any optimization is worth the complexity it adds.

Most code doesn't need to be fast. Performance matters on a few paths: what
users wait for, jobs that run long or often, and whatever drives cost. This
lens finds those paths first and spends its attention there. It weighs every
speedup against what it costs to keep: a cache, a parallel pipeline or a
hand-tuned loop is complexity that has to earn its place.

## What performance means

Different projects care about different kinds. The charter says which apply.

- **Perceived latency**: how long people wait. A response to input should
  feel instant (under about 100 ms). Pages and screens should load in about
  a second, and CLIs should start without a noticeable pause.
- **Duration**: how long batch jobs, builds, imports and pipelines take. This
  matters most for anything long, frequent or blocking other work.
- **Throughput and scale**: how the system behaves with ten times the data,
  users or requests. An approach that is fine at today's size can become the
  bottleneck later.
- **Tail latency**: the slowest 1% of requests, often what users remember.
- **Resource cost**: cloud spend, memory, CPU, battery, bandwidth, API and
  token usage.

## Out of scope

- Wasted work in code that isn't on a hot path. `/simplify` and
  `/code-review` already flag local inefficiencies.
- Unbounded growth that can crash the system or exhaust resources, such as
  queues, caches or connections with no limit. That's the operability lens.
- Denial of service attacks (security).

## Charter inputs

- **Performance**: what matters, the hot paths, any budgets, and what doesn't
  matter.
- **Priorities**: how performance ranks against simplicity and the other
  qualities.

Where the charter doesn't cover these sections, treat the paths behind the README's main tasks as hot, and
leave everything else alone unless the problem is severe (for example,
quadratic work on data that grows).

## Plan stage

1. **Which performance-relevant paths does the plan touch?** If none, say so
   and stop.
2. **What are the sizes?** Data volumes, request rates and payload sizes
   today, and the expected growth.
3. **What cost does the design itself carry?** Look for a network call per
   item, work added to startup, a synchronous step in a user interaction,
   loading everything into memory, chatty APIs.
4. **Is there a budget, and how will it be checked?** A benchmark, a timing
   in CI, a dashboard, or a manual measurement before merging.
5. **Is planned optimization needed yet?** If the plan includes caching or
   parallelism without a measurement behind it, set out the simpler design
   and what it would cost at the expected sizes.

## Change stage

Look first at the hot paths, using the charter or the main tasks, and check:

- **Algorithmic cost at realistic sizes**: nested loops over growing data,
  repeated linear searches, sorting inside loops
- **I/O patterns**: N+1 queries, calls in a loop that could be batched,
  independent calls awaited one after another, missing pagination, fetching
  whole records to use one field
- **Critical path**: work added to startup, page load or a request that could
  be deferred, done lazily or done in the background
- **Blocking**: synchronous I/O or heavy computation on a UI thread or event
  loop
- **Size**: payloads, bundles, images, and dependency weight in client-side
  code
- **Caching**: whether a new cache is justified, bounded, invalidated
  correctly, and measured
- **Regressions**: changes in existing benchmark results, if the project has
  benchmarks

Check each performance claim the change makes ("faster", "no overhead",
"halves the queries") against a measurement or the code. A claim with no
measurement isn't a finding on its own. It matters when it's the reason for
added complexity: then say so in that finding, and mark it `plausible`.

Leave cold paths alone. A 10 ms slowdown in a command run once a day isn't a
finding.

## Audit stage

1. **Find what matters.** Read the charter or README for the main tasks and
   what users wait for. Identify the hot paths: request handlers for the main
   pages, the CLI's most-used commands, the main loops of batch jobs.
2. **Measure, if it's safe to run locally:**
   - startup time of CLIs and apps (`time <cmd> --help`)
   - existing benchmarks
   - query plans for the main queries (`EXPLAIN`)
   - client bundle size, using the build's own report
3. **Check the hot paths** for the patterns in Change stage.
4. **Check that the critical paths are protected.** Is there any benchmark,
   budget or test that would notice a regression?

## Evidence

- **Measurements** (timings, profiles, query plans, sizes) make a finding
  `confirmed`. Give the command and the numbers.
- **Estimates** make it `plausible`. Show the arithmetic, e.g. "one query per
  line item × 200 items per order × 20 ms = about 4 s per page".
- Always state the size the estimate or measurement assumes. A problem at
  10,000 rows may be irrelevant at 100.

## When to report

- **Defect**: a regression beyond a charter budget; an N+1 query or quadratic
  work on a hot path at realistic sizes; blocking work on a UI thread.
- **Decision**: an optimization that buys speed with complexity, or a slow but
  simple design where the speed matters. Put both options side by side, with
  numbers.
- **Improvement**: a cheap win on a hot path that adds no complexity.

Don't report micro-optimizations, slowness on cold paths, or speculative
problems at sizes the project will never reach.

## Example

```
kind: defect
lens: performance
where: api/orders.py:57 (GET /orders)
claim: Listing orders runs one customer query per order.
evidence: The loop at orders.py:57 calls `customers.get(order.customer_id)`
  for each order. With the dev server and 200 seeded orders, the database log
  shows 201 queries per request, and the request took 1.8 s locally.
cost: /orders backs the dashboard home page, which the charter names as the
  main page. The time grows linearly with page size.
lean: Fetch the customers in one query (`customers.get_many(ids)`) or join
  them in the order query. Either is a few lines with no new mechanism.
confidence: confirmed
```
