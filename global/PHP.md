# PHP 编码规范

> 通用 PHP 编码规范，适用于所有框架（Hyperf / ThinkPHP / 原生）
> Version: 1.0.0

---

## 1. PSR 标准

- 遵循 PSR-4（自动加载）
- 遵循 PSR-12（代码风格）
- 遵循 PSR-3（日志接口）

## 2. 类型声明

```php
// PHP 7.4 兼容（不支持 union types）
public function getOrder(int $id): ?Order
public function list(array $filters): array

// 标量类型必须声明
private string $name;
private int $status;
private ?float $amount = null;
```

## 3. 异常处理

- 业务异常继承 `BusinessException`（统一错误码）
- Controller 层不 catch 异常，由全局异常处理器接管
- 外部调用必须 try-catch，做好降级

```php
// ✅ 正确
try {
    $result = $this->userRpc->getInfo($uid);
} catch (RpcException $e) {
    $this->logger->error('用户中心调用失败', ['uid' => $uid, 'error' => $e->getMessage()]);
    $result = null; // 降级
}
```

## 4. 日志规范

- 关键业务操作必须打日志（创建/修改/删除）
- 日志包含关键上下文：订单ID、用户ID、请求ID
- 禁止：循环中打日志
- 禁止：打印密码/密钥

```php
$this->logger->info('订单取消成功', [
    'order_id' => $orderId,
    'operator' => $uid,
    'reason' => $reason,
    'trace_id' => $this->request->getHeader('X-Trace-Id')[0] ?? '',
]);
```

## 5. 注释规范

```php
/**
 * 取消订单
 *
 * @param int $orderId 订单ID
 * @param int $uid 操作人ID
 * @param string $reason 取消原因
 * @return bool
 * @throws OrderStatusException 状态不合法时抛出
 */
public function cancel(int $orderId, int $uid, string $reason): bool
```

- 方法必须写 `@param` / `@return`（PHP 7.4 不支持原生类型 + nullable 以外的类型）
- 复杂逻辑写行内注释（解释 Why，不解释 What）

## 6. 禁止行为

- ❌ `var_dump` / `dd` / `print_r` / `exit` 遗留
- ❌ 全局函数内 new 对象（应使用 DI 注入）
- ❌ 静态方法内访问 `$_GET` / `$_POST`
- ❌ 直接 `echo` 输出（框架应统一响应格式）
- ❌ 超长方法（> 100 行拆分为多个方法）
- ❌ `empty()` 用于方法返回值判断（PHP 7.4 兼容性问题）

## 7. 依赖注入

- 所有依赖通过构造函数注入
- 禁止：`new Service()` 手动实例化
- 禁止：`app()` / `container()` 静态获取

```php
// ✅ 正确
class OrderService
{
    private OrderRepository $repository;
    private LoggerInterface $logger;

    public function __construct(OrderRepository $repository, LoggerInterface $logger)
    {
        $this->repository = $repository;
        $this->logger = $logger;
    }
}
```
