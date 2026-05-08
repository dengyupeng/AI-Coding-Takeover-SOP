---
name: database-migration
description: Manage database schema migrations safely, including versioning, rollback, data integrity checks, and zero-downtime strategies. Use when adding/altering tables, columns, indexes, or performing data migrations.
---

# Database Migration

## Overview

Use this skill to ensure database schema changes are safe, versioned, reversible, and do not cause data loss or downtime. Every migration must be planned, reviewed, tested, and recorded.

## When To Use

- Adding/altering/removing tables, columns, constraints, or indexes.
- Data migrations: transforming, backfilling, or cleaning existing data.
- Schema versioning: creating or applying numbered migration files.
- Multi-environment schema synchronization (dev/staging/production).
- Rollback planning: preparing reversal scripts for each migration.
- Database refactoring: splitting/merging tables, denormalizing.

## When Not To Use

- Read-only queries or data analysis with no schema changes.
- Configuration changes that don't alter database structure.
- Pure documentation or reporting tasks.
- Local disposable databases where schema isn't shared.
- ORM model definition changes without corresponding migration files.

## Inputs

- Current database schema (DDL, ERD, or migration history).
- Migration framework and conventions in use (Flyway, Alembic, Sequelize, etc.).
- Target schema changes specified in the task.
- `specification/PERMISSIONS_AND_SAFETY.md` for environment isolation rules.
- Existing data volume and constraints.

## Process

1. **Assess Impact**: Identify which tables, columns, and indexes will change. Estimate data volume affected.
2. **Check Compatibility**: Verify the change is backward-compatible. Additive changes (new columns, new tables) are safer. Destructive changes (DROP, RENAME) require extra care.
3. **Plan Rollback**: For every `up` migration, write a corresponding `down`/revert migration. If not possible, document why.
4. **Write Migration**: Create versioned migration file(s) following project conventions:
   - Timestamp or sequential version number.
   - Descriptive name (e.g., `V003__add_user_preferences.sql`).
   - Both `up` and `down` in the same or paired file.
5. **Data Safety Check**:
   - For `ALTER TABLE ... ADD COLUMN`: use `IF NOT EXISTS` where supported, provide a safe default.
   - For `DROP COLUMN`/`DROP TABLE`: first deprecate, then drop in a separate migration after confirming no dependencies.
   - For data migrations: always run in a transaction with a `ROLLBACK` on error.
6. **Test Locally**: Run migration against a copy of production-like data. Verify no data loss.
7. **Zero-Downtime Checklist** (for production-critical tables):
   - Avoid long-held table locks. Use `ALGORITHM=INPLACE, LOCK=NONE` (MySQL) or `CONCURRENTLY` (PostgreSQL) where applicable.
   - Consider online schema change tools (gh-ost, pt-online-schema-change) for large tables.
8. **Record**: Document the migration in `WORK_REPORT.md`, including the migration file name, purpose, rollback plan, and verification result.

## Outputs

- Migration file(s) with `up` and `down`/revert scripts.
- Migration summary in `WORK_REPORT.md`.
- Rollback instructions if applicable.

## Verification

- [ ] Migration file(s) created with valid version numbers and naming conventions.
- [ ] `up` and `down`/revert scripts both exist and are tested.
- [ ] Migration ran successfully against a test database with production-like data.
- [ ] No data loss detected after running `up` and `down` round-trip.
- [ ] Zero-downtime considerations documented for production tables.
- [ ] Risk classification recorded in `WORK_REPORT.md`.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Missing rollback script | Always write `down` alongside `up`. |
| Data loss from DROP without deprecation | Mark deprecated first, drop in a separate migration. |
| Production downtime from long-locked migration | Use online schema change tools for large tables. |
| Migration applied to wrong environment | Verify `ENVIRONMENT` variable before applying. |
| Orphaned foreign keys | Check referential integrity before and after migration. |

## Handoff Notes

- Record migration file names, their purpose, and rollback plan.
- Note any manual steps required (e.g., online schema change coordination).
- Flag if the migration requires out-of-band execution (separate from app deploy).
