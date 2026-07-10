# ThinkPHP 开发规范

> ThinkPHP 框架专用开发规范（适用于 TP 5.x / 6.x）
> Version: 1.0.0

---

## 1. 目录结构

```
app/
├── controller/       # 控制器（小写目录，TP 规范）
├── model/            # 模型
├── service/          # 业务逻辑层（TP 无强制，团队约定）
├── validate/         # 验证器
├── middleware/       # 中间件
├── event/            # 事件
├── job/              # 队列任务
└── common.php        # 公共函数
```

## 2. Controller 规范

```php
// ✅ 正确
class OrderController extends BaseController
{
    protected OrderService $orderService;

    public function __construct(OrderService $orderService)
    {
        parent::__construct();
        $this->orderService = $orderService;
    }

    public function cancel($id)
    {
        $this->validate(request()->param(), [
            'id' => 'require|integer',
            'reason' => 'require|max:200',
        ]);

        $result = $this->orderService->cancel((int) $id, request()->param('reason'));
        return json($result);
    }
}
```

## 3. Service 层（团队约定）

- Controller 不写业务逻辑，委托给 Service
- Service 方法返回数组（统一格式：`['code' => 0, 'data' => ..., 'msg' => '']`）
- Service 调用 Model / 其它 Service

```php
class OrderService
{
    public function cancel(int $orderId, string $reason): array
    {
        $order = OrderModel::find($orderId);
        if (!$order) {
            return ['code' => 4001, 'msg' => '订单不存在'];
        }
        // ... 业务逻辑
        return ['code' => 0, 'data' => ['order_id' => $orderId]];
    }
}
```

## 4. Model 规范

- 不使用 TP 的 `Db` 类（使用 Model 封装）
- 必须定义 `$table` / `$pk`
- 关联查询使用模型关联方法

```php
class Order extends Model
{
    protected $table = 'orders';
    protected $pk = 'id';
    protected $autoWriteTimestamp = true;

    public function items()
    {
        return $this->hasMany(OrderItem::class, 'order_id');
    }
}
```

## 5. 禁止行为

- ❌ Controller 中直接 `Db::table()->select()`
- ❌ Model 中写业务逻辑
- ❌ 使用 `input()` / `request()->param()` 获取未验证的参数直接入库
- ❌ 在循环中执行 SQL 查询（N+1 问题）
- ❌ 全局函数内 `new Model()`（应使用依赖注入或单例）

## 6. 验证器

- 所有对外接口参数必须验证
- 复杂验证规则抽离到 Validate 类

```php
class OrderValidate extends Validate
{
    protected $rule = [
        'id' => 'require|integer|gt:0',
        'status' => 'require|in:0,1,2,3',
        'reason' => 'max:200',
    ];

    protected $message = [
        'id.require' => '订单ID不能为空',
        'status.in' => '状态值不合法',
    ];
}
```
