# Component Decision Record

This log tracks the reasoning behind every component creation, reuse, and promotion decision. Each entry captures why a component was created, where it was placed, and under what conditions it should be promoted to shared.

Add a new entry every time a component is created, promoted, or intentionally not reused.

---

## Template

Copy this template for each new record:

```markdown
### <ComponentName>

- **Date:** YYYY-MM-DD
- **Feature:** <feature name or ticket ID>
- **Location:** <file path>
- **Reused existing component?** Yes / No — if yes, which one and from where.
- **Why new?** <Why no existing component was suitable. Reference the search results from the Component Governance Report.>
- **Why shared or not shared?** <Why this component is in a feature folder or in shared. If feature-local: what would need to happen for promotion. If shared: which two features use it.>
- **Accessibility considerations:** <Keyboard behavior, ARIA patterns, focus management, or contrast notes specific to this component.>
- **Promotion condition:** <Concrete condition under which this component should move to shared. Example: "Promote when a second feature needs a card with image + metadata layout." Write "N/A — already shared" if promoted at creation due to meeting all three criteria.>
```

---

## Records

<!-- Add new records below this line, newest first. -->

---

### FilterBar

- **Date:** 2026-06-26
- **Feature:** product-listing / PROJ-1234
- **Location:** `src/features/product-listing/components/FilterBar/FilterBar.tsx`
- **Reused existing component?** Partially — reused `Button`, `Select`, and `Checkbox` from `@acme/ui`. No existing FilterBar in shared or feature folders.
- **Why new?** Component governance search found no FilterBar in design-system, shared, or other features. This is the first filter UI in the product.
- **Why shared or not shared?** Feature-local. Contains product-listing-specific filter state (`category`, `priceRange`, `availability`). Props are not generic enough to serve other features yet.
- **Accessibility considerations:** All filter controls are keyboard-accessible via Tab. `<fieldset>` + `<legend>` wraps the group. Each `Select` has an associated `<label>`. Focus is managed on filter clear — focus returns to the first control.
- **Promotion condition:** Promote to `src/shared/components/FilterBar` when a second feature (e.g. order-history) needs a filter bar with comparable controls and no product-listing-specific logic is present.

---

### ProductCard

- **Date:** 2026-06-20
- **Feature:** product-listing / PROJ-1198
- **Location:** `src/features/product-listing/components/ProductCard/ProductCard.tsx`
- **Reused existing component?** Yes — reused `Card`, `Badge`, and `Image` from `@acme/ui` as the structural shell.
- **Why new?** The design-system `Card` is a generic container; it does not include image + title + price + availability layout. A feature-specific wrapper was required.
- **Why shared or not shared?** Feature-local. Renders `product.name`, `product.price`, and `product.availability` — domain fields specific to the product-listing surface.
- **Accessibility considerations:** Product name rendered as `<h3>` inside a list item (`<li>`). Price announced with `<span aria-label="Price: £12.99">`. Availability badge uses `role="status"` when stock changes dynamically.
- **Promotion condition:** Promote when the search-results feature also needs a card with image + name + price layout AND the domain fields can be abstracted to generic props (`title`, `price`, `statusLabel`).
