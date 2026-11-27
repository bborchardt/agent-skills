# Lens: Architecture

Asks whether a change fits the project's overall design, or stretches or breaks
it, and whether the design itself needs to change to accommodate it.

A codebase stays understandable when its parts have clear responsibilities and
there is one way to do each kind of thing. Each change that works around the
design instead of through it makes the next workaround easier and the design
harder to see. This lens checks that a change keeps the design coherent. When
it can't, the lens makes changing the design a deliberate choice instead of an
accident.

## What counts as architecture

- **Boundaries**: the main parts of the system and what each one is responsible
  for.
- **Dependency direction**: which parts may depend on which. Usually, the core
  domain doesn't depend on delivery details such as the web framework, the
  database or the CLI parser.
- **Placement**: where each kind of code goes. A new parser, endpoint or
  integration has an obvious home.
- **Shared mechanisms**: one way to handle each recurring concern, such as
  config, errors, logging, persistence, concurrency and background work.
- **Data ownership**: each piece of state has one owner and one source of
  truth.
- **Conceptual integrity**: the design reads as if one mind made it (Fred
  Brooks). A newcomer who learns one part can predict how the others work.

## Out of scope

- Whether the change is worth its cost. That's the complexity lens. When a
  design stretch also adds lasting cost, raise it once, under whichever lens
  has the stronger evidence.
- How the interface feels to its users. That's the human interface lens.
- Line-level structure inside a function (`/simplify`).

## Charter inputs

- **Architecture**: the parts, the dependency rules and links to design docs.
- **Accepted decisions**: deliberate exceptions to the design.

Where the charter doesn't cover these sections, infer the design from the code (see Audit stage) and treat the
structure most of the code follows as the intended one. Say that it was
inferred.

## Plan stage

Weigh this lens most heavily while planning. A design change costs least
before code depends on it.

1. **Describe the current design of the affected area** in a few sentences:
   the parts involved, how they depend on each other, and the mechanisms they
   use.
2. **Place the new work.** Where does each new piece go? Does it use an
   existing extension point or mechanism?
3. **Judge the fit.** It's one of:
   - **Fits**: it goes where similar things already go, and uses the existing
     mechanisms.
   - **Stretches**: it works, but only with a special case, a reach across a
     boundary, or a second mechanism next to the existing one.
   - **Breaks**: it can't be built without violating a dependency rule or
     ownership.
4. **For a stretch or a break, set out the options:**
   - **Reshape the feature** so it fits, and say what it gives up.
   - **Build it differently** within the current design. Often the request is
     fine and the planned approach is what doesn't fit.
   - **Evolve the design on purpose**: change the boundary or the mechanism,
     update the design doc and the charter, and plan the migration of existing
     code.
   - **Accept an exception**: record it in the charter's accepted decisions,
     with the reason.
5. **Check for repeated stretches.** If this is the third workaround in the
   same place, the design probably no longer matches the problem. Say so: that
   is a finding in itself.

## Change stage

1. **Dependency direction**: list the imports and calls the diff adds between
   modules. Flag any that go against the rules, any cycle introduced, and any
   type from an inner layer or vendor library that now leaks through a
   boundary.
2. **Placement**: is new code where similar code already lives?
3. **Mechanisms**: does the diff add a second way to do something the project
   already does, such as its own retry loop, config reader or error type?
4. **Ownership**: does code now write state that another part owns, or keep a
   copy that can drift from the source?
5. **Design docs**: if the change deliberately evolves the design, are the
   design doc and charter updated in the same change?
6. **Drift**: if there was a plan, does the change match the design it chose?
   Check each design claim in the PR description too ("goes through the
   Provider interface", "no new dependencies").

## Audit stage

1. **Reconstruct the design.** Map the top-level modules and what each one
   does. Build the dependency graph between them. Use the language's
   import-graph tool if one is installed (`madge`, `pydeps`, `go list -deps`,
   `cargo modules`, `jdeps`), and otherwise grep the import statements and
   aggregate them by module.
2. **Compare it with the stated design.** If there's a design doc, the charter
   or a README section, list where the code and the description disagree.
3. **Look for structural problems:**
   - Dependency cycles between modules
   - Layer violations: the core importing from delivery or infrastructure
     code
   - Hub modules with both high fan-in and high fan-out, where every change
     ripples
   - Several mechanisms for the same concern, with their locations
   - State with more than one owner or source of truth
   - Modules whose names no longer describe what they contain
4. **Rank by churn.** A structural problem in code that changes every week
   costs far more than one in code that hasn't changed in a year. Use the
   churn data from the complexity lens's audit stage if it ran.
5. **Write the design sketch** as a short description of the parts and the
   dependency rules. It becomes the "Architecture" section of a draft charter.

## Evidence

- Quote the import or call that crosses a boundary, and the rule it breaks.
- For cycles, give the chain: `a → b → c → a`, with one import line for each
  link.
- For duplicated mechanisms, list each one with its location and how many
  places use it.
- For a stretch, show the special case, or the existing extension point the
  change could have used instead.

## When to report

- **Defect**: the change violates a dependency rule or boundary that the
  charter or a design doc states, introduces a cycle, or breaks data ownership
  without a decision behind it.
- **Decision**: the change stretches the design, adds a second mechanism, or
  shows that the design needs to evolve. Options come from plan stage step 4.
- **Improvement**: placement or naming that is slightly off but harmless.

Don't report a deviation from a design the code itself doesn't follow. If most
of the code already ignores a rule, the rule is the finding: report it once, in
the audit.

## Example

```
kind: decision
lens: architecture
where: billing/invoice.py:12
claim: The billing domain now imports the web framework's Request object to
  read the user's locale.
evidence: `from web.http import Request` (billing/invoice.py:12). No other
  module under billing/ imports from web/. The charter says "Domain logic
  doesn't import from the web layer."
cost: Billing can no longer run outside a web request: the nightly invoice job
  and the tests both have to fake a Request.
options:
  1. Keep the import: fastest, and breaks the stated rule.
  2. Pass `locale` as a parameter from the web handler: a two-line change at
     the one call site, and the design holds.
  3. Add a user-context object owned by the domain, for the locale and the
     other per-user settings coming soon: more work now, and pays off only if
     more such settings arrive.
lean: 2. Nothing in the plan suggests more per-user settings.
confidence: confirmed
```
