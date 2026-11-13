---
paths:
  - ".claude/**"
  - "meta-spec/**"
  - "templates/**"
  - "scripts/**"
---

<!-- GENERATED from .claude/rules/meta-governance.md by scripts/generate-omo-rules.sh — DO NOT EDIT -->

# Meta-Governance: Agent-Assisted-Research-Meta as Personal Meta-Workflow

**This repository is your master workflow repo.** It governs how you work across project types. Deciding what to commit here vs what stays local keeps the repo useful and portable.

---

## What to Commit vs What Stays Local

### Commit to repo (syncs across machines and cloned projects)

- **Workflow patterns** — Plan-first, spec-then-plan, quality gates, project-type templates. Goes in MEMORY.md as [LEARN] entries when refined.
- **Templates** — requirements-spec, session-log, project-types, constitutional-governance. Live in `templates/`.
- **Rules, skills, agents, hooks** — In `.claude/`. Keep them framework-oriented so they work for any of your project types.
- **Plans and session logs** — `quality_reports/plans/`, `quality_reports/session_logs/` when that structure exists.
- **Meta-spec** — RESEARCH_CONSTITUTION, PROJECT_TYPES, background. Authoritative; commit amendments.

### Keep local (gitignored or machine-specific)

- **Machine setup** — Paths like `TEXINPUTS`, `LATEX_DOTFILES`, local bibliography paths. Use `.claude/state/personal-memory.md` (gitignored).
- **Tool versions / workarounds** — Quarto or R version quirks; local build commands. personal-memory.md.
- **API keys, credentials** — Never commit.
- **Project-specific overrides** — When you use a cloned agent-assisted-research-meta for a specific project, that project’s CLAUDE.md and specs hold project-specific choices; the clone is its own repo.
- **Private skills** — Institution-specific tools, experimental workflows. Use `.claude/skills/local/` (gitignored).

---

## Skills: Framework vs Local

**This template provides framework skills useful to any researcher.** Keep institution-specific or personal skills separate to avoid cluttering forks.

### Commit to template (.claude/skills/)

**Framework skills** — Generic, widely-useful workflows:
- Research workflows: lit-review, research-ideation, simulations, review-paper
- R patterns: writing-tidyverse-r, developing-packages-r, optimizing-r
- Standard tools: compile-latex, proofread, commit
- Posit official skills: testing-r-packages, cli-r, quarto-authoring

**Criteria:**
- Useful to >80% of users who adopt this framework
- Not institution-specific
- Not experimental/personal productivity hacks

### Keep local (.claude/skills/local/, gitignored)

**Institutional/private skills** — Your organization or personal needs:
- Institution-specific infrastructure (specific HPC systems)
- Organization-specific tools (beyond generic patterns already in framework)
- Experimental workflows you're testing before proposing for framework
- Personal productivity tools that won't generalize

**Benefits:**
- Template stays clean for others
- You maintain all your tools in one place
- No fork drift (can pull template updates cleanly)
- Claude finds skills in both locations automatically

**Structure:**
```
.claude/skills/
├── simulations/                    # Framework (committed)
├── writing-tidyverse-r/            # Framework (committed)
└── local/                          # Institution/private; gitignored by default
    ├── setup-cluster-simulations/  # Harvard O2 specific (COMMITTED — see below)
    └── rand-specific-tool/         # Your organization
```

### Committed institution-specific skills (exception)

`.claude/skills/local/` is **gitignored by default**, but a specific
institution-specific skill MAY be committed (force-added or via a `!` un-ignore
rule) when **both** hold:

1. Its core patterns are **generalizable framework knowledge** worth versioning
   and syncing across your machines — not the institution-specific detail itself.
2. The institution-specific bits (host names, ids, scratch paths) are **isolated
   as placeholders/config**, so the committed content is portable.

**Committed example — `setup-cluster-simulations` (Harvard O2):** the high-value
patterns (per-stratum worst-case sizing, per-unit crash-safe checkpoint/resume,
error-text persistence, anti-contamination absolute-unit slicing, find-not-glob)
are worth versioning; the HMS-specific bits (`dma12`, `/n/scratch/...`) are
placeholders (`{{HMS_ID}}`, `{{PROJECT_NAME}}`) filled at scaffold time. It is
tracked deliberately. When you commit such a skill, note it in its SKILL.md
("Committed, not gitignored, because …") so the intent is explicit and it is not
mistaken for an accidental check-in.

Purely private/experimental skills with no generalizable value stay gitignored.

---

## Rules: Framework vs Project-Specific

**This template provides framework rules useful to any researcher.** Some projects need domain-specific protocols. Keep those local to avoid cluttering the framework.

### HARD RULE: a framework file may not cite a project-local document's numbered sections

**Added 2026-09-07, after this failure was measured rather than predicted.**

A framework rule, skill, or agent must not resolve a requirement through a citation like
`RESEARCH_CONSTITUTION.md §9` or `§11` when the cited document is a **real file owned by each
project**. Such a citation resolves differently — or not at all — depending on which project
the session happens to be standing in. That is a silent fallback (Constitution #1) in the
governance layer itself.

What was measured, and why this is not hypothetical:

- One filename, `meta-spec/RESEARCH_CONSTITUTION.md`, carried **five variants across two
  incompatible document genres**: a 46L workflow constitution (framework-owned, symlinked by
  19 projects) and a research-identity document in 130L (×11, byte-identical), 160L (×1) and
  175L (×4) forms.
- **~12 framework files cited `§9`/`§11` of the identity genre.** The framework's own
  constitution has neither section, so every one of those citations dangled *in the framework*
  and resolved only in projects holding a 130L/160L copy.
- In the 175L (opioid-area) variant the same citations resolved to the **wrong sections** with
  no error: `§9` → "Code and Analysis Standards", `§11` → "When is a Project Finished?".
- `draft-significance` and `grant-planning` both cited "Evidence Hierarchy (§8)" where it is
  **§7**, and `grant-planning` cited "Identification (§5)" where §5 is "Questions Worth
  Asking". Wrong before anyone noticed.
- One project (`cantor-taylor_correcting-moud`) holds a 130L at its root and a 175L in a
  subdirectory, so `§9` resolved to different sections **inside a single project tree**.
- The cost was not theoretical: a prior session read a `§9`/`§11` citation against the
  framework's 46L constitution, correctly observed the sections were absent, and concluded the
  cited principles were "carried nowhere authoritative" — then demoted correct citations to an
  unsourced checklist. A dangling citation caused a wrong diagnosis and a regression.

**The rule:**

1. **State the requirement in the framework file that enforces it.** A rule owns its content.
2. **Cite project-local documents as elaboration only**, never as the source of a requirement —
   the loud-degradation form used in `proof-auditor.md:10`. Absence must cost you context, not
   the requirement.
3. **Cite by stable name, not by section number**, even within the framework. Numbers move.
4. **The Constitution's numbered invariants are the exception**: that file is
   framework-owned and symlinked, so `invariant #1` is stable and citable.

Domain invariants now live in their enforcing lane: software → `r-code-conventions.md` §2–§3;
proofs → `proof-protocol.md`; writing → `paper-protocol.md`; simulations →
`skills/simulations/SKILL.md`; anti-goals → `skills/theory-devils-advocate/SKILL.md`.

### Commit to framework (.claude/rules/)

**Framework rules** — Generic research protocols:
- plan-first-workflow.md, quality-gates.md, quality-philosophy.md
- orchestrator-protocol.md, proof-protocol.md, verification-protocol.md
- code-paper-package-alignment.md, multi-package-coordination.md
- constitution-alignment.md, session-logging.md, session-notes.md

**Criteria:**
- Applicable to ≥3 project types (methods, applied, grants, teaching)
- Not domain-specific (not "cancer trials protocol" but "data ethics")
- Not institution-specific (not "RAND IRB" but "IRB protocols")
- Useful to >50% of users

### Keep in project repo (.claude/rules/ in project fork)

**Project-specific rules** — Domain or institutional protocols:
- Domain-specific: data-ethics-cancer-trials.md, fmri-preprocessing.md, survey-methods.md
- Institutional: rand-irb-protocol.md, harvard-o2-computing.md
- Funder-specific: nih-rigor-reproducibility.md, nsf-broader-impacts.md
- Experimental: trying-new-workflow.md (might become framework later)

**Benefits:**
- Framework stays focused on universal patterns
- Projects get domain-specific guidance they need
- Can promote to framework if useful to 3+ projects

**Structure in project:**
```
project/
├── .claude/
│   ├── rules/
│   │   ├── plan-first-workflow.md       # Framework (copied from template)
│   │   ├── quality-gates.md             # Framework (copied from template)
│   │   ├── data-ethics-protocol.md      # Project-specific (created)
│   │   └── cancer-trials-reporting.md   # Project-specific (created)
│   └── skills/
│       ├── review-paper/                # Framework (copied)
│       └── local/
│           └── ctgov-submission/        # Project-specific
```

### Decision Framework: 3 Questions

**1. How many project types benefit?**
- ≥3 types → Framework rule
- 1-2 types → Project-specific, might promote later
- Single project → Definitely project-specific

**2. Is it domain-neutral?**
- Domain-neutral (quality gates, plan-first) → Framework
- Domain-specific (cancer trials, survey methods) → Project-specific
- Can be generalized with examples → Framework with domain examples

**3. Will new forks benefit immediately?**
- YES (every researcher needs it) → Framework
- NO (only relevant to specific field/institution) → Project-specific
- MAYBE (useful but niche) → Project-specific, promote if 3+ projects use it

**Example decisions:**

| Rule | Decision | Rationale |
|------|----------|-----------|
| data-ethics-protocol.md (generic) | Framework | Applies to any data analysis project, domain-neutral |
| data-ethics-cancer-trials.md | Project-specific | Cancer trials specific, CONSORT, trial registration |
| harvard-o2-slurm.md | Project-specific | Harvard-specific infrastructure |
| multi-package-coordination.md | Framework | Applies to methods projects with 2+ packages, domain-neutral |
| survey-weighting-protocol.md | Project-specific | Survey-specific, but might promote if 3+ survey projects |
| funder-budget-justification.md | Project-specific | Too variable across funders; grant-planning skill is framework |

### When to Promote from Project to Framework

**Promote when:**
1. Used in 3+ projects (proven useful)
2. Can generalize beyond original domain (with examples)
3. Fills gap in framework (not redundant with existing rules)
4. Maintainable (not too specific, won't need constant updates)

**Process:**
1. Identify rule in project repo that's been useful
2. Check if 3+ projects would benefit
3. Generalize: remove project-specific details, add domain examples
4. Propose addition to framework (via exploration/ document)
5. Add to framework template with `paths:` frontmatter
6. Update projects to use framework version

**Example promotion:**
```
Project rule:    global-scholars/.claude/rules/multi-package-coordination-optimaltrees.md
                 ↓ (used in 3 projects, can generalize)
Framework rule:  agent-assisted-research-meta/.claude/rules/multi-package-coordination.md
                 (generic guidance + global-scholars as example)
```

---

## Memory: Two Tiers

### MEMORY.md (root, committed)

**Purpose:** Learnings that apply across your workflow and project types.

**What goes here:** [LEARN:workflow], [LEARN:design], [LEARN:documentation], [LEARN:quality], [LEARN:governance], etc. — patterns that help in any project (e.g. spec-then-plan reduces rework; 80/90/95 thresholds).

**Size:** Keep under **200 lines** so it stays usable in context. This is the canonical cap —
see `memory-curation.md` §"Size Limit" for why 200 and not 80/100.

### .claude/state/personal-memory.md (gitignored)

**Purpose:** Machine-specific and private learnings.

**What goes here:** Local paths, tool quirks, machine-specific LaTeX or R setup, personal quality thresholds for specific project types.

---

## Template vs Working Project: Where Meta-Development Lives

**This repository is a TEMPLATE.** It's designed to be forked clean, not to accumulate project-specific artifacts.

### Two Types of Work

#### 1. User Project Work (After Forking)

When you fork this template for a research project:
- Plans → `quality_reports/plans/`
- Session logs → `quality_reports/session_logs/`
- Specs → `quality_reports/specs/`
- Session notes → `session_notes/`
- Full workflow protocol applies

**Purpose:** Track your research project development.

#### 2. Meta-Development Work (Improving This Template)

When improving the framework itself:
- Analysis and design → `explorations/YYYY-MM-DD_description.md`
- Plans can be inline in exploration documents
- Git commits document major changes
- No accumulation in `quality_reports/` (keeps template clean)

**Purpose:** Keep template pristine for new forks.

**Examples of meta-work:**
- Architecture refactoring (like 2026-03-31 three-tier model)
- Project analysis (surveying how framework is used)
- Adding new skills, rules, or templates
- Updating documentation

**Why separate?** If quality_reports/ accumulated meta-development logs, every fork would inherit irrelevant history. By using explorations/ for meta-work, forks start with a clean template.

### Historical Inconsistency Note

`quality_reports/session_logs/2026-03-06_skills-refactoring.md` (on the `archive/meta-development` branch) is meta-work that was placed in quality_reports/ before this policy was formalized. Future meta-work uses explorations/.

---

## Dogfooding: Framework Improvements, Not Daily Research

**Meta-project development follows framework SPIRIT, not letter:**

- **Plan-first spirit:** Major changes have documented rationale (in explorations/ or git commits)
- **Quality verification:** Changes are tested and documented
- **Constitution alignment:** Framework improvements align with research constitution
- **No quality_reports/ accumulation:** Keeps template clean for forks

**User projects follow framework LETTER:**
- Full plan-first workflow with quality_reports/plans/
- Session logs in quality_reports/session_logs/
- Quality gates enforced
- Session notes updated

**Why the distinction?** Template development has different needs than research projects. The framework exists to serve research, not to serve itself with bureaucracy.

---

## Context Architecture: Three-Tier Loading Model

**See:** `.claude/ARCHITECTURE.md` for full details

**Purpose:** Minimize context confusion by loading only essential guidance at startup and loading task-specific protocols on demand.

### Tier 1: Always-On (Startup Load)

**Criteria:**
- Needed in >80% of sessions
- Affects decision-making across all task types
- Core workflow guidance (plan-first)
- Quick reference material

**What goes here:**
- CLAUDE.md (reduced to essentials)
- plan-first-workflow.md (always needed)
- MEMORY.md (curated, <200 lines — canonical cap, see `memory-curation.md`)

**Token budget:** ~1,830 tokens (down from ~7,045 tokens)

### Tier 2: On-Demand Load

⚠️ **CORRECTED 2026-08-13.** This section previously read "Tier 2: Path-Conditional" and
instructed authors to gate rules with `paths:` frontmatter. **That mechanism does not exist in
omo/OpenCode.** `paths:` is a Claude Code feature; omo has no auto-discovery of
`.claude/rules/` at all and no multi-file rule convention. This document is what told the
framework to build a path-conditional tier in the first place, so the error propagated widely —
it is corrected here at the source.

**Consequence:** in omo a rule file is never loaded by the runtime. It loads only if something
instructs an agent to read it. A rule with `paths:` frontmatter is therefore either inert (omo)
or path-gated (Claude Code) depending on runtime — never reliably both. Existing `paths:`
frontmatter is harmless and is retained for Claude Code, but **it must not be treated as a
loading mechanism.**

**Criteria** (unchanged — the content classification was right, only the delivery was wrong):
- Needed only for specific file types or task types
- Detailed protocols (not quick reference)
- Can be large (>500 words)
- Domain-specific (R, LaTeX, proofs, etc.)

**The two mechanisms that actually deliver on-demand content:**

| Mechanism | Where | Loads in | Use for |
|---|---|---|---|
| **Skill** (`.claude/skills/<name>/SKILL.md`) | global `~/.claude/skills/` | omo **and** Claude Code | Anything with a procedure. The only genuine dual-runtime lazy load. |
| **Imperative rule index** | §11 of `~/RAND/AGENTS.md` (canonical: `meta-spec/WORKSPACE_AGENTS.md`) | omo (always-on prose) | Routing to a rule file by task shape |

**For genuinely load-bearing content, prefer rule → skill over rule → index.** Skills
auto-discover; the index is prose an agent may or may not act on.

**The index only works in the imperative voice.** Measured 2026-08-13:

| Framing | Read call? |
|---|---|
| "Before doing X you **MUST** first read `<path>`" | **yes** |
| "(see `<path>`)" | **no** |

A passive citation produces **zero** reads even when the citing file is in loaded context and
names the target by both name and path. Write every cross-reference imperatively; `(see …)` is
decoration.

**Token budget:** 0 at startup. A skill costs its own size when invoked; an index row costs one
line always-on plus the rule's size if the agent follows it.

### Tier 3: Skill-Internal (Zero Startup Cost)

**Criteria:**
- Skill needs it to execute without external loading
- Essential subset of full protocol (3-7 key points)
- Makes skill self-contained
- User might invoke skill before opening relevant files

**What goes here:**
- Protocol excerpts embedded in skill SKILL.md files
- Examples: constitution invariants in /review-paper, simulation invariants in /simulations

**Token budget:** 0 until skill invoked

### Decision Framework

**Should this be always-on?**
- YES if: needed in >80% of sessions, core workflow, quick reference
- NO if: task-specific, domain-specific, detailed protocol

**Should this be path-conditional?**
- YES if: detailed protocol, domain-specific, >500 words
- NO if: always needed or skill-specific

**Should this be embedded in skill?**
- YES if: skill needs it immediately, essential subset of full protocol
- NO if: full protocol always needed, not skill-specific

**Key insight:** @ references in CLAUDE.md load at startup (no lazy loading). Use `paths:` frontmatter for true on-demand loading.

---

## Amendment Process

When meta-governance needs to change:

1. Propose change in session log or plan with rationale.
2. Update this file after you approve.
3. Document with [LEARN:meta-governance] in MEMORY.md if it affects how you use the repo.

---

## Quick Reference

| Content type              | Commit? | Where                          |
|---------------------------|--------|---------------------------------|
| Workflow learnings        | Yes    | MEMORY.md                      |
| Machine-specific setup    | No     | .claude/state/personal-memory.md |
| Framework skills          | Yes    | .claude/skills/                |
| Institutional/private skills | No  | .claude/skills/local/          |
| Templates, rules, agents  | Yes    | templates/, .claude/rules/, .claude/agents/ |
| Plans, session logs (user projects) | Yes | quality_reports/        |
| Meta-development work     | Yes    | explorations/                  |
| Meta-spec (constitution, PROJECT_TYPES) | Yes | meta-spec/            |
| Local settings / state    | No     | .claude/state/, settings.local.json |
