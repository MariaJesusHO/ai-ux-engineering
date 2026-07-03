# Example: Filter Bar — from rough idea to PR

A complete worked example of the UX Engineering Flow pipeline. Starting point: a single sentence from a product manager.

---

## Input

> "Run UX Engineering Flow. I want to add a filter bar to the product listing page so users can filter by category, price range, and availability."

---

## Step 0–3 — Context Intake (Agent 1 + Skill: ux-context-intake)

**Context type:** Path B — text idea

**Context Brief produced:**

```
Source type: text idea
Raw idea: filter bar for product listing page

Problem: Users cannot narrow a long product list to find relevant items.
Target user: End users browsing the product catalogue; product managers reviewing stock.
User goal: Quickly surface products that match category, price, and availability criteria.

User flow:
1. User lands on product listing page
2. User sees filter bar above product grid
3. User selects category → list updates
4. User sets price range → list narrows
5. User toggles availability filter → out-of-stock items hidden
6. User clears all filters → full list restored

Functional requirements:
- Filter by category (single-select dropdown)
- Filter by price range (min/max inputs or range slider)
- Filter by availability (checkbox: in-stock only)
- Clear all filters action

UI requirements:
- Filter bar appears above product grid
- Active filter count shown when filters are applied
- Filter changes update the list without a full page reload

Business rules:
- Filters are AND conditions (must match all active filters)
- "In stock only" hides products with stock = 0
- Price range: min 0, max from API response

Acceptance criteria:
[ ] User can select a category and see only matching products
[ ] User can set a price range and see only products within it
[ ] User can toggle in-stock-only and hide unavailable products
[ ] User can clear all filters and restore the full list
[ ] Filter bar is keyboard-navigable (Tab through all controls)
[ ] Screen reader announces active filter count

Classification: react-component, ui-design
Confidence: Medium (price range interaction unclear — slider vs. two inputs)
Open questions: Slider or two text inputs for price range? Who owns filter state — URL params or component state?
```

---

## Step 4–6 — Component Reuse (Agent 2 + Skill: react-component-governance)

**Component Governance Report:**

```
Search results:

  design-system (@acme/ui):
    ✓ Button         — direct match, use for "Clear filters"
    ✓ Select         — direct match, use for category dropdown
    ✓ Checkbox       — direct match, use for in-stock toggle
    ✓ RangeInput     — partial match, needs min/max props verified
    ✗ FilterBar      — not found

  shared (src/shared/components):
    ✗ FilterBar      — not found
    ✗ ActiveBadge    — not found

  features (src/features/*/components):
    ✗ FilterBar      — not found (first filter UI in product)

Near-duplicate check: no near-duplicates found.

Component decisions:

  FilterBar
    Decision: CREATE — no existing component
    Location: src/features/product-listing/components/FilterBar/FilterBar.tsx
    Reason: feature-first (Rule 2) — first use, no shared promotion yet
    Promotion condition: Promote when second feature needs a comparable filter bar

  Components to reuse:
    Button   from @acme/ui — "Clear filters" action
    Select   from @acme/ui — category dropdown
    Checkbox from @acme/ui — in-stock toggle
    RangeInput from @acme/ui — price range (verify min/max prop API)

Token requirements:
  spacing: tokens.spacing.sm, tokens.spacing.md, tokens.spacing.lg
  color: tokens.color.text.primary, tokens.color.bg.surface, tokens.color.border.default
  typography: tokens.typography.body.sm (filter labels)
```

---

## Step 7 — Implementation (Agent 3)

**Files created:**

```
src/features/product-listing/components/FilterBar/
  FilterBar.tsx
  FilterBar.css
  FilterBar.test.tsx
  index.ts
```

**FilterBar.tsx (simplified):**

```tsx
import { Button, Select, Checkbox, RangeInput } from '@acme/ui';
import '@acme/ui/components/Button/Button.css';
import '@acme/ui/components/Select/Select.css';
import '@acme/ui/components/Checkbox/Checkbox.css';
import '@acme/ui/components/RangeInput/RangeInput.css';
import styles from './FilterBar.css';
import { tokens } from '@acme/ui/tokens';

interface FilterBarProps {
  categories: string[];
  priceMin: number;
  priceMax: number;
  onFilterChange: (filters: FilterState) => void;
}

export interface FilterState {
  category: string | null;
  priceRange: [number, number] | null;
  inStockOnly: boolean;
}

export function FilterBar({ categories, priceMin, priceMax, onFilterChange }: FilterBarProps) {
  const [filters, setFilters] = useState<FilterState>({
    category: null,
    priceRange: null,
    inStockOnly: false,
  });

  const activeCount = [filters.category, filters.priceRange, filters.inStockOnly].filter(Boolean).length;

  function handleChange(update: Partial<FilterState>) {
    const next = { ...filters, ...update };
    setFilters(next);
    onFilterChange(next);
  }

  function clearAll() {
    const cleared = { category: null, priceRange: null, inStockOnly: false };
    setFilters(cleared);
    onFilterChange(cleared);
  }

  return (
    <fieldset className={styles.filterBar} style={{ gap: tokens.spacing.md }}>
      <legend className={styles.srOnly}>Product filters</legend>

      <Select
        label="Category"
        options={categories.map(c => ({ label: c, value: c }))}
        value={filters.category ?? ''}
        onChange={val => handleChange({ category: val || null })}
      />

      <RangeInput
        label="Price range"
        min={priceMin}
        max={priceMax}
        value={filters.priceRange ?? [priceMin, priceMax]}
        onChange={range => handleChange({ priceRange: range })}
      />

      <Checkbox
        label="In stock only"
        checked={filters.inStockOnly}
        onChange={checked => handleChange({ inStockOnly: checked })}
      />

      {activeCount > 0 && (
        <Button variant="ghost" size="sm" onClick={clearAll}>
          Clear {activeCount} filter{activeCount > 1 ? 's' : ''}
        </Button>
      )}
    </fieldset>
  );
}
```

**Implementation Report:**
```
Components created:  FilterBar (src/features/product-listing/components/FilterBar/)
Components reused:   Button, Select, Checkbox, RangeInput from @acme/ui
Tokens used:         tokens.spacing.md, tokens.color.text.primary (via component defaults)
Missing tokens:      None
Deviations:          Used RangeInput (two inputs) instead of slider — slider not in design-system,
                     two-input pattern is more accessible and doesn't require new primitives
Open items:          Filter state location (URL params vs. component state) — implemented as
                     controlled component; caller decides how to persist
```

---

## Step 8–9 — QA & Accessibility (Agent 4 + Skill: ux-engineering-qa)

**QA Report:**

```
Accessibility (8/8 pass):
  ✓ Keyboard: Tab moves through all controls; Enter/Space activate
  ✓ Focus: visible focus ring on all interactive elements
  ✓ Semantics: <fieldset> + <legend> groups controls correctly
  ✓ Labels: all inputs have associated <label> via Select/Checkbox components
  ✓ Contrast: @acme/ui tokens meet WCAG AA (confirmed in design-system docs)
  ✓ ARIA: no redundant or incorrect ARIA attributes
  ✓ Motion: no animations introduced
  ✓ Touch targets: Button, Select, Checkbox all >= 44px (verified in design-system)

Visual (6/6 pass):
  ✓ Responsive: filter bar stacks vertically below 768px
  ✓ Tokens: no hard-coded values found in FilterBar.tsx or FilterBar.css
  ✓ States: loading/empty/error not applicable (filters are controlled inputs)
  ✓ Layout: horizontal flex with wrapping on mobile
  ✓ Typography: uses @acme/ui component defaults (token-based)
  ✓ No visual regressions — only additive change

Code quality (9/9 pass):
  ✓ No duplicated components
  ✓ No unnecessary abstractions
  ✓ No business logic in shared UI (FilterBar is feature-local)
  ✓ No hard-coded values
  ✓ Correct location: src/features/product-listing/components/FilterBar/
  ✓ Correct imports: @acme/ui alias used throughout
  ✓ Build: passes
  ✓ Lint: passes
  ✓ TypeScript: no errors

Documentation (4/4 pass):
  ✓ docs/components.md updated with FilterBar entry
  ✓ docs/component-decisions.md entry added
  ✓ Open questions (price range slider / URL state) captured in ticket
  ✓ docs/local-design-system.md: no new tokens, no update needed

Verdict: APPROVE
```

---

## Step 10 — Git Delivery (Agent 5)

**Delivery Report:**

```
Delivery mode: pull-request (shared company repo detected)

Branch: ux/PROJ-1234-product-filter-bar

Commits:
  feat(product-listing): implement FilterBar with category, price, and availability filters

PR: https://github.com/your-org/your-project/pull/847
  Title: feat(product-listing): add filter bar to product listing page
  Linked: PROJ-1234
  QA checklist: included
  Screenshots: included (before/after product listing page)
```

---

## Key decisions in this example

1. **RangeInput over a custom slider** — no slider in design-system; two-input range is more accessible and avoids introducing a new primitive without governance sign-off.
2. **Feature-local placement** — first use of filter UI; not promoted to shared yet per the two-use rule.
3. **Controlled component** — filter state management left to the caller; not opinionated about URL params vs. React state.
4. **`<fieldset>` + `<legend>`** — semantically groups all filter controls; announced correctly by screen readers.
