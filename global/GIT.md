# Git 安全规范

> 定义 Git 提交、分支、协作规范
> Version: 1.0.0

---

## 1. 分支策略

```
main          ← 生产环境，只接受合并
  ├─ release/*   ← 预发布
  ├─ develop     ← 开发主干
  │    └─ feature/*   ← 新功能
  │    └─ fix/*       ← Bug 修复
  └─ hotfix/*    ← 紧急修补（直接基于 main）
```

## 2. Commit Message

```
<type>(<scope>): <subject>

<body>
<footer>
```

### Type

| Type | 说明 |
|------|------|
| feat | 新功能 |
| fix | Bug 修复 |
| refactor | 重构 |
| perf | 性能优化 |
| style | 代码格式 |
| docs | 文档 |
| test | 测试 |
| chore | 构建/工具 |

### 示例

```
feat(order): 新增订单取消状态机

- 支持待支付/已支付/已发货三种状态取消
- 取消后自动触发退款流程

Closes #1234
```

## 3. 安全规则

- ❌ 禁止提交密码、密钥、Token、.env
- ❌ 禁止提交编译产物（vendor / node_modules）
- ❌ 禁止提交 IDE 配置（.idea / .vscode）
- ❌ 禁止提交大文件（>10MB）
- ✅ 必须配置 .gitignore
- ✅ 敏感信息使用环境变量

## 4. Merge 规则

- feature → develop：必须经过 Code Review
- develop → main：必须经过测试 + Review
- 禁止直接 push main 分支
- 合并使用 `--no-ff` 保留分支历史
