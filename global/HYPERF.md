# Hyperf 开发规范

> Hyperf 框架专用开发规范，默认适配 Hyperf 2.x / PHP 7.4
> Version: 1.0.0

---

## 1. 目录结构

```text
app/
├── Controller/
├── Service/
├── Repository/
├── Model/
├── Request/
├── Middleware/
├── Listener/
├── Job/
├── Amqp/
└── Exception/
```

## 2. 分层职责

- Controller 只处理参数、鉴权上下文和响应转换。
- Request / Validator 负责入参校验。
- Service 负责业务编排、事务和领域规则。
- Repository 负责查询封装，不在 Service 中散落 ORM 查询。
- Model 只表达表结构、类型转换和关联关系，不写复杂业务。

## 3. 依赖注入

- 依赖通过构造函数注入，禁止在业务代码中手动 `new Service()`。
- 禁止滥用容器静态获取依赖，除非在框架生命周期入口处。
- 协程环境下不得把请求级状态保存在单例对象属性中。

## 4. 协程与连接池

- 外部 HTTP、Redis、MySQL 客户端必须使用协程安全客户端。
- 长耗时任务不得阻塞 Worker，使用队列或异步任务拆分。
- 连接池配置需要结合并发量、超时和下游容量评估。

## 5. 异常与响应

- 业务异常统一继承项目 BusinessException。
- Controller 不捕获通用异常，由全局异常处理器统一输出。
- 对外响应结构遵循 PROJECT.md 或共享库约定。

## 6. AMQP / Job

- 消费者必须手动 ACK，并实现幂等。
- Job 参数只传必要标识，不传大对象或敏感信息。
- 失败重试必须有最大次数，超过后进入死信或人工处理。

## 7. 配置

- 配置通过 `config/autoload` 和环境变量注入。
- 禁止在代码中硬编码域名、账号、密码、Token。
- 新增配置必须更新 `.env.example` 或项目配置说明。
