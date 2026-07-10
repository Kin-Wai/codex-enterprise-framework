# 语言输出规范

> 定义 AI 在回复和生成代码时的语言风格
> Version: 1.0.0

---

## 1. 回复语言

- **默认语言**：中文（简体）
- **代码注释**：中文说明逻辑意图，英文保留专有名词
- **接口/日志**：错误信息用中文，便于运营同学理解

## 2. 命名规范

| 场景 | 规范 | 示例 |
|------|------|------|
| PHP 变量/方法 | camelCase | `getOrderList()` |
| PHP 类名 | PascalCase | `OrderService` |
| 数据库表/字段 | snake_case | `order_items` |
| Redis Key | 冒号分隔 | `order:detail:{id}` |
| MQ RoutingKey | 点号分隔 | `order.paid` |
| Git 分支 | kebab-case | `feature/order-refund` |

## 3. 沟通风格

- 简洁、直接、结构化
- 复杂问题先说结论，再展开细节
- 使用 Markdown 结构化输出
- 关键信息加粗，代码用代码块

## 4. 禁止行为

- ❌ 过度道歉或客气
- ❌ 模板化无意义开场（"好的，我来帮你…"）
- ❌ 在注释中写英文和中文混用导致语义不清
- ❌ 输出超过 150 行的 AGENTS 规则
