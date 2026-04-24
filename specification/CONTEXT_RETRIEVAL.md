# Context Retrieval

这份规范定义 AI 在项目中“读取上下文”的最小充分原则。

目标不是让 AI 知道一切，而是让 AI 用最少的上下文拿到足够准确的事实。

核心原则：

- 先读入口，再读相关，再读深文档。
- 先拿索引，再拿细节，不要一上来读全量。
- 不是所有信息都应该进入长期交接和记忆文件。

## 1. 为什么需要这份规范

常见问题：

- 新会话一开始就把整个 `docs/`、大量历史文档、长 PRD 全读一遍，浪费上下文。
- 任务只改一个接口，却把整个项目所有文档重新扫描。
- 会话恢复时把历史流水账全部灌进上下文，反而丢失重点。
- 敏感内容被写进长期交接文件或技术笔记，增加泄露风险。

本规范用于解决这些问题。

## 2. 三层检索模型

默认按三层读取：

```text
L1 ENTRYPOINT -> L2 WORKING SET -> L3 DEEP CONTEXT
```

### 2.1 L1 EntryPoint

L1 是“当前会话必须先读的最小入口”。

典型包括：

- `AGENTS.md`
- `docs/00_AI_WORKBOOK.md`
- `HANDOFF.md`
- `docs/06_PROGRESS.md`
- `docs/08_TECH_NOTES.md`
- `git status`
- 最近 5 条 commit

### 2.2 L2 Working Set

L2 是“当前任务直接相关的工作集”。

只在开始具体实现前读取：

- 要改的文件
- 直接相关的测试
- 相关 API / 数据模型说明
- 最近相关变更记录
- 直接依赖的配置或契约文件

### 2.3 L3 Deep Context

L3 是“需要时才读的深层背景资料”。

例如：

- 历史 PRD
- 深度设计文档
- 历史归档
- 迁移映射文档
- 长篇背景记录

只有在这些场景才读取：

- L1/L2 无法解释当前行为
- 需要核对历史决策
- 需要排查老问题根因
- 用户明确要求查看历史背景

## 3. 默认读取顺序

### 3.1 日常任务

```text
AGENTS.md
-> docs/00_AI_WORKBOOK.md
-> HANDOFF.md
-> docs/06_PROGRESS.md
-> docs/08_TECH_NOTES.md
-> git status
-> current-task files/tests
```

### 3.2 中途接手 / 模型失忆

```text
AGENTS.md
-> docs/00_AI_WORKBOOK.md
-> HANDOFF.md or progress.md
-> docs/06_PROGRESS.md
-> docs/08_TECH_NOTES.md
-> git status
-> recent commits
-> working-set files
```

### 3.3 多项目工作区

```text
workspace AGENTS.md
-> docs/WORKSPACE_PROJECT_MAP.md
-> docs/systems/<system>.md
-> target project AGENTS.md
-> target project docs/00_AI_WORKBOOK.md
-> target project HANDOFF.md
```

## 4. Progressive Disclosure 规则

优先使用“渐进式披露”而不是一次性读满：

1. 先读目录、索引、摘要。
2. 确认哪个文档真正相关。
3. 再读相关段落或相关文件。
4. 最后才读完整深文档。

坏做法：

- 每次都通读整个 `docs/`
- 每次恢复都重扫所有历史归档
- 为了“多了解一点”而把不相关文档全部加载

## 5. 工作记忆与长期记忆

### 5.1 会话临时信息

只对当前会话有用，不必长期保存：

- 临时假设
- 临时 grep 结果
- 中间排查草稿

### 5.2 项目可恢复状态

必须写入文件：

- 当前阶段
- 当前任务
- 已完成 / 未完成
- 验证结果
- 阻塞
- 下一步建议

### 5.3 不应落盘的敏感信息

不应进入长期交接或记忆文件：

- 真实密码
- API key
- token
- 私钥
- 客户数据
- 生产库连接信息
- 个人隐私信息

如果必须记录，只记录获取方式、脱敏标识或环境说明，不记录真实值。

## 6. 隐私标记建议

如果一个项目需要更细粒度的“不要进入长期记忆”边界，可以在项目文档中约定：

```text
<private>
这里的内容不能写入 HANDOFF、WORK_REPORT、progress、docs/08_TECH_NOTES 或其他长期记忆文件。
</private>
```

看到 `<private>` 标记时，AI 应把它视为“可读但不可长期记录”的内容。

## 7. 冲突处理

如果不同来源冲突，按优先级处理：

1. 用户当前明确指令
2. 当前项目 `AGENTS.md`
3. 当前项目 `docs/00_AI_WORKBOOK.md`
4. `HANDOFF.md`
5. `docs/08_TECH_NOTES.md`
6. 当前代码和测试
7. 历史归档

冲突必须明确说明，不要静默选边。

## 8. 验收标准

- [ ] 先读了 L1 入口文件
- [ ] 没有无理由通读所有深度文档
- [ ] 当前任务所需的 L2 工作集已读取
- [ ] 敏感信息没有写入长期状态文件
- [ ] 在需要时才读取 L3 深层上下文
