# Source Docs Analysis

## Purpose

This specification defines how AI should analyze product, design, or feature source documents and turn them into structured implementation planning outputs.

The default pipeline is:

```text
SOURCE DOCS -> ANALYSIS SUMMARY -> SPEC -> PLAN -> tasks.json
```

## What Counts As Source Documents

These may be treated as source documents:

- PRDs
- product specifications
- feature design documents
- API contracts
- user story collections
- text wireframes
- data model notes
- technical proposal drafts

Unsupported formats:

- binary-only files
- images without extracted text
- PDFs that have not been converted to Markdown or plain text

## Storage Location

Source documents should be stored under `docs/source/`.

- `init-agent-project` with `--source-docs` / `-SourceDocs` copies inputs into `docs/source/`
- users may also place files there manually
- files under `docs/source/` are read-only inputs
- AI should not edit original source documents
- AI may create `docs/source/ANALYSIS_SUMMARY.md` as the only analysis-side output in that folder

## Required Analysis Summary Format

`docs/source/ANALYSIS_SUMMARY.md` should include:

```markdown
# Source Docs Analysis Summary

## Document List

| File | Type | Coverage | Gaps |
| --- | --- | --- | --- |

## Key Extraction

- Project goal:
- Target users:
- Core feature requirements:
- Non-functional requirements:
- Mentioned stack or platform constraints:
- Business or process constraints:
- Risks:

## Cross-Document Conflicts

- List explicit conflicts, if any

## Open Questions

- List information required by SPEC but not supplied by the source docs
```

## Core Rules

### Do Not Invent Requirements

Every requirement placed into SPEC must trace back to source documents.

If the AI believes a requirement is reasonable but the source documents do not actually state it, put it under Open Questions instead of silently adding it to SPEC.

### Mark Unclear Fields Explicitly

When the source documents do not contain enough information to fill a SPEC field, write:

```text
[NEEDS CLARIFICATION: reason]
```

Do not fill gaps with silent assumptions.

### Two Confirmation Gates

1. **SPEC Gate**
   The AI drafts `SPEC.md` and then stops for human confirmation.

   The review package must include:

   - the full SPEC draft
   - explicit assumptions
   - open questions
   - source-document conflicts, if any

   The AI may proceed only after confirmation or correction.

2. **PLAN Gate**
   After SPEC is approved, the AI drafts `PLAN.md` and then stops again for human confirmation.

   The review package must include:

   - the full PLAN draft
   - task breakdown logic
   - execution order and rationale
   - risk assessment

   The AI may generate `tasks.json` only after PLAN is approved.

## Task Granularity

Follow `ENGINEERING_RULES.md`:

- each task should fit within one session
- each task should touch a bounded working set
- each task should have verifiable acceptance criteria
- prefer thin vertical slices over broad layer-by-layer decomposition

## Execution Handoff

After `tasks.json` is generated, the AI should suggest one of these paths:

- use long-running mode to execute tasks one by one
- switch to the `autonomous-coding-loop` skill
- trigger the tasks manually one at a time

This specification covers analysis and planning output, not execution behavior.

## Optional Large-Change Output

If the approved work is large enough to span multiple implementation waves, the AI may also materialize a scoped change spec at:

```text
specs/change/YYYYMMDD-scope-name/spec.md
```

Use this only when the change needs deeper research, design rationale, file lists, or staged verification beyond what fits cleanly in `PLAN.md` and `tasks.json`.

Rules:

- `docs/03-08` remains the durable project-wide record
- `specs/change/.../spec.md` is a scoped working spec for one large change, not a replacement for the project docs system
- after implementation, push stable outcomes back into the canonical `docs/` files
