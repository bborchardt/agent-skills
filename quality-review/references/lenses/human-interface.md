# Lens: Human interface

Asks whether the parts of the system that people touch are intuitive,
consistent and easy to use, whatever form they take: a screen, a command line,
an API or an error message.

Every project has a human interface, even one with no UI. A library's
function names, a CLI's flags, an HTTP API's error responses and a config
file's keys are all read and used by people. They share the same goals: do the
expected thing, look like their neighbors, say what's happening, and help
recover from mistakes.

## Surfaces

Start by listing which surfaces the change touches. If it touches none, skip
the lens and say so in the report.

- **Visual UI**: screens, components, dialogs, notifications
- **CLI**: commands, flags, arguments, prompts, output, exit codes
- **Network API**: endpoints, request and response shapes, status codes, error
  bodies
- **Library API**: exported names, signatures, types, defaults
- **Configuration**: config files, keys, environment variables, defaults
- **Messages**: errors, warnings, log lines a person is expected to read
- **Generated output**: reports, files, formats other tools or people consume

## Out of scope

- Whether the interface is implemented correctly (`/code-review`).
- Whether it's secure (`/security-review`).
- Prose documentation (the documentation lens). This lens covers what the
  interface communicates by itself: names, help text, messages, labels.

## Charter inputs

- **Purpose and users**: who uses each surface and how expert they are. An
  internal admin tool and a public SDK get held to different standards.
- **Human interfaces**: the conventions each surface follows, such as a design
  system, an API style guide or CLI flag naming.

Where the charter doesn't cover these sections, the project's own existing interfaces are the standard. If
there are none, use the platform's common conventions: POSIX CLI conventions,
the HTTP API style the project already uses, the UI framework's components.

## Principles

These apply to every surface.

1. **Consistency.** It looks and behaves like its neighbors. The same concept
   has the same name everywhere, and the same action uses the same control or
   verb. Inconsistency costs effort every time someone uses the interface.
2. **Least surprise.** Defaults are safe and common, names mean what they say,
   and nothing happens that the user didn't ask for.
3. **Visible state.** The user can tell what's happening: progress, success,
   failure, what changed.
4. **Errors that help.** A message says what went wrong, why, and what to do
   next, in the user's terms and not the implementation's. Problems are caught
   early, before work is lost.
5. **Small surface.** Each option, field or control earns its place. Show the
   common path first and keep the rest one step away.
6. **Safety.** Destructive or irreversible actions are clearly marked, ask for
   confirmation or can be undone, and don't sit next to routine actions.
7. **Self-explanatory.** If it needs a paragraph to explain, the design is
   usually the problem. Good names and structure do most of the explaining.

## Per-surface checks

**Visual UI**
- Text contrast meets WCAG AA (4.5:1 for body text, 3:1 for large text and UI
  controls). Color is never the only signal.
- Text stays readable at small sizes and when zoomed to 200%. The layout holds
  up with long labels and translated strings.
- Keyboard: everything can be reached, focus is visible, and tab order is
  logical. Controls have accessible names.
- Loading, empty and error states exist and look intended.
- It uses the project's existing components, spacing and type scale instead of
  one-off styles.
- Copy is short and specific. Labels name actions ("Save draft", not "OK").
- It looks finished: aligned, balanced, no orphaned or clashing elements.

**CLI**
- Flag and command names follow the existing pattern (long and short forms,
  verb-noun order, singular vs. plural).
- `--help` describes new flags, with an example for anything not obvious.
- Results go to stdout and diagnostics to stderr. Exit codes distinguish
  success, usage errors and failures.
- Output can be parsed by scripts where that matters (`--json` or a stable
  format). Color respects `NO_COLOR` and non-TTY output.
- Destructive commands confirm or offer `--dry-run`. Re-running is safe where
  possible.

**Network and library APIs**
- Names, casing and resource shapes match the existing API. The same concept
  has the same field name across endpoints and types.
- Errors have one consistent shape, with a machine-readable code and a
  human-readable message.
- It's hard to misuse: required inputs are required, invalid states can't be
  represented, defaults are safe.
- Lists are paginated, writes are idempotent where retries are likely, and
  timeouts are explicit.
- Compatibility: does it remove, rename or change the meaning of anything
  existing callers rely on?

**Configuration**
- Key names match the existing scheme. Defaults work for most users without
  edits.
- Invalid values fail at startup with a message that names the key, the bad
  value and what's allowed.

**Messages**
- They're actionable and in the user's terms. Internal details (stack traces,
  internal IDs) only appear in debug output.
- Wording and tone match the project's other messages.

## Plan stage

1. **Who uses the surface, for what task?** Name the user and the task, e.g.
   "an operator rotating credentials during an incident".
2. **Sketch the interface before the implementation**: example invocations,
   request and response pairs, a rough screen, the error a user sees when
   something goes wrong. Most interface problems show up in the sketch.
3. **What does it mirror?** Name the existing commands, endpoints or screens it
   should look like, and check that the sketch matches them.
4. **What would a first-time user get wrong?** Design the error for that case.

## Change stage

1. List the surfaces the diff touches.
2. Find the nearest existing equivalent of each change (a sibling command, an
   endpoint, a component, an error message) and compare.
3. Apply the principles and the per-surface checks.
4. Check every reference the new user-facing text makes: each flag, command,
   setting, URL or doc link named in help output, error messages and UI copy
   exists and does what the text says. Run each new usage example if it's
   safe to.
5. If there was a plan, compare the built interface with the sketch.

## Audit stage

Reviewing a whole repository suits this lens well, because consistency means
comparing siblings, and an audit sees all of them.

1. **List every surface.** Find all CLI commands, routes, exported modules,
   screens, config keys and user-facing message sites. Grep for the
   framework's registration patterns: argument parsers, route decorators,
   router files, exports, config schemas. This list also becomes the
   "Human interfaces" section of a draft charter.
2. **Infer the conventions.** For each kind of surface, find the pattern most
   instances follow: flag naming, field casing, error shape, component usage,
   message tone. Treat the majority pattern as the convention unless the
   charter names a different one.
3. **List the outliers.** For each convention, list the instances that differ.
   Report one finding per convention, with its outliers, not one per outlier.
   A table of conventions and their outliers is often the most useful output.
4. **Walk the main tasks as a new user.** Take the two or three most important
   tasks from the README or charter (install, first run, the main workflow,
   recovering from the most likely mistake) and do them, using the methods in
   Evidence. Note every point where you had to read code or guess.
5. **Check the names broadly and the paths in depth.** Grepping every name is
   cheap. Exercising every path isn't, so exercise the main tasks and sample
   the rest. Say which were sampled.

Rank findings by how many users hit them and how often. An inconsistency in the
most-used command matters more than one in a rarely used admin endpoint.

## Evidence

Use the interface instead of only reading the code:

- **CLI**: run `--help` and the new commands, including with bad input. Quote
  the output.
- **API**: call new or changed endpoints with valid and invalid requests. Quote
  the responses.
- **Visual UI**: launch the app (the `run` skill, browser tools), screenshot the
  new or changed screens in their normal, empty and error states, and compute
  contrast for the colors used. Run an accessibility checker such as axe or
  Lighthouse if the project has one.
- **Consistency**: grep for the sibling commands, fields or components and
  quote both sides of the mismatch.

If running something isn't possible, say what wasn't exercised and mark the
findings `plausible`.

## When to report

- **Defect**: an unintended breaking change to a public interface; a contrast
  failure or a control that can't be reached by keyboard; an error message
  that's wrong or misleading; a mismatch with a convention the charter names.
- **Decision**: a deliberate break with a convention, or with compatibility,
  that has real benefits and real costs; a surface growing (new options,
  fields, screens) where a smaller design might do.
- **Improvement**: clearer wording, a better default, a missing example in
  `--help`.

Don't report personal taste where the project already has a working
convention. The project's convention wins unless it causes a concrete problem.

## Example

```
kind: defect
lens: human-interface
where: cli/export.py:41 (--out-file flag)
claim: The new flag is `--out-file`. Every other command uses `--output` / `-o`.
evidence: `grep -rn "add_argument(\"--output\"" cli/` matches 6 commands, and
  none use `--out-file`.
cost: Users who know the other commands type `-o`, get "unrecognized argument",
  and have to read help for a convention that only exists here.
lean: Rename to `--output` / `-o`.
confidence: confirmed
```
