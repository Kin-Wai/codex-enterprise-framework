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

当前版本：`1.5.0`

已包含：
- Router：`global/AGENTS.md`
- 通用规范：Workflow、Language、Output、Git、PHP
- 框架规范：ThinkPHP、Hyperf
- 企业中间件规范：Database、Redis、RabbitMQ
- 质量规范：Review、Performance、Security
- 输出模板：Design Core、Design Extended、Handoff、Plan、Review、Init Project
- Cursor 项目规则：`.cursor/rules/00-codex-enterprise.mdc`
- 项目入口适配：`AGENTS.md`、`CLAUDE.md`、`GEMINI.md`
- 安装脚本：支持全局安装、项目接入和安全卸载
- 上下文瘦身：轻量 / 标准 / 完整三档模式，领域规范按需加载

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
    ├── design-extended.md
    ├── handoff.md
    ├── handoffs-index.md
    ├── plan.md
    ├── review.md
    └── init-project.md

你的业务项目/
├── AGENTS.md
├── CLAUDE.md
├── GEMINI.md
├── .codex/
│   ├── PROJECT.md
│   └── handoffs/
│       └── README.md
└── .cursor/
    └── rules/
        └── 00-codex-enterprise.mdc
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
/path/to/your-business-project/AGENTS.md
/path/to/your-business-project/CLAUDE.md
/path/to/your-business-project/GEMINI.md
/path/to/your-business-project/.cursor/rules/00-codex-enterprise.mdc
/path/to/your-business-project/.codex/PROJECT.example.md
/path/to/your-business-project/.codex/handoffs/README.md
```

升级旧项目时，脚本会备份并移除旧版 Cursor 三件套：

```text
.cursor/rules/00-codex-agent.mdc
.cursor/rules/01-project-context.mdc
.cursor/rules/02-output-quality.mdc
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
test -f ~/.codex/templates/design-extended.md
test -f ~/.codex/templates/handoff.md
```

### 4. 卸载

卸载会先备份再删除，只处理本框架明确安装的文件。

卸载全局规范：

```bash
bash scripts/setup.sh --uninstall
```

卸载项目接入：

```bash
bash scripts/setup.sh --project /path/to/your-business-project --uninstall
```

非交互环境可加 `--yes` 跳过确认：

```bash
bash scripts/setup.sh --uninstall --yes
bash scripts/setup.sh --project /path/to/your-business-project --uninstall --yes
```

卸载时会保留用户/业务内容：

```text
.codex/PROJECT.md
.codex/handoffs/
```

备份位置：

```text
~/.codex/backups/YYYYMMDD-HHMMSS/uninstall-global/
项目/.codex/backups/YYYYMMDD-HHMMSS/uninstall-project/
```

---

## AI 编程环境兼容性

不同 AI 工具读取项目规则的入口不同，本框架通过轻量适配文件兼容：

| 工具 | 默认入口 | 本框架安装内容 | 说明 |
|------|----------|----------------|------|
| Codex | `AGENTS.md` / `~/.codex/AGENTS.md` | `AGENTS.md` + 全局 `~/.codex/*.md` | 项目入口只做路由，核心规范在全局目录 |
| Cursor | `.cursor/rules/*.mdc` | `.cursor/rules/00-codex-enterprise.mdc` | Cursor 专用短入口，负责自动提示最小上下文加载策略 |
| Claude Code | `CLAUDE.md` | `CLAUDE.md` | 轻量入口，指向全局 Router 和 `.codex/PROJECT.md` |
| Gemini CLI | `GEMINI.md` | `GEMINI.md` | 轻量入口，指向全局 Router 和 `.codex/PROJECT.md` |

注意：`.cursor/rules/*.mdc` 只服务 Cursor。Codex、Claude Code、Gemini CLI 不会自动识别 Cursor rules，所以项目安装会额外生成对应入口文件。入口文件不会复制全部规范，只说明加载顺序和 token 预算。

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

轻量模式：
- 简单问答、小改动、解释代码 → 不读模板，不读额外规范

标准模式：
- 一般编码/排障 → 只读命中的 1-2 个领域规范

完整模式：
- 正式设计、执行计划、Code Review、上线方案 → 按需读模板和质量规范
- 复杂设计才继续读取 `templates/design-extended.md`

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

### 与 Superpowers 技能协作

本框架不修改插件缓存里的 skill 文件，而是在项目级规则中声明覆盖偏好，避免插件升级后丢失。

使用 `superpowers:brainstorming` 生成设计文档时：

```text
面向用户阅读的 Markdown 文档，文件名默认使用中文短标题。
示例：docs/superpowers/specs/2026-07-10-订单取消功能-design.md
```

进入实现阶段时：

```text
不要默认强制 TDD。
只有用户明确要求，或涉及支付、库存、余额、权限、数据迁移、核心状态流转等高风险变更时，才采用 TDD / red-green。
一般功能优先小步实现 + 最小必要验证。
```

### 任务交接

交接文档不是默认流程，只有用户明确要求时才生成。

会话结束前：

```text
这个会话要结束了，请按 ~/.codex/templates/handoff.md 生成交接文档。
保存到 .codex/handoffs/YYYY-MM-DD-task-slug.md，并更新 .codex/handoffs/README.md 索引。
```

新会话继续任务：

```text
请先读取 .codex/handoffs/README.md，找到对应任务交接文档。
然后读取该交接文档、~/.codex/AGENTS.md 和 .codex/PROJECT.md，再继续任务。
```

如果已知道具体文件，可以直接让 AI 读取：

```text
请先读取 .codex/handoffs/YYYY-MM-DD-task-slug.md，再继续上次任务。
```

建议：
- 一个任务一个交接文件，避免互相覆盖。
- 不要默认读取所有交接文档。
- 真实业务交接文档可能包含内部路径、分支名、未发布需求，是否提交 Git 由团队决定。

---

## 工作原理

```text
用户提出需求
  │
  ▼
AI 工具读取自己的项目入口
  ├── Codex: AGENTS.md
  ├── Cursor: .cursor/rules/*.mdc
  ├── Claude Code: CLAUDE.md
  └── Gemini CLI: GEMINI.md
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
  └── Git / Output / Workflow（仅在明确触发时）
  │
  ▼
必要时使用 templates/ 输出设计、计划、Review
  │
  ▼
用户明确要求时，读取或生成 .codex/handoffs/ 交接文档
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
├── adapters/
├── cursor/rules/
├── examples/
├── scripts/
├── docs/superpowers/plans/
├── CHANGELOG.md
├── VERSION
└── README.md
```
