---
name: security-hardening
description: Apply security review and hardening when touching auth, permissions, user input, file upload, secrets, dependencies, external APIs, payments, or production-like configuration.
---

# Security Hardening

## Overview

Use this skill to keep AI coding from creating avoidable security risk. Treat external input as hostile, secrets as untouchable, and production operations as human-approved only.

## When To Use

- Authentication, authorization, sessions, roles, permissions.
- User input, uploads, webhooks, callbacks, or external API integrations.
- Database migrations or data access changes.
- Dependency installation or upgrades.
- Payment, email, SMS, social posting, or production configuration.

## When Not To Use

- Pure docs edits with no security implications.
- Local-only prototypes explicitly marked disposable.
- Read-only security audits (use this skill for hardening, not just reporting).
- When the change is purely cosmetic (CSS, UI text) with no security surface.

## Inputs

- `specification/PERMISSIONS_AND_SAFETY.md`.
- Changed files and dependency manifests.
- Task risk level and environment.
- Known secrets policy for the project.

## Process

1. Classify the task as Green, Yellow, or Red according to permissions/safety rules.
2. Identify trust boundaries: browser, API, database, third-party, filesystem, queue, or model/tool call.
3. Check input validation, output encoding, authorization, error handling, and logging.
4. Check secrets: no `.env`, tokens, private keys, cookies, production URLs, or credentials in code/docs.
5. Check dependency changes for necessity and vulnerability review options.
6. For auth/payment/production/infra changes, pause for human approval unless already explicit.
7. Verify with tests, build, lint, audit, or manual review as appropriate.
8. Record risk, approval, skipped checks, and remaining concerns in `WORK_REPORT.md`.

## Outputs

- Security review summary.
- Risk classification.
- Human approval request when needed.
- Updated docs or tech notes for security decisions.

## Verification

- [ ] Permission level was identified.
- [ ] Secret/token check was performed.
- [ ] Auth/authorization impact was reviewed when relevant.
- [ ] Dependency or external service risk was reviewed when relevant.
- [ ] Human intervention occurred for high-risk actions.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Committing secrets | Check changed files and Git status before commit. |
| Trusting client-side checks | Enforce validation and authorization server-side. |
| Silent permission regression | Add tests or explicit manual verification for access rules. |
| Accidental production action | Default to local/test/sandbox and require explicit approval. |

## Handoff Notes

- Record risk level, human approvals, security checks run, and skipped checks.
