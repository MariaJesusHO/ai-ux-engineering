# Case Study: Using UX Engineering Flow to Build an AR Analytics Dashboard

## Background

A fintech portfolio prototype needed an Analytics tab inside an existing AR (Accounts Receivable) module. The module already had list views and detail drawers, but had no data visualization layer. The ask arrived as a rough product idea with no Figma file, no ticket, and no spec — just a conversation.

## Input

> "We need an Analytics tab in the AR module. Something that shows performance over time — collection rates, aging buckets, that kind of thing. Not sure on the exact charts yet."

No Jira ticket. No Figma. No existing analytics components in the codebase.

---

## Flow Applied

### Step 0–3 — Context Intake

**Context type:** Path B (text idea) + Path E (partial discovery)

Because the input was vague, the agent ran a short discovery sequence before writing the brief:

1. Who consumes this view? → Finance team and AR managers
2. What decisions does it drive? → Identifying overdue accounts and collection bottlenecks
3. What time ranges matter? → Last 30 / 60 / 90 days, current month
4. What does "aging buckets" mean here? → 0–30, 31–60, 61–90, 90+ days overdue
5. Any existing chart library? → Yes — `recharts` already in the monorepo

**Context Brief produced:**

```
Source type: text idea + discovery Q&A
Problem: Finance team has no at-a-glance view of AR performance. Identifying
         collection risk requires manually pulling data from multiple screens.
Target user: AR manager, finance analyst
User goal: Quickly assess collection health and spot aging outliers without
           leaving the AR module.

Functional requirements:
- Collection rate trend (line chart, last 30/60/90 days)
- Aging bucket distribution (bar chart: 0-30, 31-60, 61-90, 90+ days)
- Summary KPI cards: total outstanding, collected this period, overdue %
- Date range selector (30 / 60 / 90 days / current month)

Acceptance criteria:
[ ] Analytics tab appears in AR module tab bar
[ ] KPI cards display correct aggregated values for selected range
[ ] Line chart updates when date range changes
[ ] Aging bar chart reflects correct bucket distribution
[ ] All charts are keyboard-navigable with accessible labels
[ ] Empty state shown when no data exists for the selected range

Confidence: Medium (chart types confirmed; data shape needs API alignment)
Open questions: Does the existing AR API expose pre-aggregated data or raw
                transactions? Who owns the date range state — URL or component?
```

---

### Step 4–6 — Component Governance

**Component Governance Report (summary):**

```
Design-system search (@acme/ui):
  ✓ Card        — use for KPI cards
  ✓ Tabs        — reuse existing AR module tab bar pattern
  ✓ Select      — use for date range selector
  ✗ LineChart   — not in design system; use recharts directly
  ✗ BarChart    — not in design system; use recharts directly

Shared components:
  ✗ No analytics components exist yet

Decision:
  AnalyticsView    → CREATE at src/features/ar/pages/AnalyticsView/
  KPICard          → CREATE at src/features/ar/components/KPICard/
                     (feature-local; promote when second feature needs KPI cards)
  CollectionChart  → CREATE at src/features/ar/components/CollectionChart/
  AgingBucketChart → CREATE at src/features/ar/components/AgingBucketChart/

Token requirements:
  spacing: tokens.spacing.sm / md / lg / xl
  color: tokens.color.data.positive (collected), tokens.color.data.warning (aging),
         tokens.color.data.critical (overdue 90+)
  typography: tokens.typography.heading.sm (KPI values)
```

---

### Step 7 — Implementation

**Files created:**

```
src/features/ar/pages/AnalyticsView/
  AnalyticsView.tsx
  AnalyticsView.css

src/features/ar/components/KPICard/
  KPICard.tsx
  KPICard.css
  index.ts

src/features/ar/components/CollectionChart/
  CollectionChart.tsx
  index.ts

src/features/ar/components/AgingBucketChart/
  AgingBucketChart.tsx
  index.ts
```

**Implementation highlights:**

- `AnalyticsView` owns date range state and passes derived props down — no global state changes needed.
- Charts wrapped in `role="img"` with `aria-label` summaries so screen readers get a text description of the data shape.
- KPI cards use design-system `Card` as the structural shell, with tokens for all color and spacing values.
- `recharts` `ResponsiveContainer` ensures charts reflow at mobile breakpoints without custom CSS.
- Empty state (no data for range) handled in each chart component — not just at the page level.

---

### Step 8–9 — QA & Accessibility Review

**QA Report (summary):**

```
Accessibility:
  ✓ Tab bar integration: existing keyboard pattern preserved
  ✓ Date range Select: keyboard accessible, label associated
  ✓ Charts: role="img" + aria-label on each chart wrapper
  ✓ KPI cards: values announced correctly; no redundant ARIA
  ⚠ AgingBucketChart: bar color alone distinguished bucket severity
    → Fixed: added pattern fill + aria-label per bar to avoid color-only signaling

Visual:
  ✓ Tokens used throughout — no hard-coded colors or spacing
  ✓ Charts responsive via recharts ResponsiveContainer
  ✓ Empty state covers all four components

Code quality:
  ✓ No business logic in shared UI (all components are feature-local)
  ✓ No chart components duplicated
  ✓ recharts used directly — no unnecessary wrapper abstraction
  ✓ Build, lint, TypeScript: all pass

Verdict: APPROVE WITH NOTES
Notes: AgingBucketChart pattern-fill fix included in this delivery.
       Color-only distinction flagged as a design system token gap —
       tracked in docs/component-decisions.md for follow-up.
```

---

### Step 10 — Delivery

```
Delivery mode: pull-request (shared team repo)

Branch: ux/PROJ-5821-ar-analytics-tab

Commits:
  feat(ar): add Analytics tab with collection and aging charts
  fix(ar): add pattern fill to AgingBucketChart for color-blind accessibility

PR: https://github.com/your-org/your-project/pull/214
  Title: feat(ar): AR Analytics tab — collection rate, aging buckets, KPI cards
  Linked: PROJ-5821
  QA checklist: included
  Screenshots: before (no analytics tab) / after (Analytics tab with charts)
```

---

## What This Demonstrates

### AI-assisted product thinking
The flow converted a vague two-sentence idea into a full context brief with acceptance criteria before any code was written. Discovery questions surfaced the date range and aging bucket definitions that would otherwise have been assumptions baked into the component.

### Design-system-aware implementation
Component governance found what existed (`Card`, `Tabs`, `Select`) and what didn't (charts). Rather than creating a custom chart primitive, the team used `recharts` — already in the dependency tree — and reserved design-system chart tokens for a future extraction.

### Human-in-the-loop QA
The QA agent caught a color-only accessibility issue in `AgingBucketChart` that automated linting would not catch. The fix (pattern fill + per-bar `aria-label`) was applied before the PR was opened, not in a follow-up ticket.

### Portfolio-safe delivery
No client names, internal systems, or proprietary data appear in the implementation. The context brief, governance report, QA report, and PR description are all self-contained artifacts — safe to share as portfolio evidence of a structured, professional engineering process.
