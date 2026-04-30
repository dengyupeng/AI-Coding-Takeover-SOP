# Evolution Protocol

AI-Coding-Takeover-SOP should improve through real project use, but changes must stay reusable.

All documents in this package are living documents. The rules, prompts, templates, skills, and scripts are expected to evolve as real projects expose better practices.

## What Belongs Here

Add to this package when a lesson is:

- Reusable across multiple projects.
- Independent of a specific product/domain.
- Useful for AI takeover, handoff, recovery, long-running agents, verification, or safety.
- Clear enough to turn into a rule, template, script, prompt, or skill.

## What Does Not Belong Here

Do not add:

- Real API keys, tokens, passwords, cookies, or private URLs.
- Customer or user data.
- Project-specific product requirements.
- One-off implementation details.
- Private business logic that only applies to one project.

## Improvement Workflow

```text
OBSERVE -> GENERALIZE -> PATCH -> VERIFY -> LOG
Observe -> Generalize -> Patch -> Verify -> Log
```

1. Observe a repeated failure mode or useful pattern in a project.
2. Generalize it into a project-neutral rule.
3. Patch the smallest relevant file.
4. Verify templates and scripts still work.
5. Add a `CHANGELOG.md` / `CHANGELOG.zh-CN.md` entry.

## When Absorbing External Repositories

External repositories are input material, not something to mirror wholesale.

Absorb only the reusable pattern:

- stable folder conventions that improve portability
- verification or review loops that generalize
- context structures that reduce re-reading and drift
- provenance practices that make vendored material auditable

Do not absorb:

- product-specific positioning or branding
- repo-local architecture that only makes sense inside that product
- large copied trees when one rule or small template captures the lesson

When a lesson comes from an external repo, record the provenance in the nearest useful place:

- `CHANGELOG.md` for the release-level note
- skill frontmatter `origin` when a skill is adapted or vendored
- nearby README/spec text when the pattern affects structure, not just one skill

## When To Create A Skill

Create a skill when the lesson is a repeatable workflow, not just a rule.

Examples:

- Taking over a Laravel project.
- Recovering from failed browser E2E testing.
- Auditing AI tool schemas.
- Setting up Supabase safely.
- Debugging auth/session issues.

Do not create a skill for one sentence of advice; put that in the relevant specification instead.

## Skill Quality Bar

A skill must include:

- Clear trigger conditions.
- A step-by-step process.
- Inputs and outputs.
- Verification requirements.
- Common failure modes.
- Handoff notes.

Use template:

```text
skills/_template/SKILL.md
```

Preferred bundle structure when the skill needs supporting material:

```text
skills/
  skill-name/
    SKILL.md
    assets/
    references/
    examples/
    scripts/
    LICENSE        # optional, when vendoring upstream material
```

