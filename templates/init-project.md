# 初始化项目 Prompt

> 将此 prompt 发给 AI 即可自动生成 PROJECT.md
> 文件位置: templates/init-project.md

---

```markdown
请分析当前项目，生成 .codex/PROJECT.md。

要求：
- 只基于项目中可见文件和命令输出，不要臆测。
- 无法确认的信息写“待确认”，并说明需要谁确认。
- 每个关键结论写明证据来源，例如 composer.json、README、config、migration、Dockerfile、.env.example。
- 不要修改代码，不要生成其他文件，只输出 PROJECT.md 内容。

优先检查：
- README / docs
- composer.json / composer.lock
- config / .env.example
- database / migration / sql
- Dockerfile / docker-compose / deploy
- app 目录结构
- queue / command / crontab / amqp / redis 相关配置

PROJECT.md 必须包含以下内容：

## 项目介绍
- 项目名称
- 职责/定位
- 所属领域（ERP / 订单 / 支付 …）

## 技术栈
- 框架及版本
- PHP 版本
- 数据库及版本
- Redis / 是否有
- MQ / 类型
- 其他中间件

## 模块清单
- 核心模块名称 + 职责

## 数据库
- 主要表清单
- 特殊约束（如 MySQL 5.6 无 FULLTEXT、无 JSON 等）
- 表归属（本服务 / 外部服务）

## Redis
- Key 命名前缀
- 使用场景
- TTL / 一致性策略

## MQ
- Exchange / Queue 命名规则
- 关键消息
- 重试 / 死信策略

## 外部依赖
- HTTP/RPC 服务
- SDK / Composer 包
- 超时 / 重试约定

## 目录结构

```
app/
├── Controller/
├── Service/
├── Repository/
├── Model/
└── ...
```

## 特殊约束
- PHP 版本限制
- 数据库限制
- 架构约定（如：禁止直接修改订单状态）
- 编码规范（已有或沿用）

## 验证命令
- 测试命令
- 静态检查命令
- 启动/路由检查命令

## 证据索引
- 结论：来源文件

## 质量要求
- 不要修改代码
- 不要生成其他文件
- 只输出 PROJECT.md 内容
```
