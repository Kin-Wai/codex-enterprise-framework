# 执行计划

> 用此模板输出开发/修改计划
> 文件位置: templates/plan.md

---

## 任务

- 目标：
- 涉及文件：
- 预估工时：
- 前置约束：
- 验收标准：

## 执行步骤

### Step 1: [步骤名称]

- 文件：`app/Service/XxxService.php`
- 操作：新增/修改/删除
- 核心逻辑：

```php
// 关键代码片段
```

### Step 2: [步骤名称]

- 文件：`app/Controller/XxxController.php`
- 操作：
- 说明：

### Step 3: [步骤名称]

- Migration / 配置 / 测试

## 验证命令

```bash
# 示例：composer test
# 示例：php vendor/bin/phpunit tests/Feature/XxxTest.php
# 示例：php think route:list
```

## 测试覆盖

- 单元测试：
- 集成测试：
- 手工验证：
- 回归范围：

## 注意事项

- 数据库兼容性
- 缓存更新策略
- 消息队列影响
- 鉴权/越权
- 幂等/重复提交
- 日志和 trace_id

## 回滚方案

```text
1. 回退 Git 提交
2. 回滚 Migration
3. 恢复缓存
4. 暂停/恢复 MQ 消费（如涉及）
```

## 完成标准

- [ ] 代码完成
- [ ] 测试通过
- [ ] 无调试代码
- [ ] 文档/配置同步
- [ ] Review Checklist 通过
