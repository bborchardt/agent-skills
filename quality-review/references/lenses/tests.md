# Lens: Tests

Asks whether the test suite gives real confidence at a reasonable cost: whether
it covers the risky behavior, would fail when that behavior breaks, stays
reliable, and runs fast enough for people to run it.

Coverage numbers say which lines ran, not whether a test would notice if they
did the wrong thing. A suite can have high coverage and still miss bugs,
because its tests check details that don't matter or don't check anything at
all. A slow or flaky suite gets skipped, rerun until it passes, or ignored.
This lens looks at the suite as a tool developers have to trust and use.

## What makes a test good

- **Sensitive**: it fails when the behavior it covers breaks.
- **Resilient**: it keeps passing when the behavior is preserved and only the
  implementation changes.
- **Deterministic**: the same code gives the same result every run.
- **Cheap**: it runs fast and needs little setup.
- **Clear**: when it fails, the name and message say what broke.

Common ways tests fall short:

| Problem | Signs |
|---|---|
| Overspecified | Asserts on internal calls, call order or private state. Mocks everything. Snapshots a whole output when one field matters. Breaks on every refactor. |
| Can't fail | No assertions, or assertions on values the test itself set up. Tests that the mock returns what the mock was told to return. Exceptions caught and ignored. |
| Flaky | Real `sleep`s and timing. The wall clock or time zone. Unseeded randomness. Real network. Dependence on test order or shared state. Concurrency without synchronization. |
| Slow | Real waits. A real database or browser where a unit test would do. Heavy fixtures rebuilt for every test. The same behavior tested at several layers. |
| Unclear | Names like `test_1` or `test_works`. One test checking many unrelated things. Long setup hiding what is being tested. |

## The test pyramid

Verify each behavior at the cheapest layer that can catch its bugs. Fast unit
tests should carry most of the load. Reserve slower integration and end-to-end
tests for what unit tests can't catch:

- wiring between components and configuration
- contracts with real external systems such as databases, queues and APIs
- the few user journeys where a failure would be serious

Some projects deliberately favor integration tests (the "testing trophy"),
for example when most of their risk is in how components connect. The
charter's testing strategy decides the intended shape. This lens checks that
the suite matches it and that each expensive test earns its cost.

## Out of scope

- Bugs in the code under test (`/code-review`). This lens asks whether the
  tests would catch them.
- Style inside test code (`/simplify`).

## Charter inputs

- **Testing strategy**: what each layer is for, and the time budget for the
  suite.
- **Priorities**: where the risk is. Billing logic needs stronger tests than a
  settings page.

Where the charter doesn't cover these sections, assume most behavior should be covered by unit tests, and
that a suite run locally should finish in a few minutes.

## Plan stage

1. **List the risks**: what could go wrong in this change, and how bad it would
   be.
2. **Choose a layer for each risk**: the cheapest layer that can catch it.
3. **Find what's hard to test.** Code that is hard to test at a cheap layer
   often means the design needs a seam: a parameter, an interface or a pure
   function pulled out of I/O code. Raising that now costs less than adding
   slow tests later.
4. **Price any new test infrastructure**: containers, fixtures, recorded
   responses, a browser. It is lasting cost, so weigh it as the complexity lens
   would.

## Change stage

1. **Map the new behavior to tests.** For each new or changed behavior, find
   the test that covers it. List the risky paths with no test: error handling,
   boundaries, empty and maximum inputs, concurrency.
2. **Check modified tests.** A change that **weakens or deletes assertions**
   so the tests pass is the most important thing to catch. Read every changed
   assertion and say whether it still checks the behavior.
3. **Check every new test against the table above**, not a sample: does it
   assert what its name says? Could it fail? Does it depend on implementation
   details? Is any of it flaky? A test named "rejects expired tokens" that
   never checks the rejection is a Defect.
4. **Check the layer**: is a new slow test covering something a unit test
   could?
5. **Check the cost**: did the change add noticeably to the suite's runtime?
6. **Mutations, if they settle something.** Mutations are the slowest part of
   a review. Use at most three, on the riskiest new behavior, and only where
   reading the tests leaves it unclear whether they would catch a bug. Use
   one disposable worktree for all of them. Run only the test files that
   cover the mutated code, not the whole suite. The limit holds even when
   the PR claims its tests catch a list of mutations: check that claim by
   reading the tests, and mutate at most three of the riskiest to confirm.

## Audit stage

1. **Measure the suite**, if it can run safely on local state (see the skill's
   safety rules). Record:
   - total runtime, and the slowest tests (`pytest --durations=20`,
     `go test -json`, the runner's timing report);
   - the coverage report, if the project already has coverage tooling.
2. **Find flaky tests.** Run the suite two or three times, or a subset of it,
   and compare the results. Check CI history for tests that fail and then pass
   on rerun (`gh run list`, and the logs of failed runs).
3. **Find the shape.** Classify tests by layer, using directories, markers or
   what they set up (a real database, a browser, network). Count each layer
   and its share of the runtime. Compare with the charter's strategy.
4. **Sample the quality.** Read the tests for the most-changed and most
   critical modules and check them against the table above.
5. **Spot-check sensitivity with mutations.** For three to five important
   functions, make a small deliberate bug, such as flipping a condition,
   changing a boundary or skipping a call, and run the test files that cover
   it, not the whole suite. A mutation no
   test catches is a gap. Do this **only in a disposable copy** of the
   repository, never in the user's working tree.
6. **Look for tests that aren't running**: skipped or disabled tests, tests
   excluded from CI, and test files the runner never picks up.

## Evidence

- Quote the test lines and the code they cover.
- For runtime and flakiness, give the command you ran and its output.
- For a mutation, give the change you made, the tests you ran, and the fact
  that they passed.
- For coverage gaps, name the behavior and the line, and say why it is risky.

## When to report

- **Defect**: an assertion weakened or removed so a change could pass; a test
  that can't fail; a flaky test introduced; a high-risk behavior left
  untested; tests silently skipped.
- **Decision**: choosing a test layer when the options have real costs;
  adding test infrastructure; a suite whose shape or runtime has drifted from
  the strategy.
- **Improvement**: clearer names, a more focused assertion, cheaper setup.

Don't ask for tests of trivial code, or chase a coverage percentage for its own
sake. Ask how much each suggested test would cost and which bug it would catch.

## Example

```
kind: defect
lens: tests
where: tests/test_orders.py:88
claim: test_cancel_order checks the mock call sequence, not the result.
  It passes even if cancellation leaves the order active.
evidence: The test asserts `repo.save.assert_called_once()` and
  `notifier.send.assert_called_after(repo.save)`. It never reads the order's
  status. In a disposable copy, removing `order.status = CANCELLED`
  (orders.py:142) left all 14 order tests passing.
cost: A regression in cancellation, which issues refunds, would ship
  unnoticed. Meanwhile, reordering the two calls, which is a harmless
  refactor, fails the test.
lean: Assert the order's status, and that one notification was sent, using an
  in-memory repository. Drop the call-order assertion.
confidence: confirmed
```
