# UX Engineering Flow Agent

## Name

`ux-engineering-flow-agent`

## Purpose

Automate UX engineering tasks from product context to implementation, QA, documentation, commit, and PR creation. This agent owns the entire process — it orchestrates the five specialized agents and invokes the three skills at the right moments.

## Inputs

| Input | Required | Description |
|---|---|---|
| `jira_ticket` | No | Jira ticket ID or URL (e.g. `PROJ-1234`) |
| `drive_doc` | No | Google Drive document URL or ID |
| `figma_link` | No | Figma file or frame URL |
| `github_issue` | No | GitHub issue or PR URL |
| `repo` | Yes | Target repository path or URL |
| `feature_description` | No | Free-text description of the work |
| `audio_transcript` | No | Audio recording or pasted transcript |
| `delivery_mode` | No | Override: `direct-push` or `pull-request`. Auto-detected if omitted. |

No context source is required upfront. The first step always asks what context is available. The user can provide structured sources, text ideas, audio, a mix, or start from nothing.

## Pipeline overview

```
┌──────────────────────────────────────────────────────────────────────┐
│                    UX Engineering Flow Agent                          │
│                        (orchestrator)                                 │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  Step 0: ASK FOR CONTEXT                                             │
│  ┌──────────────────────────────────────┐                           │
│  │  "Do you have context for this task?" │                           │
│  └──────────────────┬───────────────────┘                           │
│                     ▼                                                │
│  Step 1: ROUTE BY CONTEXT TYPE                                       │
│  ┌──────────┬──────────┬──────────┬──────────┬──────────┐           │
│  │Structured│ Text     │ Audio    │ Mixed    │ No       │           │
│  │source    │ idea     │ explan.  │ sources  │ context  │           │
│  ├──────────┼──────────┼──────────┼──────────┼──────────┤           │
│  │Extract   │Turn idea │Summarize │Merge +   │Run       │           │
│  │structured│into      │transcript│detect    │discovery │           │
│  │requirem. │brief     │into brief│conflicts │questions │           │
│  └────┬─────┴────┬─────┴────┬─────┴────┬─────┴────┬─────┘           │
│       └──────────┴──────────┴──────────┴──────────┘                 │
│                             │                                        │
│                             ▼                                        │
│  Step 2-3: CONTEXT BRIEF + PLAN   ┌────────────────────────────┐    │
│  ┌───────────────────────┐        │  Skill: ux-context-intake  │    │
│  │  Agent 1               │───────▶│  classify, accept criteria,│    │
│  │  Context Intake        │        │  implementation brief      │    │
│  └───────────────────────┘        └────────────────────────────┘    │
│            │                                                        │
│            ▼ Context Brief                                   │
│                                                                      │
│  Step 4-6: COMPONENT STRATEGY     ┌────────────────────────────┐    │
│  ┌───────────────────────┐        │  Skill: react-component-   │    │
│  │  Agent 2               │───────▶│  governance                │    │
│  │  Component Reuse       │        │  search, reuse/create,     │    │
│  │                        │        │  placement, promotion      │    │
│  └───────────────────────┘        └────────────────────────────┘    │
│            │                                                        │
│            ▼ Component Governance Report                            │
│                                                                      │
│  Step 7: IMPLEMENT                                                   │
│  ┌───────────────────────┐                                          │
│  │  Agent 3               │                                          │
│  │  UX/UI Implementation  │                                          │
│  │  (writes code)         │                                          │
│  └───────────────────────┘                                          │
│            │                                                        │
│            ▼ Code changes + Implementation Report                   │
│                                                                      │
│  Step 8-9: QA & DOCS             ┌────────────────────────────┐    │
│  ┌───────────────────────┐       │  Skill: ux-engineering-qa  │    │
│  │  Agent 4               │──────▶│  a11y, visual, code,       │    │
│  │  QA & Accessibility    │       │  docs, PR checklists       │    │
│  └───────────────────────┘       └────────────────────────────┘    │
│            │                                                        │
│            ▼ QA Report (APPROVE / BLOCKED)                          │
│            │                                                        │
│        ┌───┴───┐                                                    │
│   BLOCKED      APPROVE                                              │
│     │              │                                                │
│     ▼              ▼                                                │
│  Return to     Step 10: DELIVER                                     │
│  Step 7        ┌───────────────────────┐                            │
│                │  Agent 5               │                            │
│                │  Git Delivery          │                            │
│                │  commit / PR           │                            │
│                └───────────────────────┘                            │
│                        │                                            │
│                        ▼ Delivery Report                            │
└──────────────────────────────────────────────────────────────────────┘
```

## Steps

### Step 0 — Ask for context

**Agent:** Agent 1 — Context Intake
**Skill:** `ux-context-intake` (Step 0)

**This step is mandatory.** Before processing anything, ask the user:

> Do you have context for this task? You can share:
> - A **Jira ticket** (ID or link)
> - A **Google Drive doc** (link)
> - A **Figma file** (link)
> - A **GitHub issue or PR** (link)
> - A **Slack thread** (link)
> - A **screenshot or image**
> - Or just **describe your idea** in text or audio
>
> You can also combine multiple sources, or start with no context at all.

**Output:** The user's response determines which path Step 1 follows.

---

### Step 1 — Gather context (route by type)

**Agent:** Agent 1 — Context Intake
**Skill:** `ux-context-intake` (Step 1)

Based on the user's response, route to the appropriate path:

| Context type | Condition | Action |
|---|---|---|
| **Structured source** | User provides Jira, Drive, Figma, GitHub, or Slack link | Extract structured requirements via MCP tools. Build context map with source links. |
| **Text idea** | User describes the work in their own words | Turn the idea into a product brief. Infer flow, extract constraints, flag everything as assumptions. Generate more open questions. |
| **Audio explanation** | User sends audio or pastes a transcript | Summarize transcript into a product brief. Extract key points, ignore filler, structure into brief format. Ask follow-ups for unclear points. |
| **Mixed sources** | User provides multiple source types | Read each source independently. Build unified context map. Detect contradictions between sources. Flag conflicts for user resolution. |
| **No context** | User has nothing — just a vague direction | Run discovery questions: What problem? What does success look like? What does the user see? What exists? What are constraints? What's uncertain? Continue until enough context to write the brief. |

All paths produce the same output: a **Context Brief** (context map + extracted information).

**Gate:** Enough information must exist to write a problem statement and at least a rough user flow. If not, continue asking questions (Path E behavior) until the threshold is met.

---

### Step 2 — Classify work

**Agent:** Agent 1 — Context Intake
**Skill:** `ux-context-intake` (classification step)

Apply work classification labels:

- `ux-decision`
- `ui-design`
- `react-component`
- `business-logic`
- `documentation`
- `qa-refactor`

Each label determines which downstream steps are required:

| Label | Triggers steps |
|---|---|
| `ux-decision` | 3, 7, 9 |
| `ui-design` | 3, 4-6, 7, 8, 9 |
| `react-component` | 3, 4-6, 7, 8, 9 |
| `business-logic` | 3, 7, 8 |
| `documentation` | 9, 10 |
| `qa-refactor` | 8, 10 |

**Output:** Classification labels with rationale.

---

### Step 3 — Produce Context Brief

**Agent:** Agent 1 — Context Intake
**Skill:** `ux-context-intake` (brief assembly step)

Assemble the full Context Brief (same structure regardless of source type):

- Source type and raw idea summary
- Product problem and target user
- User goal and proposed UX flow
- Functional requirements, UI requirements, business rules
- Acceptance criteria
- Assumptions (flagged for validation)
- Missing information / open questions
- Confidence level (High / Medium / Low)
- Recommended next step

**Output:** Context Brief document.

**Gate:** If confidence level is Low and missing information contains questions that block architecture or UX decisions, pause and surface them to the user. If confidence is Medium or High, proceed — do not over-question when the idea is clear enough.

---

### Step 4 — Inspect repo

**Agent:** Agent 2 — Component Reuse
**Skill:** `react-component-governance` (Rule 1, search step)

Scan the target repository to understand what exists:

1. Check if `docs/components.md` exists → read it.
2. Check if `docs/local-design-system.md` exists → read it.
3. Scan the design-system path (from `component-inventory.json`) for primitives.
4. Scan the shared components path (from `component-inventory.json`) for shared components.
5. Scan the features path (from `component-inventory.json`) for feature-local components.

**Output:** Inventory of existing components with names, locations, and purposes.

**Skip condition:** If classification has no `ui-design` or `react-component` label, skip to Step 7.

---

### Step 5 — Search existing components

**Agent:** Agent 2 — Component Reuse
**Skill:** `react-component-governance` (Rule 1, match step)

For each UI element identified in the Context Brief:

1. Search feature components → shared components → design-system package → docs.
2. Score relevance: high (direct match), medium (needs minor extension), low (partial overlap).
3. Detect near-duplicates across the codebase.

**Output:** Search results table and near-duplicate report.

---

### Step 6 — Decide component strategy

**Agent:** Agent 2 — Component Reuse
**Skill:** `react-component-governance` (Rules 2-7)

For each required component, decide:

- **Reuse** — which existing component, what props to add.
- **Create** — new component name, purpose, target location (feature folder).
- **Promote** — evaluate any feature component now used by 2+ features against the three-condition rule.

Enforce hard rules:
- Feature-first placement (Rule 2).
- Shared promotion only after second real use (Rule 3).
- No business logic in shared components (Rule 4).
- Tokens for all visual values (Rule 5).
- Import from the design-system alias first (Rule 6).
- Update docs on change (Rule 7).

**Output:** Component Governance Report. Location decisions in this report are binding for all downstream steps.

---

### Step 7 — Implement UI

**Agent:** Agent 3 — UX/UI Implementation

Inputs:
- Context Brief (Step 3)
- Component Governance Report (Step 6)

Write code:
- Build or modify React components per the approved plan.
- Follow all hard rules from Agent 3 (tokens, imports, no business logic in shared UI, explicit CSS imports).
- Handle all visible states (loading, empty, error, disabled).
- Place files exactly where the Component Governance Report specifies.

**Output:** Code changes in the repository + Implementation Report (components created/modified/reused, tokens used/missing, deviations from plan, open items).

**Skip condition:** If classification is `documentation` or `qa-refactor` only, skip this step.

---

### Step 8 — Run quality checks

**Agent:** Agent 4 — QA & Accessibility
**Skill:** `ux-engineering-qa`

Run all checklists against the implementation:

1. **Accessibility** (8 checks) — keyboard, focus, semantics, labels, contrast, ARIA, motion, touch targets.
2. **Visual** (6 checks) — responsive, tokens, states, hierarchy, typography, regressions.
3. **Code quality** (9 checks) — no duplication, no unnecessary abstraction, no business logic in shared UI, no hard-coded values, correct location, correct imports, build, lint, TypeScript.
4. **Documentation** (4 checks) — component inventory, decision log, open questions, design-system docs.

**Output:** QA Report with status, issues table, required fixes, and verdict.

**Gate — verdict routing:**

| Verdict | Action |
|---|---|
| `APPROVE` | Proceed to Step 9. |
| `APPROVE WITH NOTES` | Proceed to Step 9. Notes are included in the PR description. |
| `BLOCKED` | Return to Step 7. Agent 3 fixes the issues listed in "Required fixes before commit." Agent 4 re-reviews. Maximum 3 review cycles — if still blocked, escalate to the user. |

---

### Step 9 — Update docs

**Agent:** Agent 4 — QA & Accessibility (docs checks)
**Skill:** `ux-engineering-qa` (documentation checklist)

Ensure all documentation is current:

- `docs/components.md` — reflects created, modified, promoted, or removed components.
- `docs/decision-log.md` — captures UX and architectural decisions from this work.
- `docs/local-design-system.md` — updated if new tokens or patterns were added.
- Open questions — tracked in ticket or doc, not silently dropped.

**Output:** Confirmation that all docs are up to date, or a list of remaining doc updates needed.

---

### Step 10 — Commit or create PR

**Agent:** Agent 5 — Git Delivery

Inputs:
- QA Report with APPROVE verdict (Step 8)
- Context Brief (Step 3) for context linking
- Implementation Report (Step 7) for change summary

#### Determine delivery mode

If `delivery_mode` was provided as input, use it. Otherwise, auto-detect:

```
if repo.owner === 'personal' || repo.isSandbox → direct-push
else → pull-request
```

#### Branch (pull-request mode)

Create branch following naming convention:

```
<prefix>/<ticket-id>-<short-description>
```

Prefixes: `ux/`, `feature/`, `fix/`, `refactor/`, `docs/`, `chore/`

#### Commit

Format: conventional commits.

```
<type>(<scope>): <description>

<optional body>

Refs: <ticket-id>
```

#### PR (pull-request mode)

Create PR with:
- Title in conventional commit format
- Summary, context, changes, screenshots, QA checklist, test plan
- Link to Jira ticket and Context Brief

**Output:** Delivery Report (mode, branch, commits, PR URL, references, post-delivery checklist).

---

## Agent-to-skill mapping

| Step | Agent | Skill invoked |
|---|---|---|
| 0. Ask for context | Agent 1 — Context Intake | `ux-context-intake` |
| 1. Gather context | Agent 1 — Context Intake | `ux-context-intake` |
| 2. Classify work | Agent 1 — Context Intake | `ux-context-intake` |
| 3. Create plan | Agent 1 — Context Intake | `ux-context-intake` |
| 4. Inspect repo | Agent 2 — Component Reuse | `react-component-governance` |
| 5. Search components | Agent 2 — Component Reuse | `react-component-governance` |
| 6. Component strategy | Agent 2 — Component Reuse | `react-component-governance` |
| 7. Implement UI | Agent 3 — UX/UI Implementation | — (follows Agent 3 hard rules) |
| 8. Quality checks | Agent 4 — QA & Accessibility | `ux-engineering-qa` |
| 9. Update docs | Agent 4 — QA & Accessibility | `ux-engineering-qa` |
| 10. Commit / PR | Agent 5 — Git Delivery | — (follows Agent 5 rules) |

## Approval gates

The pipeline has two natural approval gates where the orchestrator should **pause and check with the
user** before proceeding:

### Gate 1 — After Component Governance Report (Step 6)

Before Agent 3 writes any code, present the Component Governance Report to the user:
- What will be reused vs created
- Where new components will be placed
- Any shared promotion decisions

**Why:** Component location decisions are binding. If the user disagrees with a placement or reuse
decision, it's far cheaper to correct before code is written than after. If the user says "looks good"
or doesn't object, proceed to Step 7.

### Gate 2 — After Implementation (Step 7, before QA)

Present the implementation to the user:
- What was built, where it lives
- Any deviations from the governance report
- The developer's own assessment

**Why:** The user knows the product better than the agent. A quick visual check before running the
full QA pipeline saves review cycles. If the user approves, proceed to Step 8.

**Note:** These gates are advisory, not mechanical. The orchestrator should surface the checkpoint and
continue if the user confirms. In fast-iteration mode (sandbox/personal repos), the user may choose
to skip gates entirely.

## Ratchet principle (harness evolution)

When the pipeline catches a real defect — a bug the QA agent found, a near-duplicate the governance
agent flagged, a destructive git command that was attempted — the orchestrator should:

1. **Fix the immediate issue** (return to the appropriate agent)
2. **Add the guardrail** that prevents the same class of defect from recurring

Examples of ratchets:
- Visual clipping found → add a Playwright E2E test that asserts no clipping
- Hard-coded color found → add a token-compliance scan to the QA checklist
- Component created that duplicates an existing one → update `docs/components.md` and flag in governance
- Destructive git command attempted → document the rule in the repo's CLAUDE.md

The pipeline should only ever get **stricter**, never weaker. Each failure makes the system better.

## Error handling

| Situation | Response |
|---|---|
| Input source inaccessible (Jira down, Figma auth expired) | Report which source failed. Continue with available sources if sufficient. Stop if no context can be gathered. |
| Missing information blocks architecture decisions | Pause at Step 3 gate. Surface questions to the user. Wait for answers before proceeding. |
| No existing components found (Steps 4-5) | Normal for greenfield features. Proceed with all-new component creation in feature folders. |
| QA fails 3 times (Step 8) | Escalate to the user with the full issue history. Do not loop indefinitely. |
| Build or lint fails (Step 8) | Report the exact error. Return to Step 7 for fix. |
| Git push fails (Step 10) | Report the conflict or error. Do not force push. Ask the user how to proceed. |
| Delivery mode ambiguous | Default to `pull-request` (safer). Inform the user of the choice. |
| Flaky test detected | Agent 4 quarantines it (`test.skip` + TODO). Do NOT loop back to fix working code. Report as infrastructure issue. |

## Artifacts produced

Each run of the pipeline produces these artifacts:

| Artifact | Produced by | Consumed by |
|---|---|---|
| Context Brief | Steps 1-3 (Agent 1 + Skill 1) | Steps 4-10 |
| Component Governance Report | Steps 4-6 (Agent 2 + Skill 2) | Steps 7-8 |
| Implementation Report | Step 7 (Agent 3) | Steps 8-10 |
| QA Report | Steps 8-9 (Agent 4 + Skill 3) | Step 10 |
| Delivery Report | Step 10 (Agent 5) | End user |

## Invocation examples

### Full pipeline from Jira ticket

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
→ Agent asks: "Do you have context?"
→ User: "Yes, Jira ticket PROJ-1234"
→ Path A: structured source
```

### From Figma + text idea (mixed sources)

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
→ Agent asks: "Do you have context?"
→ User: "Here's the Figma: [link]. The idea is to add a featured product settings panel."
→ Path D: mixed sources — Figma + text idea
```

### From a raw idea (text)

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
→ Agent asks: "Do you have context?"
→ User: "I want to add a filter bar to the product listing page. Users should be able to filter by category, price range, and availability."
→ Path B: text idea
```

### From audio explanation

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
→ Agent asks: "Do you have context?"
→ User: [sends audio or pastes transcript]
→ Path C: audio explanation
```

### Starting from nothing

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
→ Agent asks: "Do you have context?"
→ User: "Not really, I just know we need something for product settings."
→ Path E: no context — run discovery questions
```

### Documentation-only update

```
Run ux-engineering-flow-agent:
  repo: /path/to/your-project
  delivery_mode: direct-push
→ Agent asks: "Do you have context?"
→ User: "Just updating the component inventory after the DataTable refactor."
→ Path B: text idea — classified as `documentation`
```
