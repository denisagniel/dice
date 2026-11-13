---
paths:
  - "manuscript/**"
  - "inst/paper/**"
  - "latex/**/*.tex"
  - "**/*manuscript*.tex"
---

<!-- GENERATED from .claude/rules/paper-sequencing-gate.md by scripts/generate-omo-rules.sh — DO NOT EDIT -->

# Paper Writing Sequence

**Rewritten 2026-11-13.** The old four-gate version, with outline, story-freshness and registry
gates, is at `archive/rules/paper-sequencing-gate_2026-11-13.md`. It was replaced because the
story and outline were written all at once, at full detail, and grew too long to be useful.

## The flow

1. **Story** — `build-story`: claim → five-sentence story → 3–5 claims → one-line-per-section
   outline. Each level is approved by Denis before the next exists. Files: `story.md`,
   `outline.md`.
2. **Sections** — `write-section`: argument interview → approved paragraph bullets → one
   paragraph at a time. Any section, in any order.
3. **Review** — `story-auditor` after every revision; `referee-simulator`, `cold-reader`,
   `numbers-auditor`, and `figure-table-critic` on a full draft.
4. **Verify** — `compile-latex`.

## Three hard gates

1. **No prose before its story is approved.** A section is drafted only when `story.md` and
   `outline.md` are approved down to Level 4 and none of the levels it draws on is `stale`.
2. **No provenance leakage.** The manuscript never mentions its earlier drafts, reviews, or
   corrections (`paper-protocol.md` §1). Save a review to
   `quality_reports/reviews/YYYY-MM-DD_<agent>_<stem>.md` *before* applying its fixes, so the
   rationale has a home outside the paper.
3. **Only Denis makes anything final.** Nothing is "final", "settled", or "done" until Denis has
   said so and it is recorded in `<paper-dir>/blessings.md`. Absence or doubt means unblessed.
   Unblessed prose is labelled `DRAFT` in every handoff. Blessed prose is never rewritten
   without asking first. This gate never blocks drafting, committing, or reviewing; it only
   blocks calling something final.

## Revisions: where to re-enter

| What happened | Re-enter at |
|---|---|
| A result changed, broke a claim, or turned a `need` into `have` | `build-story` Level 3 |
| The framing or main claim changed | `build-story` Level 1 or 2 |
| Structure is wrong | `build-story` Level 4 |
| A reviewer returned findings | save the report, then `write-section` revise from Stage B |
| Tightening for length | `write-section` from Stage B |

Nothing in this file gates on style (`paper-protocol.md`, "Never block on style").
