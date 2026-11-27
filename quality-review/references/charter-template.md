# REVIEW.md: review charter for <project>

<!--
Copy this file to the root of the project as REVIEW.md, or run an audit
(`/quality-review all audit`) to get a draft inferred from the code. Review
lenses read it to learn what matters here.

Each section stands alone. Lenses use the sections that are filled in, and
fall back to their own defaults for sections that are empty or missing. A
draft from an audit marks what it guessed ("inferred from 6 of 7 commands").
Reviews treat those items as guesses until you remove the marker, so check
each one and delete the marker once it's right. Keep it short: a few lines per section is enough,
and it's better to leave a section out than to fill it with generic advice.
Write it about the project as it is now.
-->

## Purpose and users

<!-- What the project does, the problem it solves, and who uses it. Name each
kind of user: end users, API consumers, operators, contributors. -->

## Priorities

<!-- Rank the qualities that matter most here, so the lenses can weigh trade-offs.
Example: "1. Correctness of billing data  2. Simplicity for a two-person team
3. Latency of the checkout page. Throughput isn't a concern." -->

## Human interfaces

<!-- Every surface a person touches: GUI screens, CLI commands, HTTP or library
APIs, config files, environment variables, error messages, generated output.
For each, give the conventions it follows (a design system, an API style guide,
CLI flag naming) and where those conventions are written down. -->

## Architecture

<!-- The main parts, how they depend on each other, and the rules that keep the
design coherent. Example: "Domain logic doesn't import from the web layer.
New integrations go behind the Provider interface." Link to longer design docs. -->

## Complexity budget

<!-- What is cheap here and what needs justification. Example: "New config
options need a real use case from more than one user. New runtime dependencies
need a decision note. Internal refactors are welcome." -->

## Performance

<!-- What performance means for this project: user-perceived latency, batch job
duration, memory on small devices, cloud cost. Name the hot paths and any
budgets. Say what doesn't matter, too. -->

## Testing strategy

<!-- What each test layer is for, what is slow or expensive, and how long the
suite should take. Example: "Unit tests cover the domain. A handful of
end-to-end tests cover login and checkout only." -->

## Documentation

<!-- The audience for each kind of doc, and the voice: second person, present
tense, terse or explanatory. -->

## Accepted decisions

<!-- Trade-offs made on purpose, and review findings dismissed, so reviews don't
raise them again. One line each: what, why, when, and where it was decided.
Write the reason as a condition that can be checked later. A review raises
the item again if the reason stops being true. Examples:
"Accept the Redis dependency for job retries, while retries need to survive
restarts (PR #142, 2026-10)."
"Complexity: no plugin system for export formats while there are fewer than
four formats (audit 2026-11)."
The dates are deliberate, even in a project whose docs carry no history:
they're what lets a review tell whether a reason still holds. Point to code
by name (a function, a file, a constant), not by line number, which drifts.
Don't list work that was agreed but not done yet. This is not a tracker, and
reviews raise those items again on purpose. -->
