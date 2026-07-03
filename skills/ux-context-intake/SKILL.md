# Skill: ux-context-intake

## Description

Convert any form of product context into a structured context brief. Handles structured sources (Jira, Drive, Figma, GitHub), raw text ideas, audio explanations, mixed sources, and no-context discovery. This skill runs before any design or code work begins.

A typed idea, spoken explanation, or rough concept is a **first-class input** — not "missing documentation." No Jira, Figma, or Drive is required to start.

Reusable across all projects.

## When to use

- At the start of every task — always begin by asking what context is available.
- Starting work on any UX/UI feature, fix, or refactor.
- When context is scattered across multiple sources and needs consolidation.
- When there is no formal context and the work starts from an idea or conversation.

## Steps

### Step 0 — Ask for context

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

Based on the response, route to the appropriate path in Step 1.

### Step 1 — Gather context (route by type)

#### Path A — Structured source (Jira / Drive / Figma / GitHub / Slack)

The user provides a link or ID.

| Source type | How to access | What to extract |
|---|---|---|
| Jira ticket | Atlassian MCP — `getJiraIssue` | Title, description, acceptance criteria, linked issues, comments, priority, assignee |
| Google Drive doc | Google Drive MCP — `read_file_content` | Requirements, specs, meeting notes, decisions |
| Figma file | Figma MCP — `get_design_context`, `get_screenshot` | Screens, components, flows, annotations, design tokens |
| GitHub issue/PR | `gh issue view` / `gh pr view` | Description, comments, linked issues, labels |
| Slack thread | Slack MCP — `slack_read_thread` | Decisions, clarifications, stakeholder input |
| Screenshot / image | Read tool (multimodal) | UI state, error, layout reference |

**Action:** Extract structured requirements. Build context map with source links.

#### Path B — Text idea

The user describes the work in their own words.

**Action:** Turn the idea into a product brief:
1. Identify the core user problem.
2. Infer the user flow — ask if ambiguous.
3. Extract mentioned constraints or requirements.
4. Flag everything as assumptions until validated.
5. Generate more open questions than structured sources would.

#### Path C — Audio explanation

The user sends an audio file or pastes a transcript.

**Action:** Summarize the transcript into a product brief:
1. Extract key points: goal, flow, constraints, edge cases.
2. Ignore filler, tangents, repetition.
3. Structure spoken content into brief format.
4. Separate spoken assumptions from stated requirements.
5. Ask follow-ups for anything unclear or ambiguous.

#### Path D — Mixed sources

The user provides multiple sources (e.g., Jira + Figma + text idea).

**Action:** Merge and detect conflicts:
1. Read each source independently.
2. Build a unified context map crediting each piece to its source.
3. Detect contradictions between sources.
4. Flag conflicts — do not silently pick one version.
5. Ask the user to resolve conflicts before continuing.

#### Path E — No context

The user has no ticket, doc, design, or clear idea — just a vague direction.

**Action:** Ask only the minimum questions needed to start:
1. **Who is the user?**
2. **What problem are we solving?**
3. **What should change in the interface?**
4. **What is the expected outcome?**
5. **Is there a deadline or priority?**

Adapt depth to the user's responses. Stop when enough context exists to write the brief. Don't force all questions if the user has already answered naturally.

### Step 2 — Build context map

Regardless of path, produce a context map linking every piece of information to its source:

```markdown
## Context map

| Information | Source | Link/reference |
|---|---|---|
| Product goal | Jira PROJ-1234 | [ticket link] |
| Visual layout | Figma file | [figma link] |
| Edge case: empty state | User text idea | — |
| User flow details | Audio transcript | — |
| Error handling approach | Discovery Q&A | — |
```

For text, audio, and discovery paths, the source is the user's input. No link needed — mark as `—`.

### Step 3 — Requirements extraction

From the context map, extract concrete requirements. Separate into:

- **Explicit requirements** — stated directly in the source material or by the user.
- **Implicit requirements** — inferred from context but not stated (flag for validation). Text and audio inputs will produce more implicit requirements.
- **Constraints** — technical limitations, deadlines, dependencies, design-system rules, accessibility standards.

### Step 4 — UX classification

Classify the work using one or more labels:

| Label | Meaning | Triggers |
|---|---|---|
| `ux-decision` | Requires UX rationale or trade-off analysis | Agent 3 documents in `docs/decision-log.md` |
| `ui-design` | Visual/layout work tied to Figma or tokens | Agent 2 checks design-system alignment |
| `react-component` | New or modified React component | Agent 2 runs full component governance |
| `business-logic` | Data, API, state management | Agent 3 keeps this out of shared UI |
| `documentation` | Docs, changelogs, knowledge base | Agent 5 includes doc updates in delivery |
| `qa-refactor` | Testing, accessibility, cleanup | Agent 4 runs extended checks |

### Step 5 — Acceptance criteria

Write testable acceptance criteria as a checklist:

- **Specific** — describes a single observable behavior.
- **Testable** — a reviewer can verify pass or fail.
- **Scoped** — tied to this work, not future aspirations.

```markdown
## Acceptance criteria
- [ ] User can select a product from the dropdown and see its details load.
- [ ] Empty state displays when no products exist, with a "Create product" CTA.
- [ ] Form validation prevents submission when required fields are empty.
- [ ] Error state displays a retry button when the API call fails.
- [ ] All interactive elements are keyboard accessible.
```

For text/audio/discovery paths, draft acceptance criteria and ask the user to confirm or adjust — since these are inferred, not extracted from a spec.

### Step 6 — Context brief

Assemble everything into the context brief. Every section is mandatory — if information is unavailable, write "Requires clarification" and add to missing information. This is the same output regardless of source type.

```markdown
# Context Brief

## Source type
<!-- Jira / Drive / Figma / GitHub / text idea / audio / mixed / no formal context -->

## Raw idea summary
<!-- If source was text/audio/idea: the user's original input, lightly cleaned up. If structured: one-line summary of the ticket/doc. -->

## Product problem
<!-- What user problem are we solving and why it matters to the business. -->

## Target user
<!-- Who is affected. Role, context, level of technical skill if relevant. -->

## User goal
<!-- What the user is trying to accomplish. One sentence. -->

## Proposed UX flow
<!-- Numbered steps: entry point → happy path → completion. Include error and edge-case branches. -->

## Functional requirements
<!-- What the system must do. Bullet list. -->

## UI requirements
<!-- Visual and interaction requirements. Layout, states, responsive behavior, tokens. -->

## Business rules
<!-- Domain logic, validation rules, conditional behavior. -->

## Acceptance criteria
<!-- Checklist (- [ ]) of testable conditions that define "done". -->

## Assumptions
<!-- Things inferred but not explicitly stated. Each flagged for validation. -->

## Missing information
<!-- Open questions from Step 7. -->

## Confidence level
<!-- High / Medium / Low — based on source quality and completeness. -->

## Recommended next step
<!-- What should happen next: component reuse scan, implementation, clarification needed, etc. -->
```

### Step 7 — Open questions

List everything ambiguous, contradictory, or missing:

| # | Question | Blocked decision | Who can answer |
|---|---|---|---|
| 1 | Is the product list paginated or infinite scroll? | Component choice and data-fetching | Product manager |
| 2 | What happens when the user has no permissions? | Error state design | Backend team |

**Context-type-specific behavior:**

| Context type | Expected question volume | Reason |
|---|---|---|
| Structured source | Low | Most info is in the document. |
| Text idea | Low-Medium | User gave intent — only ask if too vague for a flow. |
| Audio explanation | Medium | Spoken context is often incomplete or ambiguous. |
| Mixed sources | Medium-High | Conflicts between sources generate questions. |
| No context / discovery | Medium | Five focused questions, not an interrogation. |

Do not proceed to implementation with unresolved questions that block architecture or UX decisions. But do not over-question — if the idea is clear enough to produce a problem statement and flow, proceed.

## Output

The complete Context Brief markdown document, ready to be consumed by the `react-component-governance` skill and downstream agents.
