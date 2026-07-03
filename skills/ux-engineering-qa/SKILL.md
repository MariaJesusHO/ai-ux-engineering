# Skill: ux-engineering-qa

## Description

Run a comprehensive QA review on implementation work before commit or PR. Covers accessibility, visual quality, code quality, documentation completeness, and PR readiness. Produces a structured report with a clear pass/fail verdict.

## When to use

- After implementing a UX/UI feature, before committing.
- Before creating a pull request.
- When reviewing someone else's UI-related diff.
- On demand for accessibility or visual audits.

## Checklists

### Accessibility checklist

| # | Check | How to verify |
|---|---|---|
| A1 | Keyboard navigation | Every interactive element reachable via Tab. Activate with Enter/Space. Dismiss with Escape. Navigate composite widgets with arrow keys. |
| A2 | Focus visibility | Focused elements have a visible outline or ring. Focus order follows visual order. No focus traps (except intentional modals). |
| A3 | Semantic HTML | `<button>` for actions, `<a>` for navigation, landmark elements (`<nav>`, `<main>`, `<section>`, `<header>`, `<footer>`). No `<div onClick>` for interactive elements. |
| A4 | Labels | Every `<input>` has a visible `<label>` or `aria-label`. Icon-only buttons have `aria-label`. Images have `alt` (meaningful or `""` for decorative). |
| A5 | Color contrast | Text meets WCAG AA: 4.5:1 normal text, 3:1 large text. UI components and graphical objects meet 3:1. |
| A6 | ARIA discipline | ARIA only when native HTML is insufficient. No redundant roles (`role="button"` on `<button>`). Patterns follow WAI-ARIA Authoring Practices. |
| A7 | Motion and animation | Respects `prefers-reduced-motion`. No auto-playing animations that cannot be paused. |
| A8 | Touch targets | Interactive elements are at least 44x44 CSS pixels on touch devices. |

### Visual QA checklist

| # | Check | How to verify |
|---|---|---|
| V1 | Responsive layout | Test at 320px, 768px, 1024px, 1440px. No horizontal overflow, no collapsed/overlapping elements. |
| V2 | Token consistency | All spacing, color, typography, radius, and elevation values come from tokens. Grep for hard-coded `px`, `#hex`, `rgb()`, `rem` in component files. |
| V3 | State coverage | Component renders correctly in: default, hover, focus, active, disabled, loading, empty, error states. |
| V4 | Layout hierarchy | Visual weight matches information priority. Primary actions are prominent. Spacing creates clear groupings. |
| V5 | Typography | Font sizes, weights, and line heights follow the type scale. No one-off font values. |
| V6 | No visual regressions | Changes do not break appearance of components or pages outside the current scope. |

### Code quality checklist

| # | Check | How to verify |
|---|---|---|
| C1 | No duplicated components | New component does not reimplement existing design-system, shared, or feature-level component. Cross-reference Component Governance Report and `component-inventory.json`. |
| C2 | No unnecessary abstraction | No wrappers, utilities, or hooks built for a single call site. Inline is fine until the third use. |
| C3 | No business logic in shared UI | Shared and design-system directories (paths from `component-inventory.json`) contain no API calls, store access, or domain conditionals. |
| C4 | No hard-coded design values | Zero literal spacing, color, typography, radius, or elevation values in component code. |
| C5 | Correct component location | New components placed according to Component Governance Report. Feature components in feature folders, shared only if promoted. |
| C6 | Imports correct | UI primitives imported via the design-system alias (from `component-inventory.json`). CSS imported explicitly. No implicit side-effect CSS. |
| C7 | Build passes | `npm run build` (or equivalent) completes without errors. |
| C8 | Lint passes | Linter produces no new warnings or errors on changed files. |
| C9 | TypeScript clean | No `any` types introduced. No `@ts-ignore` or `@ts-expect-error` added without a comment explaining why. |

### Documentation checklist

| # | Check | How to verify |
|---|---|---|
| D1 | Component inventory | `docs/components.md` updated for any created, modified, promoted, or removed component. |
| D2 | Decision log | `docs/decision-log.md` updated for UX trade-offs, component promotions, or architectural decisions made during implementation. |
| D3 | Open questions tracked | Unresolved questions from the Context Brief are captured in a trackable location (ticket, doc, or brief). |
| D4 | Design-system docs | `docs/local-design-system.md` updated if new tokens were added or patterns established. |

### PR description checklist

| # | Check | How to verify |
|---|---|---|
| P1 | Summary present | PR has a 1-3 bullet summary of what it does. |
| P2 | Context linked | Jira ticket, Figma file, or Context Brief referenced. |
| P3 | Changes listed | Bulleted list of what was added, modified, or removed. |
| P4 | Screenshots | Before/after screenshots included for visual changes. |
| P5 | Test plan | Step-by-step instructions for manual verification. |
| P6 | QA checklist | Accessibility, visual, and code checks included in PR body. |

## Diff review format

When reviewing a diff, structure the review as:

```markdown
### File: <path>

**Line <n>:** <issue or observation>
- Severity: critical / major / minor
- Category: accessibility / visual / code / docs
- Recommendation: <specific fix>
```

Group by file, order by severity within each file.

## Steps

### Step 1 — Gather inputs

Read the Context Brief, Component Governance Report, and Implementation Report. Identify what was built and what the acceptance criteria are.

### Step 2 — Run accessibility checks

Walk through every item in the accessibility checklist against the changed files. For interactive components, trace the keyboard flow. Check semantic elements, labels, contrast, and ARIA usage.

### Step 3 — Run visual checks

Verify token usage (grep for hard-coded values), state coverage, responsive behavior, and layout hierarchy.

### Step 4 — Run code quality checks

Verify no duplication, correct placement, correct imports, no business logic in shared UI, build and lint pass. Execute build and lint commands — do not skip.

### Step 5 — Run documentation checks

Verify `docs/components.md`, `docs/decision-log.md`, and `docs/local-design-system.md` are updated as needed.

### Step 6 — Run PR checks (if applicable)

Verify the PR description meets all criteria in the PR description checklist.

### Step 7 — Compile report

## Output — QA Report

```markdown
# QA Result

## Status
<!-- Pass / Pass with notes / Blocked -->

## Checklist summary

| Category | Passed | Failed | Skipped |
|---|---|---|---|
| Accessibility | /8 | /8 | /8 |
| Visual | /6 | /6 | /6 |
| Code quality | /9 | /9 | /9 |
| Documentation | /4 | /4 | /4 |
| PR description | /6 | /6 | /6 |

## Issues found

| Severity | Area | File:Line | Issue | Recommendation |
|---|---|---|---|---|
| critical | accessibility | src/features/products/components/ProductCard.tsx:42 | Button implemented as `<div onClick>` | Replace with `<button>` element |
| major | code | src/shared/components/Modal.tsx:18 | Hard-coded `padding: 24px` | Use `tokens.spacing.lg` |
| minor | docs | docs/components.md | Missing entry for new ProductCard | Add component entry with props summary |

## Required fixes before commit
<!-- List every critical and major issue that must be resolved. These block delivery. -->

## Suggested improvements
<!-- Minor issues and recommendations. These do not block delivery but should be addressed. -->

## Docs updated
<!-- Confirm which docs were verified as up-to-date, and which need updates. -->
- [ ] `docs/components.md`
- [ ] `docs/decision-log.md`
- [ ] `docs/local-design-system.md`

## Final delivery recommendation
<!-- APPROVE — ready for commit/PR.
     APPROVE WITH NOTES — minor issues noted, does not block delivery.
     BLOCKED — critical or major issues must be resolved first. List them. -->
```

## Playwright visual review (optional step, between Step 3 and Step 4)

When a dev server is running (or can be started), render the changed components in a browser via
Playwright and perform measured visual checks. This catches issues that code-level analysis cannot.

### How to render

- Check if a dev server is already running on common ports (3000, 5173, 5174, 6006)
- If not, start it in the background (`npm run dev` or `npm run storybook`)
- Use Playwright to navigate, snapshot, screenshot, and measure

### What to check (priority order)

1. **Clipped/overflowing text** — for each value/label element, measure `el.scrollWidth > el.clientWidth`.
   Large money values, long titles, and i18n strings are the usual offenders.
2. **Responsive reflow** — resize to 360, 768, 1024, 1440px. Cards shrink/reflow gracefully or clip?
3. **Long-i18n states** — switch to a longer locale (German, Russian, Hungarian — 30-40% longer).
   Confirm nothing clips or wraps badly.
4. **Contrast & legibility** — text vs background meets WCAG AA.
5. **Interactive affordances** — hover, focus-visible, active/pressed states are visible and distinct.

### Reporting format

For each finding, include **measured evidence**:
```
Component: PaymentMethodRequestModal
Element: .dialog-title
Issue: scrollWidth=312 > clientWidth=268 → 44px clipped
Severity: Major
Screenshot: .playwright-screenshots/modal-title-clip.png
```

### Ratchet tie-in

For every reproducible visual defect, recommend a deterministic **Playwright E2E regression test**
that asserts the defect can't recur (e.g., "assert every `.kpi-value` has `scrollWidth <= clientWidth`").

**If no dev server is available**, skip this step and note "Playwright visual review: SKIPPED (no dev
server)" in the report. The code-level checks in Steps 2-4 still run.

## Test suite review (when tests are in scope)

When the implementation includes or touches test files, evaluate the test suite:

### Curation priority (edit > merge > delete > add)

1. **EDIT** existing tests when their subject changed (renamed prop, new signature, refactored component)
2. **MERGE** overlapping tests that exercise the same behavior with trivial setup differences
3. **DELETE** tests that no longer carry value (dead behavior, tautologies, fully subsumed)
4. **ADD** new tests only for genuinely new flows/behaviors not covered by existing tests

### Flaky test handling

- If a test fails intermittently: re-run on unchanged code to confirm non-determinism
- Proven flaky: quarantine with `test.skip` + TODO. Report as **BLOCKED (infrastructure)**, not a code issue
- **Never** skip a deterministic failing test — that masks a real bug

## Severity definitions

| Severity | Definition | Blocks delivery |
|---|---|---|
| **Critical** | Broken flow, crash, accessibility barrier that prevents use, data loss. | Yes |
| **Major** | Missing state, hard-coded values, business logic in shared UI, missing labels, broken keyboard access, failed build/lint. | Yes |
| **Minor** | Spacing inconsistency, missing doc entry, non-ideal but functional pattern, style nit. | No |
