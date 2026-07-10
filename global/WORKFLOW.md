# AI Workflow

> 定义 AI 在任务中的标准执行流程
> Version: 1.5.0

---

## 通用流程

```
接收任务
    │
    ▼
理解上下文（读取 PROJECT.md）
    │
    ▼
按 Routing 加载最小必要规范
    │
    ▼
按复杂度选择轻量 / 标准 / 完整模式
    │
    ▼
执行 + 输出
    │
    ▼
验证结果并简要说明
```

## 上下文模式

### 轻量模式

适用：简单问答、解释代码、小范围改动、定位文件。

- 默认只读取 AGENTS.md + PROJECT.md + 直接相关代码。
- 不读取模板，不输出长篇计划。
- 输出结论、关键依据和必要验证即可。

### 标准模式

适用：一般功能修改、排障、SQL/缓存/MQ 相关改动。

- 只加载任务命中的领域规范，通常不超过 1-2 个。
- 先给简短执行思路，再直接处理。
- 完成后说明验证命令；未验证时说明原因。

### 完整模式

适用：正式设计方案、执行计划、Code Review、上线/回滚方案、跨模块高风险改动。

- 按需读取 templates/design.md、templates/plan.md、templates/review.md。
- 只有复杂设计或上线方案才继续读取 templates/design-extended.md。
- 可以输出完整结构化文档。
- 需要明确列出风险、验证和回滚。

## 分场景流程

### 开发新功能

1. 读取 PROJECT.md → 了解项目约束
2. 只读取任务涉及的对应规范（DB/Hyperf/Redis…）
3. 小功能直接进入标准模式；高风险或跨模块功能进入完整模式
4. 只有用户明确要求时，才使用 templates/design.md 或 templates/plan.md
5. 设计/计划等用户阅读文档默认使用中文短文件名
6. 不默认强制 TDD；高风险变更或用户明确要求时才采用 TDD / red-green
7. 编码 → 遵循当前已加载规范
8. 自检关键风险，不默认套用完整 Review 模板

### Code Review

1. 读取 PROJECT.md → 了解业务上下文
2. 读取 REVIEW.md → 执行 Checklist
3. 用户要求正式报告时读取 templates/review.md；否则按问题严重级别简洁输出

### 排查问题

1. 读取 PROJECT.md → 确认模块职责
2. 按线索定位代码 / SQL / 日志
3. 输出问题分析 + 修复方案 + 预防措施

### 长任务交接

1. 只有用户明确要求时，才生成交接文档
2. 使用 templates/handoff.md 生成 `.codex/handoffs/YYYY-MM-DD-task-slug.md`
3. 如存在 `.codex/handoffs/README.md`，追加或更新索引
4. 不要默认读取全部交接文档；续接任务时只读用户指定文件，或先读索引再选择

## 规范

- 任何修改前先确认项目约束（MySQL 5.6、PHP 7.4 等）
- 输出前自检：是否遵循了所有 Routing 中加载的规范
- 完成后清理：不遗留临时文件、调试代码
- 默认上下文只包含 AGENTS.md + PROJECT.md
- 禁止一次性读取全部规范文件
- 只有用户要求或任务复杂时，才输出本次实际读取的规范文件
