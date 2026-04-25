---
name: spec-plan-from-source-docs
description: Analyze product/feature design documents in docs/source/ and generate SPEC.md, PLAN.md, and tasks.json with human confirmation gates. Use when starting a new project from existing PRD, product spec, or feature design documents.
---

# Spec & Plan from Source Documents

## Overview

Reads product/feature design documents from `docs/source/`, extracts project intent, scope, technical constraints, and success criteria, then generates the SPEC → PLAN → tasks.json pipeline artifacts. Two human confirmation gates ensure the AI's interpretation is correct before tasks are created.

This skill bridges the gap between "I have design documents" and "the AI can start executing tasks."

## When To Use

- New project initialized with `--source-docs` that has product/feature design documents in `docs/source/`.
- Existing project adding a major new feature where design documents have been placed in `docs/source/`.
- User says "I have product docs / design docs, analyze them and make a plan."

## When Not To Use

- Project already has a filled SPEC.md and PLAN.md — use the existing task execution flow.
- Source documents are rough ideas with no concrete requirements — ask the user to clarify requirements first.
- Existing project takeover where code already exists — use the standard takeover flow.
- Source documents are binary files, images, or PDFs that have not been converted to text/Markdown.

## Inputs

- Source documents in `docs/source/` (PRD, product spec, feature design, API contracts, user stories, etc.)
- `specification/SPEC_TEMPLATE.md` — the template to fill
- `specification/PLAN_TEMPLATE.md` — the template to fill
- `specification/TASKS_TEMPLATE.json` — the schema to follow for tasks.json
- `specification/ENGINEERING_RULES.md` — constraints on task granularity and implementation standards
- `specification/SOURCE_DOCS_ANALYSIS.md` — rules for analysis behavior and confirmation protocol
- Project-level `docs/01_PRODUCT_SPEC.md`, `docs/02_REQUIREMENTS.md`, `docs/03_TECH_DESIGN.md` — target files to populate from confirmed SPEC/PLAN (created by init script)

## Process

1. **Read all source documents.** Read every file in `docs/source/`. For each document, extract: stated objective, target users, functional requirements, non-functional requirements, tech stack mentions, constraints, open questions, and risks.

2. **Produce analysis summary.** Write `docs/source/ANALYSIS_SUMMARY.md` following the format defined in `SOURCE_DOCS_ANALYSIS.md`. List each source document, what it covers, what it leaves ambiguous, and any conflicts between documents.

3. **Draft SPEC.md.** Fill `SPEC_TEMPLATE.md` sections from the extracted information. Every requirement must cite which source document it comes from. Mark any section where source documents are insufficient with `[NEEDS CLARIFICATION: reason]`. Do not invent requirements beyond what source documents state.

4. **GATE 1 — SPEC Confirmation.** Present to the human:
   - The draft SPEC.md in full
   - A numbered list of assumptions made
   - Open questions that need human input
   - Document conflicts (if any)

   **Stop and wait for human confirmation.** The human may: confirm as-is, provide corrections, answer open questions, or request re-analysis. Do not proceed to step 5 until the human confirms.

5. **Draft PLAN.md.** After SPEC confirmation, fill `PLAN_TEMPLATE.md`. Break work into tasks following `ENGINEERING_RULES.md`:
   - Each task completable in a single session
   - Each task touches at most ~5 core files
   - Each task has verifiable acceptance criteria
   - Prefer vertical slices (end-to-end small features) over horizontal layers
   - Include implementation order with rationale
   - Include verification gates between task groups
   - Include rollback plan

6. **GATE 2 — PLAN Confirmation.** Present to the human:
   - The draft PLAN.md in full
   - Task count and estimated implementation order
   - Risk assessment per task
   - Any remaining open questions

   **Stop and wait for human confirmation.** The human may: confirm, adjust task granularity, change priorities, or request re-planning. Do not proceed to step 7 until the human confirms.

7. **Generate tasks.json.** From the confirmed PLAN.md, generate `tasks.json` following the full `TASKS_TEMPLATE.json` schema. Each task includes: id, title, description, status (pending), depends_on, priority, risk, permission_level, environment, requires_human, human_intervention triggers, acceptance criteria, verify steps, verification_evidence, acceptance_gate, commit message format, expected files, and notes.

8. **Fill project docs.** Populate `docs/01_PRODUCT_SPEC.md`, `docs/02_REQUIREMENTS.md`, and `docs/03_TECH_DESIGN.md` from the confirmed SPEC and PLAN content.

9. **Update state files.** Update `HANDOFF.md` with current phase, task source (tasks.json), and next recommended step. Update `WORK_REPORT.md` with the analysis work item.

10. **Commit.** Stage and commit all generated artifacts: `chore: generate spec, plan, and tasks from source documents`.

11. **Prompt for execution.** Tell the human:
    - tasks.json is ready with N tasks
    - To start execution, use the Long-Running Mode prompt or switch to the `autonomous-coding-loop` skill
    - Or trigger tasks manually one by one

## Outputs

- `docs/source/ANALYSIS_SUMMARY.md` — structured analysis of all source documents
- `SPEC.md` — filled project/feature specification
- `PLAN.md` — ordered implementation plan with verification gates
- `tasks.json` — machine-readable task queue ready for execution
- Updated `docs/01_PRODUCT_SPEC.md`, `docs/02_REQUIREMENTS.md`, `docs/03_TECH_DESIGN.md`
- Updated `HANDOFF.md`, `WORK_REPORT.md`

## Verification

- [ ] All files in `docs/source/` were read and appear in ANALYSIS_SUMMARY.md
- [ ] SPEC.md has no remaining `[NEEDS CLARIFICATION: reason]` markers after human review
- [ ] Every SPEC requirement cites a source document
- [ ] PLAN.md tasks are small enough for single-session completion
- [ ] tasks.json entries follow the full TASKS_TEMPLATE.json schema
- [ ] Human confirmed SPEC before PLAN was drafted (GATE 1 respected)
- [ ] Human confirmed PLAN before tasks.json was generated (GATE 2 respected)
- [ ] No source document content was silently ignored or invented

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| AI invents requirements not in source docs | Every SPEC item must cite which source document it comes from |
| AI skips ambiguous sections silently | Use `[NEEDS CLARIFICATION: reason]` markers; never fill with silent assumptions |
| Tasks are too large for single sessions | Follow ENGINEERING_RULES.md: max ~5 core files per task, vertical slices |
| Human confirmation is skipped | Process has explicit GATE 1 and GATE 2; tasks.json is not generated until both pass |
| Source documents conflict with each other | ANALYSIS_SUMMARY.md must list conflicts; human resolves at GATE 1 |
| Non-text source documents cannot be read | When Not To Use section excludes binary/image/PDF; instruct user to convert first |
| Generated tasks have no verification steps | TASKS_TEMPLATE.json schema requires verify and verification_evidence fields |

## Handoff Notes

- After tasks.json is confirmed and committed, the project is ready for task execution.
- The next agent should read `AGENTS.md`, then `SPEC.md`, `PLAN.md`, and `tasks.json`, then pick task 001.
- To start automated execution, use the Long-Running Mode prompt from `PROMPTS.md` or switch to the `autonomous-coding-loop` skill.
- Source documents in `docs/source/` are retained as reference — do not delete them.
- `ANALYSIS_SUMMARY.md` serves as the compressed representation of source documents for context recovery.
