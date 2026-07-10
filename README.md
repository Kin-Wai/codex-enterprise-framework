# Codex Enterprise Framework

> 面向 **PHP 微服务 / ERP 企业场景** 的 AI 开发规范框架。
> 适用于 Codex、Cursor、Claude Code、Gemini CLI 等 AI 编程环境。

---

## 它解决什么问题？

| 问题 | 方案 |
|------|------|
| AI 每次生成的代码风格不一致 | 用 `templates/` 固定设计、计划、Review 输出结构 |
| 多个微服务重复维护规则 | 用全局 `AGENTS.md` 做 Router，各项目只维护 `.codex/PROJECT.md` |
| AI 忽略 PHP/MySQL 旧版本限制 | 在 `PHP.md`、`DATABASE.md`、框架规范中显式声明兼容边界 |
| Review 漏掉事务、索引、MQ、权限 | 用 `REVIEW.md` 和 `templates/review.md` 做检查清单 |
| 项目上下文越写越长 | 全局规范一次安装，项目上下文只保留业务事实 |

---

## 当前版本

当前版本：`1.1.1`

已包含：
- Router：`global/AGENTS.md`
- 通用规范：Workflow、Language、Output、Git、PHP
- 框架规范：ThinkPHP、Hyperf
- 企业中间件规范：Database、Redis、RabbitMQ
- 质量规范：Review、Performance、Security
- 输出模板：Design、Plan、Review、Init Project
- Cursor 项目规则：`.cursor/rules/*.mdc`
- 安装脚本：支持全局安装和项目接入
- 上下文瘦身：默认只读 Router + PROJECT，领域规范按需加载

---

## 文件布局

```text
~/.codex/
├── AGENTS.md
├── WORKFLOW.md
├── LANGUAGE.md
├── OUTPUT.md
├── GIT.md
├── PHP.md
├── THINKPHP.md
├── HYPERF.md
├── DATABASE.md
├── REDIS.md
├── RABBITMQ.md
├── REVIEW.md
├── PERFORMANCE.md
├── SECURITY.md
└── templates/
    ├── design.md
    ├── plan.md
    ├── review.md
    └── init-project.md

你的业务项目/
├── .codex/
│   └── PROJECT.md
└── .cursor/
    └── rules/
        ├── 00-codex-agent.mdc
        ├── 01-project-context.mdc
        └── 02-output-quality.mdc
```

---

## 本地安装

### 1. 安装全局规范

```bash
cd /path/to/codex-enterprise-framework
bash scripts/setup.sh
```

安装目标：
- `~/.codex/*.md`
- `~/.codex/templates/*.md`

如果已有旧文件，脚本会备份到：

```text
~/.codex/backups/YYYYMMDD-HHMMSS/
```

### 2. 接入一个业务项目

```bash
cd /path/to/codex-enterprise-framework
bash scripts/setup.sh --project /path/to/your-business-project
```

脚本会创建或更新：

```text
/path/to/your-business-project/.cursor/rules/*.mdc
/path/to/your-business-project/.codex/PROJECT.example.md
```

如果你只想接入项目，不重复安装全局规则：

```bash
bash scripts/setup.sh --no-global --project /path/to/your-business-project
```

### 3. 验证安装

```bash
test -f ~/.codex/AGENTS.md
test -f ~/.codex/DATABASE.md
test -f ~/.codex/templates/init-project.md
```

---

## 初始化业务项目

在业务项目里，用 AI 执行：

```text
请读取 ~/.codex/templates/init-project.md。
按其中要求分析当前项目，只输出 .codex/PROJECT.md 内容，不要修改代码。
```

然后把输出保存为：

```text
你的业务项目/.codex/PROJECT.md
```

`PROJECT.md` 是每个项目唯一必须维护的项目级上下文，应该包含：
- 项目职责
- 技术栈版本
- 模块边界
- 数据库和表归属
- Redis / MQ 使用方式
- 外部依赖
- 特殊业务约束
- 测试和验证命令

---

## 日常使用方式

### Token 友好原则

这套框架不是让 AI 每次读取全部文件。推荐上下文策略：

```text
默认读取：
1. ~/.codex/AGENTS.md
2. 当前项目 .codex/PROJECT.md

按任务触发：
- 涉及 SQL / Migration → 内读 DATABASE.md
- 涉及 Redis / 缓存 / 锁 → 读 REDIS.md
- 涉及 MQ / 消费者 → 读 RABBITMQ.md
- 做 Code Review → 读 REVIEW.md
- 涉及性能 → 读 PERFORMANCE.md
- 涉及安全 / 权限 → 读 SECURITY.md
- 涉及框架实现 → 按 PROJECT.md 读 THINKPHP.md 或 HYPERF.md
```

日常提问可以加一句：

```text
请使用最小必要上下文，不要一次性读取全部规范文件。
```

### 新功能

```text
先读取 ~/.codex/AGENTS.md 和 .codex/PROJECT.md。
请使用最小必要上下文，不要一次性读取全部规范文件。
我要给订单模块增加取消订单功能。
请先输出设计方案和执行计划，不要直接改代码。
```

### 排查问题

```text
先读取项目规范。
请使用最小必要上下文，不要一次性读取全部规范文件。
订单列表接口变慢，请排查 SQL、N+1、缓存和外部依赖。
输出问题证据、修复方案、验证命令。
```

### Code Review

```text
请基于当前 diff 做 Code Review。
请使用最小必要上下文，只加载 Review 和本次 diff 涉及领域的规范。
按 ~/.codex/templates/review.md 输出，先列问题，再给总结。
重点检查事务、索引、PHP 7.4、MySQL 5.6、Redis、MQ、鉴权和敏感信息。
```

### 生成执行计划

```text
请基于当前设计，使用 ~/.codex/templates/plan.md 输出执行计划。
每一步写清楚文件、改动、验证命令和回滚方式。
```

---

## 工作原理

```text
用户提出需求
  │
  ▼
Cursor/Codex 读取项目规则
  │
  ▼
读取 ~/.codex/AGENTS.md
  │
  ▼
读取 .codex/PROJECT.md
  │
  ▼
按 Routing 加载最小必要领域规范
  ├── PHP / ThinkPHP / Hyperf
  ├── Database / Redis / RabbitMQ
  ├── Review / Performance / Security
  └── Git / Output / Workflow
  │
  ▼
使用 templates/ 输出设计、计划、Review
```

---

## 自定义扩展

新增规范：

```bash
touch ~/.codex/YOUR_RULE.md
```

然后在 `~/.codex/AGENTS.md` 的 Routing 表中添加对应领域。

建议原则：
- `AGENTS.md` 只做路由，不写具体规范。
- 具体规则放在独立文件，保持 Single Source of Truth。
- 项目差异写入业务项目 `.codex/PROJECT.md`，不要写回全局规范。

---

## 仓库结构

```text
codex-enterprise-framework/
├── global/
├── templates/
├── cursor/rules/
├── examples/
├── scripts/
├── docs/superpowers/plans/
├── CHANGELOG.md
├── VERSION
└── README.md
```
