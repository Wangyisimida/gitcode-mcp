# 测试场景02：关闭PR

---

## 场景信息

**场景编号**：02-close-pr
**创建日期**：2026-04-28
**目标仓库**：hello_simida/ops-transformer
**目标PR**：#3 (https://gitcode.com/hello_simida/ops-transformer/pull/2)
**测试目的**：使用skill:cann-community-helper 验证关闭PR流程（获取PR→更新状态→验证关闭）

---

## 操作步骤

1. 获取PR详情
   - 工具：gitcode_get_pull
   - 参数：owner="hello_simida", repo="ops-transformer", number=2
   - 验证点：PR存在，状态为"open"

2. 关闭PR
   - 工具：gitcode_update_pull
   - 参数：owner="hello_simida", repo="ops-transformer", number=2, state_event="close"
   - 验证点：返回更新后的PR，状态变为"closed"

3. 验证关闭状态
   - 工具：gitcode_get_pull
   - 参数：owner="hello_simida", repo="ops-transformer", number=2
   - 验证点：state="closed"，closed_at字段有值

---

## 预期结果

- PR状态从"open"变为"closed"
- 返回的PR对象包含closed_at时间戳
- 无ErrorResponse类型错误

---

## 关注点

- 工具名称：gitcode_get_pull, gitcode_update_pull
- 参数格式：state_event="close"（不是state="closed"）
- 错误处理：PR不存在或已关闭时的错误信息

---

## 执行Prompt（供subagent使用）

```
执行测试场景：关闭PR

目标：关闭hello_simida/ops-transformer仓库的PR #3

执行环境：
- GITCODE_TOKEN已配置
- GITCODE_TOOLSETS=all

执行步骤：
1. 使用gitcode_get_pull获取PR #3详情，确认当前状态
2. 使用gitcode_update_pull关闭PR（参数：state_event="close")
3. 使用gitcode_get_pull再次获取PR详情，验证状态已变为"closed"

记录要求（重要！必须严格遵守）：
- 每一步操作后必须记录：
  - 工具名称
  - 调用参数（完整）
  - 返回结果（原始JSON或错误信息）
  - 执行状态（SUCCESS/FAILED）
- 如果遇到错误，必须记录：
  - 错误类型（API错误/参数问题/权限问题/网络问题/描述问题）
  - 错误详细信息
  - 解决尝试（如果有）
- 最后输出完整的问题汇总

输出格式：
## 执行日志

### 步骤1：获取PR详情
- 工具：gitcode_get_pull
- 参数：owner="hello_simida", repo="ops-transformer", number=2
- 结果：SUCCESS/FAILED
- 响应：[原始响应，重点记录state字段]

### 步骤2：关闭PR
- 工具：gitcode_update_pull
- 参数：owner="hello_simida", repo="ops-transformer", number=2, state_event="close"
- 结果：SUCCESS/FAILED
- 响应：[原始响应，重点记录state和closed_at字段]

### 步骤3：验证关闭状态
...

## 问题汇总
- 成功：X步
- 失败：Y步
- 问题类型：[分类]
- 发现的问题：[详细描述]

请开始执行测试，使用GitCode MCP工具完成所有操作。
```

---

## 执行记录

| 执行编号 | 日期 | 状态 | 日志文件 | 备注 |
|----------|------|------|----------|------|
| run1 | 2026-04-28 | PASS | logs/2026-04-28/02-close-pr-run1.md | 发现参数名不匹配问题 |
| run2 | 2026-04-28 | FAILED | logs/2026-04-28/02-close-pr-run2.md | state_event参数未传递到API |
| run3 | 2026-04-28 | PASS | logs/2026-04-28/02-close-pr-run3.md | 发现GitCode API需要state参数而非state_event |