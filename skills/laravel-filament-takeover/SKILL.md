---
name: laravel-filament-takeover
description: Take over Laravel projects safely, especially when Filament admin panels, Sanctum auth, queued jobs, Eloquent models, and migration-heavy workflows are involved. Use when the stack is clearly Laravel or Laravel plus Filament.
---

# Laravel Filament Takeover

## Overview

Use this skill when a project is built on Laravel, especially if it also uses Filament for the admin panel. The goal is to recover context quickly, avoid breaking framework conventions, and make changes with evidence from routes, models, policies, migrations, config, and tests instead of guessing from folder names alone.

## When To Use

- The repository contains `artisan`, `composer.json`, `config/`, `routes/`, and `app/`.
- Filament resources, pages, widgets, or panels exist under `app/Filament/`.
- The task touches Eloquent models, migrations, jobs, policies, guards, queues, or admin CRUD flows.
- The user asks to take over a Laravel, Filament, or Sanctum-based project.

## When Not To Use

- The project is plain PHP with no Laravel conventions.
- The task is framework-agnostic and limited to one isolated language-agnostic file.
- The repository is only a frontend that consumes a Laravel API hosted elsewhere.

## Inputs

- `composer.json` and `composer.lock`
- `routes/web.php`, `routes/api.php`, `routes/console.php`
- `app/Models/`, `app/Http/`, `app/Policies/`, `app/Providers/`, `app/Services/`, `app/Jobs/`
- `app/Filament/` when Filament is present
- `config/*.php`, especially auth, queue, cache, broadcasting, Sanctum, and domain-specific config
- `database/migrations/`, `database/factories/`, and `database/seeders/`
- `resources/views/`, `resources/js/`, `resources/css/`, `vite.config.*`
- `phpunit.xml`, `tests/`, and project docs such as `docs/03_TECH_DESIGN.md`, `docs/04_API_SPEC.md`, `docs/05_DATA_MODEL.md`

## Process

1. **Confirm stack and boundaries.**
   - Read `composer.json` to identify Laravel version, Filament version, auth libraries, queue drivers, and test tooling.
   - Read `AGENTS.md` and project startup docs before making framework assumptions.
2. **Recover framework entrypoints.**
   - Map request entrypoints from `routes/web.php` and `routes/api.php`.
   - Map service bootstrapping from providers, middleware, guards, and config.
   - If Filament exists, map panel providers, resources, forms, tables, actions, and policies.
3. **Locate the real source of truth for behavior.**
   - For APIs: controller -> request validation -> service -> model -> policy -> test.
   - For Filament admin flows: resource/page/widget -> schema/action -> policy -> model -> test.
   - For queued or async behavior: dispatch site -> job -> service -> side effects.
4. **Check stateful infrastructure before edits.**
   - Identify database engine, migration history assumptions, queue mode, cache/session driver, and whether local/test overrides exist.
   - Flag destructive migration or seed assumptions before running commands.
5. **Implement the smallest aligned change.**
   - Keep controller code thin; prefer validation requests, services, policies, and models in their existing roles.
   - Preserve Laravel naming and file-placement conventions unless the task explicitly changes structure.
6. **Verify through Laravel-native paths.**
   - Prefer `php artisan test` or targeted test files when available.
   - Use narrower checks first: relevant feature/unit tests, route listing, config sanity, migration dry reasoning, then broader suite if needed.
   - If Filament UI behavior changes, verify the backing policy, schema, action, and persistence path all agree.
7. **Record framework-specific impact.**
   - Note changed routes, models, migrations, policies, jobs, config keys, or admin resources in handoff/report docs when relevant.

## Outputs

- Framework-aligned code changes in the correct Laravel layers.
- Verification evidence tied to tests, routes, policies, migrations, or Filament resources.
- Handoff notes that point to the exact framework entrypoints changed.

## Verification

- [ ] Laravel and package versions were confirmed from project files before editing.
- [ ] The change follows the existing Laravel layering instead of adding ad hoc logic.
- [ ] Route, policy, model, migration, and config impact were checked where applicable.
- [ ] Relevant tests or artisan-level verification were run, or the reason they could not be run was recorded.
- [ ] Filament admin changes were traced through resource schemas/actions and authorization boundaries when applicable.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Editing the wrong layer and bloating controllers | Trace controller/request/service/model boundaries before patching. |
| Breaking admin behavior by changing only a model or only a Filament schema | Verify both the resource schema/action layer and the persistence/authorization layer. |
| Running unsafe migrations casually | Inspect migration intent, database assumptions, and rollback path before execution. |
| Missing auth or policy impact | Check guards, middleware, policies, and Sanctum/auth config on every protected flow. |
| Treating queued jobs as synchronous business logic | Follow dispatch sites and queue configuration before assuming when side effects occur. |

## Handoff Notes

- Record which Laravel entrypoints were changed: routes, controllers, requests, services, models, policies, jobs, config, migrations, or Filament resources.
- Note any artisan commands, tests, or migrations that were run or intentionally deferred.
- Flag any environment assumptions such as SQLite-for-tests, queue driver expectations, or admin seed account requirements.
