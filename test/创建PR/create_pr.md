# PR创建功能验证用例

## 概述

| 字段 | 值 |
|------|-----|
| **用例ID** | CREATE_PR_001 |
| **用例名称** | 基础PR创建功能验证 |
| **测试目标** | 验证GitCode MCP工具创建PR的功能是否正常工作 |
| **测试范围** | 基础PR创建（标题、分支、基础分支） |
| **设计方案** | 线性测试用例 |
| **创建日期** | 2026-04-27 |

## 测试环境

| 配置项 | 值 |
|--------|-----|
| **目标仓库** | cann/ops-transformer |
| **基础分支** | main |
| **测试分支** | test/pr-create-YYYYMMDD-HHMMSS（动态生成） |
| **GitCode Token** | 从环境变量 GITCODE_TOKEN 获取 |

## 测试步骤

### 步骤1: 创建测试分支

**操作:**
- 使用 `gitcode_create_branch` 工具创建测试分支
- 分支名格式: `test/pr-create-YYYYMMDD-HHMMSS`
- 基础分支: `main`

**预期结果:**
- 分支创建成功
- 返回分支信息（包含分支名、SHA等）
- 无错误信息

### 步骤2: 创建PR

**操作:**
- 使用 `gitcode_create_pull` 工具创建PR
- 参数:
  - owner: `cann`
  - repo: `ops-transformer`
  - title: `[Test] PR创建功能验证 - YYYYMMDD HH:MM:SS`
  - head: `test/pr-create-YYYYMMDD-HHMMSS`
  - base: `main`
  - body: `这是PR创建功能的自动化测试用例。`

**预期结果:**
- PR创建成功
- 返回PR信息（包含PR编号、标题、状态等）
- PR状态为 `open`
- 无错误信息

### 步骤3: 验证PR创建结果

**操作:**
- 使用 `gitcode_get_pull` 工具获取PR详情
- 验证PR状态为 `open`
- 验证PR标题、分支信息正确

**预期结果:**
- 成功获取PR详情
- PR标题与创建时一致
- PR分支信息正确（head指向测试分支，base指向main）
- PR状态为 `open`

### 步骤4: 清理测试分支

**操作:**
- 使用 `gitcode_delete_branch` 工具删除测试分支

**预期结果:**
- 分支删除成功
- 无错误信息

## 验证方法

### 工具调用验证
- 每个MCP工具调用后，检查返回结果是否包含 `error` 字段
- 如果包含 `error` 字段，则测试失败

### 数据验证
使用Python代码验证返回数据的结构和内容:

```python
# 验证PR创建结果
assert pr_info['state'] == 'open', f"PR状态应为open，实际为{pr_info['state']}"
assert pr_info['title'] == expected_title, f"PR标题不匹配"
assert pr_info['head']['ref'] == test_branch, f"PR分支不匹配"
```

### 状态验证
- 验证PR状态为 `open`
- 验证分支存在（创建后）和不存在（清理后）

### 清理验证
- 验证测试分支已删除
- 验证PR仍然存在（PR不会因为分支删除而自动删除）

## 测试数据

### 动态生成的数据
- 测试分支名: `test/pr-create-YYYYMMDD-HHMMSS`（使用当前时间戳）
- PR标题: `[Test] PR创建功能验证 - YYYYMMDD HH:MM:SS`
- PR描述: `这是PR创建功能的自动化测试用例。`

### 静态配置数据
- 目标仓库: `cann/ops-transformer`
- 基础分支: `main`
- GitCode Token: 从环境变量 `GITCODE_TOKEN` 获取

### 数据清理
- 测试分支: 测试完成后删除
- PR: 保留（作为测试记录）

## 执行说明

### 环境准备
1. 确保已设置环境变量 `GITCODE_TOKEN`
2. 确保Token具有 `cann/ops-transformer` 仓库的写权限
3. 确保网络连接正常

### 执行方式
1. **手动执行**: 按照测试步骤逐个调用MCP工具
2. **Claude Code执行**: 使用 `/cann-community-helper` skill自动执行
3. **脚本执行**: 编写自动化脚本执行所有步骤

### 执行顺序
1. 步骤1: 创建测试分支
2. 步骤2: 创建PR
3. 步骤3: 验证PR创建结果
4. 步骤4: 清理测试分支

### 注意事项
- 每个步骤执行后检查返回结果
- 如果任何步骤失败，记录错误信息并停止测试
- 确保测试完成后清理测试分支

### 测试记录
- 记录每个步骤的实际执行结果
- 记录API调用的请求和响应
- 记录测试结论（通过/失败）

## 整体预期结果

- 所有步骤执行成功
- 无API调用错误
- 测试环境恢复原状（测试分支已清理）
- PR成功创建并保留

## 测试结论

（测试执行时填写）

| 结果 | 说明 |
|------|------|
| **通过** | 所有步骤执行成功，验证结果符合预期 |
| **失败** | 任何步骤失败或验证结果不符合预期 |

## 附录

### 相关MCP工具
- `gitcode_create_branch`: 创建分支
- `gitcode_create_pull`: 创建PR
- `gitcode_get_pull`: 获取PR详情
- `gitcode_delete_branch`: 删除分支

### 参考文档
- [GitCode MCP工具参考](../doc/tools-reference.md)
- [CANN社区助手Skill](../skills/cann-community-helper/SKILL.md)
