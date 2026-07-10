# 项目介绍

> `TERP-订单中心` | ERP 订单核心服务

**职责**：处理全平台订单生命周期管理，包括下单、支付回调、发货、退款、取消等核心流程。所有订单状态变更需经过状态机校验。

---

## 架构拓扑

```
                    ┌──────────┐
                    │ API 网关  │  <-- 统一入口 /api/*
                    └────┬─────┘
                         │
          ┌──────────────┼──────────────┐
          │              │              │
    ┌─────▼────┐  ┌─────▼────┐  ┌─────▼────┐
    │ 订单中心  │  │ 用户中心  │  │ 商品中心  │  <-- 业务服务
    └─────┬────┘  └──────────┘  └──────────┘
          │
    ┌─────▼────┐  ┌──────────┐  ┌──────────┐
    │ 支付中心  │  │ 库存中心  │  │ 物流中心  │  <-- 基础服务
    └──────────┘  └──────────┘  └──────────┘

┌──────────────────────────────────────────┐
│          共享层（hyperf-common + SDK）     │
└──────────────────────────────────────────┘
```

## 技术栈

| 组件 | 版本 | 备注 |
|------|------|------|
| **框架** | **Hyperf 2.2** | — |
| PHP | 7.4 | 不支持 8.0+ 新特性 |
| MySQL | 5.6 | 无 JSON、FULLTEXT、CTE、窗口函数 |
| Redis | 5.x | 缓存 + 分布式锁 |
| RabbitMQ | 3.8 | 异步解耦 |
| Nacos | 1.x | 配置中心 + 服务发现 |

## 服务依赖

| 调用方 → 被调用方 | 方式 | 接口 / RoutingKey | 超时/重试 |
|------------------|------|------------------|-----------|
| 订单中心 → 用户中心 | HTTP | `GET /api/user/info` | 3s / 重试1次 |
| 订单中心 → 库存中心 | MQ | `stock.deduct` | 手动ACK / 死信 |
| 订单中心 → 支付中心 | HTTP | `POST /api/pay/create` | 5s / 重试2次 |
| 订单中心 → 物流中心 | MQ | `logistics.ship` | — |

## 数据归属

| 表 | 所属服务 | 本服务访问方式 |
|----|---------|-------------|
| `orders` | 本服务 | 本地 MySQL |
| `order_items` | 本服务 | 本地 MySQL |
| `order_logs` | 本服务 | 本地 MySQL |
| `users` | 用户中心 | RPC 只读 |
| `products` | 商品中心 | RPC 只读 |
| `inventory` | 库存中心 | RPC + MQ |

## API 网关路由

| 路径 | 上游服务 | 鉴权 | 限流 |
|-----|---------|------|------|
| `/api/order/*` | 订单中心 | JWT | 100r/s |
| `/api/pay/*` | 支付中心 | JWT + 签名 | 50r/s |
| `/api/user/*` | 用户中心 | JWT | 200r/s |

## 共享库

| 包名 | 用途 |
|------|------|
| `hyperf-common` | 基础 DTO、统一异常、统一响应体 |
| `sdk-user-center` | 用户中心 HTTP 客户端 SDK |
| `sdk-payment` | 支付网关 SDK |
| `codex-logger` | 统一日志格式 + TraceID 注入 |
| `codex-validator` | 业务参数校验器 |

## 模块清单

| 模块 | 职责 |
|------|------|
| Order | 订单 CRUD + 状态机 |
| Payment | 支付回调对接 |
| Refund | 退款流程（原路退回） |
| Logistics | 物流单号同步 |
| Cancel | 订单取消 + 库存释放 |
| Sync | 外部 ERP 数据同步 |

## 数据库

**核心表**：`orders`, `order_items`, `order_logs`, `refund_requests`

**约束**：
- MySQL 5.6 限制：❌ 无 JSON → 冗余字段/单独表 / ❌ 无 FULLTEXT → LIKE + 索引 / ❌ 无 CTE
- 所有表 `ENGINE=InnoDB` + `utf8mb4`
- 大表（>100 万行）考虑分表

## Redis

| 用途 | Key 模式 | TTL |
|------|----------|-----|
| 订单缓存 | `order:detail:{id}` | 1h |
| 分布式锁 | `lock:order:cancel:{id}` | 10s |
| 限流 | `rate:order:create:{uid}` | 1s |
| 队列 | `queue:refund:retry` | — |

## MQ

| Exchange | RoutingKey | 说明 | 重试策略 |
|----------|-----------|------|---------|
| `order.direct` | `order.paid` | 支付完成 | 3次 + 死信 |
| `order.direct` | `order.cancelled` | 订单取消 | 3次 + 死信 |
| `order.direct` | `order.sync` | 同步至外部ERP | 5次 + 记录日志 |

## 部署单元

| 环境 | 镜像 | 端口 | 实例数 |
|------|------|------|--------|
| dev | `terp/order-center:dev` | 9501 | 1 |
| staging | `terp/order-center:staging` | 9501 | 2 |
| prod | `terp/order-center:${tag}` | 9501 | 4 |

## 目录结构

```
app/
├── Controller/       # 参数校验 + 调用 Service
├── Service/          # 业务逻辑
├── Repository/       # 数据访问层
├── Model/            # ORM
├── Job/              # 异步任务
├── Amqp/             # MQ 消费者
├── Aspect/           # AOP 切面
├── Exception/        # 业务异常
├── Listener/         # 事件监听
└── Middleware/       # 中间件
```

## 特殊约束

- ❌ 订单状态禁止直接 `UPDATE` → 必须通过 `OrderStatusService` 状态机
- ❌ 取消订单必须走状态机 + 幂等校验
- ❌ 禁止跨服务直接查询数据库（所有跨服务数据走 RPC/MQ）
- ✅ 所有对外接口必须有 `request_id` 防重
- ✅ 所有写操作必须有操作日志（`order_logs`）
- ✅ MQ 消费必须手动 ACK + 重试机制
- ✅ Repository 模式封装查询，Service 中不出现 `DB::` / `Model::query()`

## 编码规范

- PHP 通用规范 → `~/.codex/PHP.md`
- 本框架规范 → `~/.codex/HYPERF.md`
- PSR-4 / PSR-12
- Controller 只做参数校验 → 调用 Service
- Service 处理业务 → 调用 Repository
- Repository 封装 SQL / Model 操作
