# UX Engineering Flow

Cross-project, AI-assisted UX engineering workflow that turns any form of product context — Jira tickets, Figma files, Drive docs, screenshots, text ideas, audio explanations, or rough spoken concepts — into structured plans, React UI implementations, QA reviews, documentation updates, and pull requests.

This repo is not tied to any specific project. It provides reusable agents, skills, templates, and contracts that can be installed into any React/TypeScript repository. Project-specific paths, aliases, and tokens are configured per repo via `.agent/component-inventory.json`.

## How it works

The system starts by asking what context is available, then routes through five specialized agents and three skills to go from idea to delivery.

```mermaid
flowchart TB
    START([Start task]) --> ASK{What context<br/>do we have?}

    ASK --> S1[Structured source<br/>Jira · Figma · Drive · GitHub]
    ASK --> S2[Text idea]
    ASK --> S3[Audio explanation]
    ASK --> S4[Mixed sources]
    ASK --> S5[No context]

    S1 --> E1[Extract structured<br/>requirements]
    S2 --> E2[Turn idea<br/>into brief]
    S3 --> E3[Summarize transcript<br/>into brief]
    S4 --> E4[Merge sources +<br/>detect conflicts]
    S5 --> E5[Run discovery<br/>questions]

    E1 --> BRIEF[Context Brief]
    E2 --> BRIEF
    E3 --> BRIEF
    E4 --> BRIEF
    E5 --> BRIEF

    BRIEF --> CLASSIFY[Classify work]
    CLASSIFY --> SCAN[Component reuse scan<br/>design system → shared → feature]
    SCAN --> STRATEGY[Component strategy<br/>+ implementation plan]
    STRATEGY --> IMPL[Implement UI]
    IMPL --> QA{QA & accessibility<br/>review}
    QA -->|BLOCKED<br/>max 3 cycles| IMPL
    QA -->|APPROVE| DOCS[Update docs]
    DOCS --> DELIVER([Commit or PR])
```

A typed idea or spoken explanation is a first-class input — not "missing documentation." No Jira, Figma, or Drive is required to start.

## Why This Matters

AI coding tools can generate UI quickly, but without product context, component governance, accessibility checks, and delivery rules, they often create duplicated components, inconsistent patterns, and fragile code.

UX Engineering Flow adds the missing human-centered layer: structured context intake, reuse decisions, accessibility QA, and documentation before delivery. The result is UI that fits the design system, passes accessibility review, and arrives with a clean PR — not a prototype that needs a second pass to be production-ready.

## Documentation

| Document | What it shows |
|---|---|
| [Case study: AR analytics dashboard](docs/case-study-ar-analytics.md) | The full flow applied to a real feature — from a rough spoken idea to a delivered dashboard |
| [Worked example: filter bar](examples/filter-bar/README.md) | Step-by-step walkthrough of the pipeline, idea to PR |
| [Orchestrator spec](agents/ux-engineering-flow-agent.md) | The complete Step 0–10 pipeline, gates, and error handling |
| [Master contract](.agent/ux-engineering-flow.md) | The rules every agent must follow when operating in a repo |
| [Component decision log](docs/component-decisions.md) | Decision record template — one entry per component created |

## Quick Start

```bash
git clone https://github.com/MariaJesusHO/ai-ux-engineering.git
cd ai-ux-engineering
bash scripts/setup.sh /path/to/your-target-repo
```

Then configure `.agent/component-inventory.json` in your target repo with the project's design-system path, alias, and token prefix.

Once installed, start any task with:

```
Run UX Engineering Flow. I want to...
```

The agent asks what context you have, then takes it from there.

## Architecture

### Orchestrator

The `ux-engineering-flow-agent` owns the entire pipeline. It routes work through agents and invokes skills at each stage.

### Agents

Five specialized agents, each with a single responsibility:

| Agent | Purpose | File |
|-------|---------|------|
| 01 — Context Intake | Convert any context source into a structured Context Brief | `agents/01-context-intake.md` |
| 02 — Component Reuse | Prevent UI duplication, enforce design-system strategy | `agents/02-component-reuse.md` |
| 03 — UX/UI Implementation | Write production-ready React components | `agents/03-ux-ui-implementation.md` |
| 04 — QA & Accessibility | Review the diff for functional, visual, a11y, code, and docs quality | `agents/04-qa-accessibility.md` |
| 05 — Git Delivery | Branch, commit, push, and create PRs | `agents/05-git-delivery.md` |

### Skills

Three reusable skills that encode domain-specific judgment:

| Skill | Purpose | File |
|-------|---------|------|
| `ux-context-intake` | Route by context type, structure briefs, run discovery | `skills/ux-context-intake/SKILL.md` |
| `react-component-governance` | Search, reuse/create decisions, shared promotion rules | `skills/react-component-governance/SKILL.md` |
| `ux-engineering-qa` | Accessibility, visual, code quality, docs, and PR checklists | `skills/ux-engineering-qa/SKILL.md` |

Delivery rules (branch naming, commit format, PR creation) are handled by Agent 5 directly — no separate skill needed.

### Pipeline

```
ux-engineering-flow-agent
  |
  |-- Step 0: Ask for context
  |-- Step 1: Gather context (route by type)     --> ux-context-intake
  |-- Step 2: Classify work                       --> ux-context-intake
  |-- Step 3: Produce Context Brief               --> ux-context-intake
  |-- Step 4: Inspect repo                        --> react-component-governance
  |-- Step 5: Search existing components          --> react-component-governance
  |-- Step 6: Decide component strategy           --> react-component-governance
  |-- Step 7: Implement UI                        --> Agent 3 hard rules
  |-- Step 8: Run quality checks                  --> ux-engineering-qa
  |-- Step 9: Update docs                         --> ux-engineering-qa
  '-- Step 10: Commit or create PR                --> Agent 5 rules
```

## Key rules

### Context acquisition

- Any input is valid: Jira, Drive, Figma, GitHub, Slack, screenshot, text, audio, or no context at all.
- If only a rough idea exists, convert it into a structured brief before planning.
- If no context exists, ask five focused questions — not an interrogation.
- Never require formal documentation to start.

### Component governance

1. Search design-system primitives first (path and alias configured per project in `.agent/component-inventory.json`).
2. Search shared components next.
3. Search feature-level components.
4. New components go in the feature folder by default.
5. Promote to shared only when two or more features use it, it has no business logic, and props are generic.
6. Never hard-code design token values (spacing, color, typography, radius, elevation).
7. Shared components must be purely presentational — no API calls, no domain logic.

### Quality gates

- Pre-implementation gate must pass before any code is written.
- Accessibility: keyboard, focus, semantic HTML, labels, contrast, ARIA discipline.
- Visual: responsive, token consistency, state coverage, layout hierarchy.
- Code: no duplication, correct placement, correct imports, build and lint pass.
- Documentation: component inventory, decision log, design-system docs updated.
- QA verdict of APPROVE required before delivery. BLOCKED returns to implementation.

### Delivery

- Personal or sandbox repos: commit and push directly.
- Company or shared repos: feature branch + pull request.
- Conventional commit format: `<type>(<scope>): <description>`
- Never force push. Never commit directly to main in shared repos.

## Repository structure

```
.agent/
  ux-engineering-flow.md          # Contract for any AI agent operating in the repo
  component-inventory.json        # Machine-readable component registry and rules

.claude/
  settings.local.json             # Claude Code permissions (incl. Figma MCP tools)

.github/
  pull_request_template.md        # Standard PR template

agents/
  ux-engineering-flow-agent.md    # Orchestrator — owns the full pipeline
  01-context-intake.md            # Agent 1 — context to brief
  02-component-reuse.md           # Agent 2 — prevent UI duplication
  03-ux-ui-implementation.md      # Agent 3 — write React components
  04-qa-accessibility.md          # Agent 4 — review the diff
  05-git-delivery.md              # Agent 5 — branch, commit, PR

skills/
  ux-context-intake/SKILL.md      # Routing, structuring, discovery
  react-component-governance/SKILL.md  # Search, reuse, placement, promotion
  ux-engineering-qa/SKILL.md      # Checklists, severity, verdict

templates/
  github/
    ux-engineering-qa.yml         # CI workflow for lint + build on PRs
  repo/
    pre-implementation-gate.md    # Gate template — must pass before coding
    qa-scripts.json               # Required package.json scripts

docs/
  case-study-ar-analytics.md      # Case study — AR analytics dashboard, idea to delivery
  component-decisions.md          # Decision record for every component

scripts/
  setup.sh                        # Bash setup script — copies files into a target repo
  setup.ps1                       # PowerShell setup script (Windows)

examples/
  filter-bar/README.md            # Full worked example — idea to PR

CLAUDE.md                         # Claude Code entry point for this repo
LICENSE                           # MIT
```

## Usage

### Starting a task

```
Run UX Engineering Flow.

First, check what context is available.

Context may come from:
- Jira
- Drive
- Figma
- GitHub
- Screenshots
- Text notes
- Audio transcript
- Rough idea

If I only provide an idea, turn it into a structured brief before planning implementation.

Then produce:
1. Context brief
2. Assumptions
3. Missing information
4. Acceptance criteria
5. Component reuse strategy
6. Implementation plan
7. QA plan
8. Delivery mode: direct push or PR
```

### Examples

**From a Jira ticket:**
> "Run UX Engineering Flow. Here's the Jira ticket: PROJ-1234"

**From a rough idea:**
> "Run UX Engineering Flow. I want to add a filter bar to the product listing page. Users should filter by category, price range, and availability."

**From mixed sources:**
> "Run UX Engineering Flow. Here's the Figma: [link]. The idea is to add a featured product settings panel to the admin dashboard."

**From audio:**
> "Run UX Engineering Flow." [sends audio or pastes transcript]

**Starting from nothing:**
> "Run UX Engineering Flow. I need something for product settings but I haven't figured out the details yet."

## Figma integration

When a Figma URL is provided as context, Agent 3 automatically reads the design using the Figma MCP tools (`get_design_context`, `get_screenshot`, `get_variable_defs`, `get_code_connect_map`) before writing any code. This means:

- Layer names, auto-layout settings, and dimensions are read directly from Figma — no guessing.
- Figma variables are cross-referenced against project tokens; any unmatched variables are flagged as Missing tokens rather than hard-coded.
- If Code Connect mappings exist, the mapped code components are used automatically.

To enable this, ensure the Figma MCP server is configured in your Claude Code setup. The required permissions are already included in `.claude/settings.local.json`.

## Installing into a target repo

### 1. Run the setup script

```bash
# Bash (macOS / Linux / Git Bash)
bash scripts/setup.sh /path/to/your-repo

# PowerShell (Windows)
pwsh scripts/setup.ps1 -TargetRepo C:\path\to\your-repo
```

The script copies all required files and optionally walks you through configuring `component-inventory.json`.

### 1b. Manual install (alternative to the script)

Copy the following into your project:

| Source | Destination | Purpose |
|--------|-------------|---------|
| `.agent/ux-engineering-flow.md` | `.agent/ux-engineering-flow.md` | Agent contract |
| `.agent/component-inventory.json` | `.agent/component-inventory.json` | Component registry |
| `.github/pull_request_template.md` | `.github/pull_request_template.md` | PR template |
| `templates/github/ux-engineering-qa.yml` | `.github/workflows/ux-engineering-qa.yml` | CI workflow |
| `docs/component-decisions.md` | `docs/component-decisions.md` | Decision record |

### 2. Configure component-inventory.json

Update `.agent/component-inventory.json` with your project's paths and aliases:

```json
{
  "designSystem": {
    "path": "packages/ui/src/components",
    "alias": "@your-org/ui",
    "cssImportPattern": "@your-org/ui/components/{Component}/{Component}.css",
    "tokenPrefix": "--your-prefix-",
    "components": ["Button", "Input", "Modal"]
  },
  "shared": {
    "path": "src/shared/components",
    "components": []
  },
  "features": {
    "path": "src/features/*/components"
  }
}
```

If your project has no design-system package, leave `designSystem.path` and `designSystem.alias` empty — the agents will skip that tier and search shared and feature components only.

### 3. Verify package.json scripts

Ensure your `package.json` includes lint and build scripts (the agents use these as required gates):

```json
{
  "scripts": {
    "lint": "eslint .",
    "build": "tsc -b && vite build",
    "qa": "npm run lint && npm run build"
  }
}
```

### Example configurations

**e-commerce-sandbox:**
```json
{
  "designSystem": {
    "path": "packages/ui/src/components",
    "alias": "@acme/ui",
    "cssImportPattern": "@acme/ui/components/{Component}/{Component}.css",
    "tokenPrefix": "--acme-"
  },
  "shared": { "path": "src/shared/components" },
  "features": { "path": "src/surfaces/*/pages/*/components" }
}
```

**A project with no design system:**
```json
{
  "designSystem": { "path": "", "alias": "" },
  "shared": { "path": "src/components/shared" },
  "features": { "path": "src/pages/*/components" }
}
```

**A monorepo with a custom package:**
```json
{
  "designSystem": {
    "path": "packages/design-system/src",
    "alias": "@acme/ds"
  },
  "shared": { "path": "apps/web/src/shared/components" },
  "features": { "path": "apps/web/src/features/*/components" }
}
```

## License

[MIT](LICENSE) © Maria-Jesus Huaccha. Use it, adapt it, build on it — just keep the copyright notice.
