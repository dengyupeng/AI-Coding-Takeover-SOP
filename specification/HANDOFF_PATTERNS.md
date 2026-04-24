# Handoff Patterns

这份规范补充 `HANDOFF.md` 的使用边界。

`HANDOFF.md` 适合记录“当前项目现在处于什么状态”。  
但在长期协作里，还会出现更具体的交接场景：

- 一个任务从开发交给 QA。
- QA 打回任务，要求精准修复。
- 同一问题连续失败，需要升级。
- 一个阶段结束，要进入下一个阶段。
- 发生事故，需要结构化移交响应上下文。

这份文件定义这些高频交接模式。

## 1. 使用原则

- `HANDOFF.md`：项目当前总状态。
- `progress.md`：轮次级日志。
- 本文件中的模式：针对特定事件的结构化交接格式。

不要把所有内容都堆进 `HANDOFF.md`。

推荐做法：

- 日常会话切换：更新 `HANDOFF.md`
- 长时间运行轮次：更新 `progress.md`
- QA 打回 / 升级 / 事故 / 阶段门禁：按本文件格式写入对应记录，再在 `HANDOFF.md` 摘要同步

## 2. 标准任务交接

适用场景：

- 一个 agent 把任务交给另一个 agent
- 一个模型切换到另一个模型
- 一个小任务完成，等待下个环节接手

模板：

```markdown
# Task Handoff

## Metadata

- From:
- To:
- Date:
- Task ID:
- Priority:

## Context

- Project:
- Current phase:
- Current branch:
- Files involved:
- Dependencies:
- Constraints:

## What Was Done

- 

## What Needs To Happen Next

- 

## Acceptance Criteria

- [ ] 
- [ ] 

## Verification Evidence

- Command:
- Result:
- Manual/browser check:

## Risks / Open Questions

- 
```

## 3. QA 通过交接

适用场景：

- 一个任务已完成验证，需要通知编排者、人类或下一位 agent 可继续推进

模板：

```markdown
# QA Pass

## Task

- Task ID:
- Task description:
- Implementer:
- Reviewer / QA:
- Date:

## Decision

- Result: pass

## Evidence

- Verified criteria:
  - [x] 
  - [x] 
- Commands run:
  - 
- Manual/browser checks:
  - 

## Notes

- 

## Next Action

- Mark task complete and proceed to:
```

## 4. QA 打回交接

适用场景：

- QA、代码审查、浏览器验证或人工复测发现任务未达到验收标准

关键规则：

- 只列明确问题。
- 必须给证据。
- 必须指出影响文件或范围。
- 默认只修已列问题，不顺手扩 scope。

模板：

```markdown
# QA Fail

## Task

- Task ID:
- Task description:
- Implementer:
- Reviewer / QA:
- Attempt:
- Date:

## Decision

- Result: fail

## Issues

### Issue 1

- Severity:
- Expected:
- Actual:
- Evidence:
- Affected files:
- Fix guidance:

### Issue 2

- Severity:
- Expected:
- Actual:
- Evidence:
- Affected files:
- Fix guidance:

## Acceptance Criteria Status

- [x] Passed item:
- [ ] Failed item:

## Retry Rules

- Only fix the listed issues.
- Do not add unrelated features or refactors.
- Re-run verification before resubmitting.
```

## 5. 升级交接

适用场景：

- 同一问题连续失败
- 当前 agent 无法在边界内继续推进
- 需要更高权限、人工输入或重新拆任务

默认规则：

- 同一问题连续 3 次尝试仍未通过，应停止硬做，进入升级交接。

模板：

```markdown
# Escalation

## Task

- Task ID:
- Task description:
- Current owner:
- Escalated to:
- Date:
- Attempts used:

## Failure History

### Attempt 1
- What was tried:
- Result:

### Attempt 2
- What was tried:
- Result:

### Attempt 3
- What was tried:
- Result:

## Root Cause Analysis

- Suspected root cause:
- Why it remains blocked:
- Whether scope/task definition is wrong:

## Recommended Action

- [ ] Reassign
- [ ] Split into smaller tasks
- [ ] Change technical approach
- [ ] Request human input
- [ ] Defer

## Impact

- Blocked tasks:
- Timeline impact:
- Quality risk:
```

## 6. 阶段门禁交接

适用场景：

- 一个阶段完成，要不要进入下一个阶段
- 例如从 `PLAN -> BUILD`、`BUILD -> TEST`、`TEST -> SHIP`

模板：

```markdown
# Phase Gate Handoff

## Transition

- From phase:
- To phase:
- Gate owner:
- Date:
- Result: pass | fail

## Gate Criteria

| Criterion | Result | Evidence |
| --- | --- | --- |
|  | pass/fail |  |
|  | pass/fail |  |

## Carry Forward

- Documents:
- Constraints:
- Risks:

## Next Recommended Agents / Roles

- 
```

## 7. Sprint / 批次交接

适用场景：

- 一批任务结束
- 一段长运行会话结束
- 需要给人类汇报一个阶段性结果

模板：

```markdown
# Sprint Handoff

## Summary

- Sprint / batch:
- Date range:
- Goal:
- Planned items:
- Completed items:
- Deferred items:

## Quality Metrics

- First-pass success rate:
- Average retries:
- Verification coverage:

## Key Outcomes

- 

## Carryover

- 

## Improvements For Next Sprint

- 
```

## 8. 事故交接

适用场景：

- 线上异常
- 构建/部署事故
- 数据问题
- 安全事件

模板：

```markdown
# Incident Handoff

## Incident

- Severity:
- Detected by:
- Date:
- Current owner:
- Status:

## Description

- What happened:
- User/business impact:

## Timeline

- [time] event
- [time] event

## Actions Taken

- 

## Current State

- Systems affected:
- Temporary workaround:
- Suspected root cause:
- Next investigative step:

## Stakeholder Update

- Last update sent:
- Next update due:
```

## 9. 落地建议

推荐最小落地策略：

1. 项目根目录保留 `HANDOFF.md` 作为唯一总状态入口。
2. `progress.md` 保留轮次日志。
3. QA 打回、升级、事故等记录可以：
   - 写入 `docs/08_TECH_NOTES.md`
   - 或写入单独 `docs/handoffs/` 目录
4. 在 `HANDOFF.md` 中只保留摘要和下一步，不复制全部明细。

## 10. 与现有文件的关系

- `HANDOFF_TEMPLATE.md`：定义项目根目录 `HANDOFF.md`
- `WORK_REPORT_TEMPLATE.md`：面向人的汇报
- `AGENT_CONTINUITY.md`：定义什么时候必须交接、如何恢复
- 本文件：定义不同交接事件该怎么写

四者不要互相替代。
