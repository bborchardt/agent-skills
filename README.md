# agent-skills

Skills for coding agents. Each skill is a folder with a `SKILL.md`, in the
[Agent Skills](https://agentskills.io) format, packaged as a Claude Code
plugin.

| Plugin | Skill | Does |
|---|---|---|
| [quality-review](plugins/quality-review/skills/quality-review/README.md) | `/quality-review` | Advisory review through quality lenses the bug and security reviews don't cover: complexity, architecture, human interfaces, tests, performance, documentation, operability |

## Install in Claude Code

```
/plugin marketplace add bborchardt/agent-skills
/plugin install quality-review@bborchardt-skills
```

Plugin skills are namespaced, so the command is
`/quality-review:quality-review`. To get `/quality-review` instead, clone
the repository and link the skill folder:

```
git clone https://github.com/bborchardt/agent-skills
ln -s "$PWD/agent-skills/plugins/quality-review/skills/quality-review" ~/.claude/skills/quality-review
```

Use one or the other, not both.

## Other agents

The skill folders follow the Agent Skills format, so other agents that
support it can load them. `quality-review` relies on Claude Code for its
companion reviews (`/code-review`, `/security-review`) and for running
lenses in subagents, so elsewhere it covers only the lenses, and that
hasn't been tried.

## Layout

```
.claude-plugin/marketplace.json     the catalog of plugins
plugins/<plugin>/
  .claude-plugin/plugin.json        the plugin's manifest
  skills/<skill>/SKILL.md           the skill
```
