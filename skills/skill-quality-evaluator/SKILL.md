---
name: skill-quality-evaluator
description: Evaluate and optimize SKILL.md files using an 8-dimension rubric (structure + effectiveness). Use when user mentions "评估skill", "skill评分", "优化skill", "skill质量", "skill怎么样", "提升skill质量", "skill review".
origin: darwin-skill
---

# Skill Quality Evaluator

Evaluate SKILL.md files using a structured 8-dimension rubric, then optionally run an optimization loop to improve weak skills.

## When To Use

- User asks to evaluate or score a skill
- User asks to optimize or improve a skill
- A skill is underperforming or producing poor AI behavior
- Before adding a new skill to the SOP, to validate quality

## When Not To Use

- For one-off prompts that don't have a SKILL.md
- When the skill is actively being written for the first time (evaluate after first draft)

## Inputs

- Target `SKILL.md` file path(s)
- (Optional) Test prompts for effectiveness evaluation
- (Optional) Baseline output for comparison

## Evaluation Rubric (8 Dimensions, Total 100)

### Structural Dimensions (60 points) — Static Analysis

| # | Dimension | Weight | Scoring Criteria |
|---|-----------|--------|------------------|
| 1 | **Frontmatter Quality** | 8 | `name` valid, `description` includes what/when/trigger words, ≤1024 chars |
| 2 | **Workflow Clarity** | 15 | Steps clearly numbered, each step has defined input/output, no ambiguity |
| 3 | **Boundary Conditions** | 10 | Handles exceptions, has fallback paths, error recovery documented |
| 4 | **Checkpoint Design** | 7 | User confirmation before critical decisions, prevents runaway execution |
| 5 | **Instruction Specificity** | 15 | No vague language, includes concrete parameters/formats/examples |
| 6 | **Resource Integration** | 5 | References to scripts/assets use correct paths, all resources reachable |

### Effectiveness Dimensions (40 points) — Requires Testing

| # | Dimension | Weight | Scoring Criteria |
|---|-----------|--------|------------------|
| 7 | **Overall Architecture** | 15 | Structure is well-organized, no redundancy or gaps, consistent with SOP ecosystem |
| 8 | **Measured Effectiveness** | 25 | Test-prompts produce output matching the skill's claimed capabilities; baseline comparison shows improvement |

### Scoring Rules

- Dimensions 1–7: Score 1–10 each, multiply by weight → dimension score
- Dimension 8: Run 2–3 test prompts, score 1–10 based on output quality
- **Total = Σ(dimension_score × weight) / 10**, max 100
- An improved version must score **strictly higher** than the baseline to be kept

## Process

### Phase 1: Baseline Evaluation

```
for each skill:
  1. Read SKILL.md in full
  2. Score dimensions 1-7 (with brief rationale per dimension)
  3. If test-prompts.json exists:
       - Run test prompts (with skill vs baseline)
       - Score dimension 8
     else:
       - Note "dimension 8: skipped (no test prompts)"
  4. Compute weighted total
  5. Record to results table
```

Show results table before proceeding:

```
┌──────────────────────────┬───────┬──────────────┬──────────────┐
│ Skill                    │ Score │ Structural    │ Effectiveness│
├──────────────────────────┼───────┼──────────────┼──────────────┤
│ example-skill           │ 72    │ Weak on #5    │ Not tested   │
└──────────────────────────┴───────┴──────────────┴──────────────┘
```

**Wait for user confirmation** before entering optimization loop.

### Phase 2: Optimization Loop (Optional)

User confirms → optimize skills starting from lowest score.

```
for each skill (sorted by score ascending):
  round = 0
  while round < MAX_ROUNDS (default 3):
    round += 1

    # Step 1: Diagnose
    Find the lowest-scoring dimension

    # Step 2: Propose improvement
    Generate ONE specific change:
      - What to change (exact section/lines)
      - Why (which rubric dimension)
      - Expected score improvement

    # Step 3: Apply change
    Edit SKILL.md
    Git commit (message: "optimize {skill}: {summary}")

    # Step 4: Re-evaluate
    Re-score all dimensions

    # Step 5: Decide
    if new_total > old_total:
      status = "keep", update old_total
    else:
      status = "revert"
      git revert HEAD
      break  # skill at local optimum, move to next

  # Human checkpoint after each skill
  Show diff + score changes
  Wait for user OK before continuing to next skill.
```

### Phase 2.5: Exploratory Rewrite (Optional)

If hill-climbing fails for 2+ consecutive skills, propose a rewrite:

1. `git stash` the current best version
2. Rewrite SKILL.md from scratch (restructure, not just tweak)
3. Re-evaluate
4. Keep if rewrite scores higher, else `git stash pop`

**Must get user approval before executing rewrite.**

## Outputs

- Evaluation results table (per skill)
- Optimized SKILL.md files (if optimization run)
- Score change summary
- Git commit hashes for all retained improvements

## Verification

- [ ] Each dimension scored with rationale
- [ ] Total score computed correctly
- [ ] Improved version scores strictly higher than baseline
- [ ] All changes committed with clear messages
- [ ] Reverted changes are git-reverted (not force-reset)

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Scoring subjectively | Use rubric criteria exactly; show rationale per dimension |
| Over-optimizing structure, ignoring effectiveness | Dimension 8 carries 25% weight — prioritize test-prompts |
| Making multiple changes at once | One dimension per round; attribute improvement clearly |
| File size explosion | Reject if new file > 150% of original; trim redundancies |
| Self-scoring bias | Where possible, use subagent or human review for dimension 8 |

## Handoff Notes

- Record which skills were optimized and why
- Include before/after score table in handoff
- Note any skills that reached local optimum without significant improvement
- Save test-prompts.json alongside each evaluated skill for future regression testing
