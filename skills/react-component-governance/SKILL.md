# Skill: react-component-governance

## Description

Enforce component reuse, placement, and design-system alignment before any component code is written. This is the most critical skill in the workflow — it prevents UI duplication, enforces the shared-promotion rule, and ensures tokens are used consistently.

This skill works across any project. Component paths are configured per project in `.agent/component-inventory.json`:
- Design-system primitives → `designSystem.path` (e.g. `packages/ui/src/components/`)
- Shared components → `shared.path` (e.g. `src/shared/components/`)
- Feature-specific components → `features.path` (e.g. `src/features/*/components/`)

**First step:** Read `.agent/component-inventory.json` to resolve paths and aliases for the current project.

## When to use

- Before creating any new React component.
- Before modifying an existing component's scope or location.
- When reviewing a PR that introduces UI components.
- When deciding whether to promote a feature component to shared.

## Rules

These are hard automation rules, not guidelines. Every rule must be enforced on every component decision.

### Rule 1 — Search before creating

Before creating any component, search in this exact order:

1. **Search existing feature components** in the current feature's component folder (path from `component-inventory.json`).
2. **Search shared components** in the shared path from `component-inventory.json`.
3. **Search design-system primitives** in the design-system path from `component-inventory.json` and check what the design-system alias exports.
4. **Read component inventory docs** — check `docs/components.md` and `docs/local-design-system.md`.
5. **Decide: reuse or create.**
   - If an existing component covers 80%+ of the need → reuse it, extend via props if necessary.
   - If no existing component fits → create a new one, placed in the feature folder by default.

Search commands:

```bash
# Read paths from .agent/component-inventory.json first

# Step 1: feature components
glob "<features.path>/**/*.tsx"

# Step 2: shared components
glob "<shared.path>/**/*.tsx"

# Step 3: design-system primitives
glob "<designSystem.path>/**/*.tsx"
grep "<ComponentName>" --type tsx

# Step 4: docs
read docs/components.md
read docs/local-design-system.md
```

If any location does not exist in the target repo, skip it and note the absence.

### Rule 2 — Feature-first placement

New components go in the feature folder by default:

```
<features.path>/<ComponentName>.tsx
```

Never place a new component in the shared directory on first creation. It earns shared status through real reuse, not speculation.

### Rule 3 — Shared promotion only after second real use

A component may be promoted to the shared directory **only when all three conditions are met**:

- [ ] **Two or more features** actively import and use it (not "might use it").
- [ ] **No feature-specific business logic** exists in the component.
- [ ] **Props are generic enough** to serve all consumers without feature flags or conditional branches.

If any condition fails, the component stays in its feature folder. This is non-negotiable.

When promoting:
1. Move the file to the shared components directory.
2. Update all import paths in consuming features.
3. Update `docs/components.md`.
4. Add an entry to `docs/decision-log.md` explaining the promotion.

### Rule 4 — No business logic in shared components

Components in the shared and design-system directories must be purely presentational:

| Allowed | Not allowed |
|---|---|
| Props for data and callbacks | Direct API calls |
| Controlled state (value + onChange) | Global store access |
| Conditional rendering based on props | Feature-specific conditionals |
| Design-token usage | Domain-specific validation rules |

If a requirement mixes UI and business logic, split into:
- A presentational component (shared-eligible).
- A feature-local container that handles logic and passes props to the presentational component.

### Rule 5 — Use tokens for all visual values

Every visual property must come from design tokens:

| Property | Source |
|---|---|
| Color | `tokens.color.*` |
| Spacing | `tokens.spacing.*` |
| Typography | `tokens.font.*`, `tokens.fontSize.*`, `tokens.lineHeight.*` |
| Border radius | `tokens.radius.*` |
| Elevation / shadow | `tokens.elevation.*` |

```tsx
// CORRECT
<Box padding={tokens.spacing.md} color={tokens.color.text.primary} borderRadius={tokens.radius.sm} />

// WRONG
<Box padding="16px" color="#1a1a1a" borderRadius="4px" />
```

If a required token does not exist:
1. Flag it as a missing token.
2. Propose a token name and value following existing conventions.
3. Use a placeholder with `// TODO: replace with token` — never hard-code the value permanently.

### Rule 6 — Import from the design-system alias first

```tsx
// CORRECT — use the alias from component-inventory.json
import { Button, Input, Card } from '<designSystem.alias>';

// CORRECT — project shared component (not in the design-system package)
import { FeatureCard } from '<shared.path>/FeatureCard';

// WRONG — bypassing the alias with a relative path into the package source
import { Button } from '../../packages/ui/src/components/Button';
```

### Rule 7 — Update docs on every component change

| Event | Documentation action |
|---|---|
| Component created | Add to `docs/components.md` with name, location, purpose, props summary |
| Component reused in new context | Update usage notes in `docs/components.md` |
| Component promoted to shared | Update location in `docs/components.md`, add decision to `docs/decision-log.md` |
| Component modified (props, behavior) | Update `docs/components.md` entry |
| Component removed | Remove from `docs/components.md`, add removal rationale to `docs/decision-log.md` |

## Steps

When this skill is invoked, execute in order:

### Step 1 — Identify required components

From the Context Brief, list every UI element that needs a component.

### Step 2 — Search existing components

For each required component, run the search sequence (Rule 1). Record findings.

### Step 3 — Decide reuse vs create

For each required component:
- **Reuse** — name the existing component, its location, and any prop additions needed.
- **Create** — name the new component, its purpose, its target location (feature folder), and why nothing existing fits.

### Step 4 — Check promotion candidates

Scan for feature components that are now imported by 2+ features. For each, evaluate the three promotion conditions (Rule 3).

### Step 5 — Detect near-duplicates

Search for components with similar names or overlapping purpose across the codebase. Flag pairs for potential merge.

### Step 6 — Generate report

## Output — Component Governance Report

```markdown
# Component Governance Report

## Components required
<!-- From the Context Brief — what UI elements are needed. -->

## Search results
<!-- For each required component:
  | Component need | Feature folder | Shared | Design system | Docs | Verdict |
  |---|---|---|---|---|---|
-->

## Components to reuse
<!-- For each: name, location, how it maps to the requirement, prop changes if any. -->

## Components to create
<!-- For each: name, purpose, target location, why no existing component fits. -->

## Shared promotion evaluation
<!-- For each candidate:
  - Component: name and current location
  - [ ] Used by 2+ features (list them)
  - [ ] No feature-specific business logic
  - [ ] Props are generic
  - Verdict: PROMOTE / DO NOT PROMOTE
-->

## Near-duplicates detected
<!-- Pairs with overlap description and recommended action. -->

## Token compliance
<!-- Any hard-coded values found in related components. Any missing tokens needed. -->

## Documentation updates needed
<!-- What needs to be added/updated in docs/components.md and docs/decision-log.md. -->
```
