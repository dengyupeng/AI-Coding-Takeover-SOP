# Technical Notes

## [YYYY-MM-DD] Initial AI Takeover Setup

**Problem**:

The project needs model-neutral AI takeover and recovery documents.

**Decision**:

Use `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, and `docs/00_AI_WORKBOOK.md` as the AI coordination entrypoints.

**Impact**:

All future AI sessions should restore context from files before editing code.

**Verification**:

Docs created.

**Next**:

Run project takeover inventory.

## [YYYY-MM-DD] Permission And Safety Boundaries

**Decision**:

AI must follow project permission boundaries, safety checks, acceptance gates, human intervention triggers, and environment isolation rules.

**Reason**:

AI coding takeover must be recoverable, auditable, and safe by default.

**Impact**:

High-risk operations require explicit human confirmation.

**Verification**:

Rules are documented in `AGENTS.md` and `docs/00_AI_WORKBOOK.md`.
