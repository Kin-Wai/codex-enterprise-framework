# AI Workflow

> 定义 AI 在任务中的标准执行流程
> Version: 1.1.1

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
选择模板（design / plan / review）
    │
    ▼
执行 + 输出
    │
    ▼
Review 自身结果
```

## 分场景流程

### 开发新功能

1. 读取 PROJECT.md → 了解项目约束
2. 只读取任务涉及的对应规范（DB/Hyperf/Redis…）
3. 出设计 → 使用 templates/design.md
4. 出计划 → 使用 templates/plan.md
5. 编码 → 遵循当前规范
6. 自我 Review → 使用 templates/review.md

### Code Review

1. 读取 PROJECT.md → 了解业务上下文
2. 读取 REVIEW.md → 执行 Checklist
3. 出 Review 报告 → 使用 templates/review.md

### 排查问题

1. 读取 PROJECT.md → 确认模块职责
2. 按线索定位代码 / SQL / 日志
3. 输出问题分析 + 修复方案 + 预防措施

## 规范

- 任何修改前先确认项目约束（MySQL 5.6、PHP 7.4 等）
- 输出前自检：是否遵循了所有 Routing 中加载的规范
- 完成后清理：不遗留临时文件、调试代码
- 默认上下文只包含 AGENTS.md + PROJECT.md
- 禁止一次性读取全部规范文件
- 输出中说明本次实际读取的规范文件
