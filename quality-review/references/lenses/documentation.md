# Lens: Documentation and comments

Asks whether the docs help their intended reader understand or do what they
came for, and whether code comments explain only what the code can't.

Good documentation tells the reader what the project is and why it exists
before it explains how to use it. It is written for one reader at a time,
describes the project as it is now, and leaves out what that reader doesn't
need. Comments follow the same rules on a smaller scale: short, accurate, and
only where the code alone would leave a careful reader guessing.

## Principles for documentation

1. **One audience per document.** Know who is reading (a new user, an API
   consumer, an operator, a contributor) and what they already know. Say it
   when it isn't obvious.
2. **Ground the reader first.** A README opens with what the project is, what
   problem it solves and who it's for. Installation and usage come after.
3. **One job per document.** Diátaxis separates four kinds of documentation:
   *tutorials* teach by doing, *how-to guides* solve a specific task,
   *reference* describes precisely, and *explanation* gives the why and the
   background. A page that mixes them serves none of its readers well.
4. **Present state only.** Describe how things are, not how they came to be.
   "Previously", "we changed", "no longer" and "new in v2" belong in the
   changelog and the commit history. In the docs they go stale and make the
   reader work out which statements still apply.
5. **Only the detail the reader needs.** Cut implementation detail from user
   docs, rare edge cases from tutorials, and anything the reader can't act on.
   Link to the depth instead of including it.
6. **A consistent voice.** Keep the same person ("you"), tense, tone and
   terminology across the docs. Use the same names as the code and the UI, so
   readers can match the docs to what they see.
7. **Accurate and runnable.** Commands, examples and links work as written
   against the current version.

## Principles for comments

- **Explain why, not what.** A comment earns its place by giving the reason,
  a constraint, a non-obvious consequence or a warning. A comment that
  restates the code is noise.
- **Short.** One or two lines. If it needs a paragraph, the code may need
  restructuring, or the explanation belongs in a doc.
- **Accurate.** It describes the code as it is. A stale comment is worse than
  none, because readers trust it.
- **No history.** "Changed this to fix the bug in #312" belongs in the commit
  message. The comment says what holds now, e.g. "must run before the cache
  warms".
- **No commented-out code.** Version control keeps it.
- **TODOs say who or where**: a linked issue or an owner, not a bare "TODO:
  fix".
- **Docstrings on public API describe the contract**: what it takes, returns
  and raises, and the preconditions. Not how it's implemented.

## Out of scope

- Text built into the interface itself: help output, error messages, UI
  labels. That's the human interface lens.
- Whether the documented design is a good one (architecture).

## Charter inputs

- **Documentation**: the audiences and voice for each kind of doc.
- **Purpose and users**: who the docs are for and what the project is.

Where the charter doesn't cover these sections, infer the audiences from the docs that exist, and treat the
voice most of the docs use as the standard.

## Plan stage

1. **Which readers does the change affect?** Users, API consumers, operators,
   contributors.
2. **What do they need to learn, and where?** Name the doc and its kind:
   tutorial, how-to, reference or explanation.
3. **Does the change add a concept that takes a lot of explaining?** If the
   docs need several paragraphs to explain it, that is a complexity or
   interface signal. Pass it to those lenses.

## Change stage

1. **Docs follow behavior.** For each user-visible change, check that the docs
   describing it changed too: README, reference, guides, examples. Grep the
   docs for the old names, flags and behavior.
2. **Check every claim the diff makes about the code.** List each factual
   statement that added or changed doc and comment lines make about the
   code: what it does, when, under which settings, what it writes, sends or
   reads, and its defaults and limits. Write the list down first, one line
   per claim with its `file:line`, going through the changed lines in
   order, so none is skipped by accident. Then check each one against the
   code, not a sample, and mark it. A list a lot shorter than the changed
   lines suggest means claims were missed: go through them again. A claim that holds only under a condition the text leaves out
   ("payouts wait", but only when a variable is set) is false as written.
   - Check `REVIEW.md` first, then the README, then the other docs, then
     comments. Later reviews take the charter as fact, so a false statement
     there misleads them.
   - If there are more than about 30 claims, check all of `REVIEW.md`'s and
     the README's, then as many of the rest as you can. Name the ones you
     skipped under "Not reviewed".
   - Report only claims that are false or misleading as written. Don't report
     claims that hold, or wording that could be tighter but leads the reader
     to the same understanding. A claim you can't check, such as one about a
     live system, goes under "Not reviewed", not into a finding.
   - In the summary, say how many claims you checked, e.g. "checked 23 claims;
     2 are wrong".
3. **New or changed docs** meet the principles above. Pay most attention to
   grounding, the present-state rule and needless detail.
4. **New comments**: is each one needed, short and accurate? Does any of them
   tell history?
5. **Stale comments near the change.** When code changes, the comments just
   above or inside it often go stale. Read the comments in each touched
   function and check that they still match.

## Audit stage

1. **Make an inventory** of the docs: each document, its audience and its
   kind. Note documents that mix kinds, and audiences with no docs.
2. **Test the README's grounding.** From the first screen alone, can a newcomer
   say what the project is, what problem it solves and whether it's for them?
3. **Run the quickstart**, if it can run safely on local state. Note every step
   that fails or needs knowledge the doc doesn't give.
4. **Find stale references.** Collect the commands, flags, functions, config
   keys and file paths the docs mention, and check that each still exists.
5. **Find history.** Grep the docs and comments for "previously", "used to",
   "no longer", "now ", "new in", "we changed", "legacy" and "deprecated". Read
   each match in context, because some are legitimate.
6. **Check terminology.** List terms used for the same concept across the docs
   and code (e.g. "workspace", "project", "space") and the places each appears.
7. **Sample the comments** in the most-changed files. Count commented-out code
   and TODOs with no issue, and check a sample of comments against their code.

## Evidence

- Quote the passage or comment, and the code or output it disagrees with.
- For stale references, give the reference and the search showing it no longer
  exists.
- For grounding and audience findings, quote the opening lines and say what
  the reader still doesn't know after reading them.

## When to report

- **Defect**: docs or comments that are wrong (a flag that no longer exists, a
  comment contradicting the code, a quickstart step that fails), or a
  user-visible change with no matching doc update.
- **Decision**: restructuring docs, choosing which audiences to serve, or
  removing a large body of outdated docs.
- **Improvement**: tightening wording, moving history into the changelog,
  removing a comment that restates code, aligning terminology.

Don't report taste where the project already has a consistent voice, or ask for
docs on internal code that is clear from its names.

## Example

```
kind: defect
lens: documentation
where: README.md:1-14
claim: The README opens with installation steps and never says what the
  project is or who it's for.
evidence: The first heading is "## Install", followed by `pip install` and a
  config example. The only description is the repo tagline "tools for the
  pipeline". The word "pipeline" isn't explained anywhere in the docs.
cost: New readers have to infer the project's purpose from the code or the
  config example before they can tell whether it's what they're looking for.
lean: Open with two or three sentences: what it does (for example, "Validates
  and loads partner CSV exports into the warehouse"), who runs it, and why it
  exists. Then the install steps.
confidence: confirmed
```
