# UX Engineering Flow — Claude Code Configuration

This repo provides a reusable AI-assisted UX engineering workflow. When working in this repo or any repo that has installed these files, read this document first.

## Skills

Three skills are available as slash commands. Read the corresponding SKILL.md before running any step that uses them.

| Command | File | When to use |
|---|---|---|
| `/ux-context-intake` | `skills/ux-context-intake/SKILL.md` | Steps 0–3 of the pipeline (context → brief) |
| `/react-component-governance` | `skills/react-component-governance/SKILL.md` | Steps 4–6 (component search, reuse, placement) |
| `/ux-engineering-qa` | `skills/ux-engineering-qa/SKILL.md` | Steps 8–9 (QA review and docs checks) |

To run the full pipeline: read `agents/ux-engineering-flow-agent.md` and follow the Step 0–10 sequence.

## Setup check

Before starting any task, verify `.agent/component-inventory.json` is configured:

```bash
node -e "const c = require('./.agent/component-inventory.json'); const blank = !c.designSystem.alias && !c.designSystem.path; console.log(blank ? 'WARNING: component-inventory.json not configured — run scripts/setup.sh or fill in .agent/component-inventory.json manually' : 'OK: component-inventory.json is configured');"
```

If unconfigured, all component paths and aliases will be missing and Agents 2 and 3 will not function correctly.

## Figma integration

When a Figma URL appears in the Context Brief, Agent 3 must call the Figma MCP tools before writing code. See `agents/03-ux-ui-implementation.md` → Figma design reading section.

Required MCP permissions are in `.claude/settings.local.json`.

## Key files

```
.agent/ux-engineering-flow.md         Master contract — rules all agents must follow
.agent/component-inventory.json       Per-project paths, aliases, token prefix (configure per repo)
agents/ux-engineering-flow-agent.md  Orchestrator — 10-step pipeline
agents/01-context-intake.md          Agent 1
agents/02-component-reuse.md         Agent 2
agents/03-ux-ui-implementation.md    Agent 3
agents/04-qa-accessibility.md        Agent 4
agents/05-git-delivery.md            Agent 5
skills/ux-context-intake/SKILL.md    Skill 1
skills/react-component-governance/SKILL.md  Skill 2
skills/ux-engineering-qa/SKILL.md    Skill 3
docs/component-decisions.md          Decision log — add an entry for every component created
```

## Installing into a target repo

Run the setup script:

```bash
bash scripts/setup.sh /path/to/target-repo
# or on Windows:
pwsh scripts/setup.ps1 -TargetRepo C:\path\to\target-repo
```

Then configure `.agent/component-inventory.json` in the target repo with the project's design-system path, alias, and token prefix.
