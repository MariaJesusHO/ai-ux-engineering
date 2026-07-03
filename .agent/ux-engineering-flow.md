# UX Engineering Flow Contract

This file is the local contract for any AI coding agent operating in this repository. All rules below are mandatory — not suggestions. Read this file before starting any implementation work.

---

## Context acquisition

At the beginning of every task, determine the available context source.

Valid context sources:
- Jira ticket
- Drive document
- Figma file
- GitHub issue or PR
- Slack thread or notes
- Screenshot or image
- Typed notes
- Audio transcript
- Rough spoken idea
- No formal context

**If formal context exists** (Jira, Drive, Figma, GitHub), read it and extract requirements.

**If only rough text or audio exists**, convert it into:
- Problem statement
- User goal
- Assumed user flow
- Acceptance criteria
- Risks
- Missing information
- Implementation hypothesis

**If no formal context exists**, ask only the minimum questions needed to start:
1. Who is the user?
2. What problem are we solving?
3. What should change in the interface?
4. What is the expected outcome?
5. Is there a deadline or priority?

### Critical rule

A typed idea, spoken explanation, or rough concept is a **first-class input** — not "missing documentation."

```
No Jira / Figma / Drive ≠ blocked
No Jira / Figma / Drive = generate structured brief from idea
```

Only ask questions if the idea is too vague to produce a problem statement and user flow. Never require Jira, Figma, or Drive to start.

---

## Agent start prompt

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

---

## Required context brief

Regardless of source type, the intake must produce this before anything else:

```markdown
# Context Brief

## Source type
Jira / Drive / Figma / GitHub / text idea / audio / mixed / no formal context

## Raw idea summary

## Product problem

## Target user

## User goal

## Proposed UX flow

## Functional requirements

## UI requirements

## Business rules

## Acceptance criteria

## Assumptions

## Missing information

## Confidence level
High / Medium / Low

## Recommended next step
```

---

## Required pre-implementation gate

After the context brief, produce a **Pre-Implementation Gate** (see `templates/repo/pre-implementation-gate.md`) before writing any code. Every section must be filled. If any section is "No" or empty, implementation is blocked.

The gate must include:

- **Context understood** — Yes/No. If No, list what is missing and who can answer.
- **Acceptance criteria** — testable checklist of conditions that define "done."
- **Existing components found** — search results from the design-system package, shared components, and feature folders (paths defined in `.agent/component-inventory.json`).
- **Reuse decision** — for each existing component: reuse, extend, or not suitable.
- **New components** — name, purpose, target location, and why nothing existing fits.
- **File plan** — every file to create, modify, or delete, with target paths.
- **QA plan** — which checks apply (accessibility, visual, code quality, docs).
- **Risks** — anything that could block or complicate implementation.

Do not skip this step. Do not start coding without a completed gate.

---

## Skills

```
ux-engineering-flow-agent
  ├── ux-context-intake             ← routing, structuring, discovery
  ├── react-component-governance    ← search, reuse vs create, promotion
  └── ux-engineering-qa             ← checklist evaluation, severity, verdict
```

Delivery rules (branch naming, commit format, PR creation) are handled by Agent 5 directly — no separate skill needed.

---

## Project configuration

All project-specific paths and aliases are defined in `.agent/component-inventory.json`. Agents read this file to know where design-system components, shared components, and feature components live in the target project.

Before starting work in any repo, verify that `component-inventory.json` is configured with:
- `designSystem.path` — where design-system primitives live
- `designSystem.alias` — the import alias (e.g. `@acme/ui`, `@acme/ds`, `@mylib/components`)
- `shared.path` — where shared components live
- `features.path` — glob pattern for feature component folders

---

## Component rules

These rules are non-negotiable. Follow them in order.

1. **Reuse design-system primitives first.** Check if the project's design-system package already provides the component. Import using the alias defined in `component-inventory.json`, not from relative paths into the package source.

2. **Reuse shared components when available.** If the design-system package does not have the component, check the shared components directory next.

3. **Create feature components inside the feature folder.** New components default to the feature's component directory. Never place a new component in shared on first creation.

4. **Promote to shared only after two real feature use cases.** A component moves to the shared directory only when:
   - Two or more features actively import it.
   - It contains no feature-specific business logic.
   - Its props are generic enough for all consumers.
   
   Do not promote preemptively.

5. **Never hard-code tokenized values.** All spacing, color, typography, border-radius, and elevation must come from the project's design tokens. If a token is missing, flag it — do not use a literal value.

6. **Keep shared components free of business logic.** Components in the shared and design-system directories must be purely presentational. No API calls, no domain stores, no feature-specific conditionals. If you need business logic, wrap the shared component in a feature-local container.

---

## Import rules

```tsx
// Design-system primitives — use the alias from component-inventory.json
import { Button, Input, Card } from '<designSystem.alias>';

// Shared components
import { FeatureCard } from '<shared.path>/FeatureCard';

// CSS — always explicit
import '<designSystem.alias>/components/Button/Button.css';
import './MyComponent.css';
```

- Import UI primitives using the project's design-system alias, not from relative paths into the package source.
- Import CSS explicitly in the file that uses it. No implicit side-effect CSS.
- Read `.agent/component-inventory.json` to determine the correct paths and aliases for the current project.

---

## Required checks

Run these before committing. Both must pass with zero new errors.

```bash
npm run lint
npm run build
```

If either fails, fix the issue. Do not bypass with `--no-verify` or `@ts-ignore`.

---

## Required docs updates

Update these files when the corresponding change occurs:

| File | Update when |
|---|---|
| `docs/components.md` | A component is created, modified, promoted, or removed. |
| `docs/local-design-system.md` | A new token is added or a design pattern is established. |
| `docs/decision-log.md` | A UX trade-off, architectural decision, or component promotion is made. |
| `docs/component-decisions.md` | A component is created, promoted, or intentionally not reused. |

If a file does not exist yet in the target project, create it when the first relevant change occurs.

---

## Commit format

Use conventional commits:

```
<type>(<scope>): <description>
```

Types: `feat`, `fix`, `refactor`, `style`, `docs`, `test`, `chore`

---

## Delivery mode

| Repo type | Action |
|---|---|
| Personal or sandbox | Commit and push directly. |
| Company or shared | Create a feature branch and open a PR. |

Never force push. Never commit directly to `main` in shared repos.
