# Skills

Agent skills, packaged as Claude Code plugins. `.claude-plugin/marketplace.json`
lists the plugins. Each lives in `plugins/<plugin>/`, with its manifest in
`.claude-plugin/plugin.json` and its skills in `skills/<skill>/SKILL.md`.
A new skill gets its own plugin, added to the marketplace, unless it belongs
with an existing one. Plugins have no `version` field, so every pushed
commit counts as an update. Don't add one: installed copies would then
update only when it's raised.

For development, link a skill folder into `~/.claude/skills/`, e.g.
`ln -s "$PWD/plugins/quality-review/skills/quality-review" ~/.claude/skills/quality-review`,
and don't install the same plugin too.

## Principles for changing these skills

These apply to every skill here. Keep each skill's own files consistent with
them.

- **Stack-agnostic.** Nothing may assume a language, framework or project
  type. Every project has human-facing surfaces, even without a UI: an API,
  a CLI, config, error messages.
- **Advisory.** Reviews present trade-offs, costs and options, and the user
  decides. They don't edit, fix, commit or post, except files the user
  explicitly asks for.
- **High signal-to-noise.** A review that reports questionable findings gets
  ignored. Check thoroughly, report only what fails a check, and say how much
  was checked instead of listing what passed. When unsure between two kinds,
  pick the milder one.
- **Fix a gap in the part that owns it.** When a review misses something,
  improve the lens or step whose job it is. Don't raise another tool's effort
  level to compensate: `/code-review` stays at `medium` inside
  `quality-review`, because higher levels add churn (questionable findings,
  edge cases not worth their complexity).
- **Understand what you reuse.** Before relying on a built-in skill or a
  plugin, find out exactly what it does and doesn't cover, and its
  side effects (questions it asks, files it writes, flags that post or fix).
- **Carry themes across stages.** A concern raised when planning is checked
  again in the change and the audit, so each lens file covers all three
  stages.
- **Encode behavior in the skill files**, not in an assistant's memory, so it
  works the same on every machine.

## Testing

There are no automated tests. Try a change by running the skill on a real
project in a fresh session, so the edited `SKILL.md` is loaded, and compare
the report with an earlier run.
