# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

GitCode MCP Server — exposes GitCode.com API as MCP tools for Claude and other AI assistants. Single-file Python server (`server.py`) providing 152 tools across 3 toolset levels.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Python 3.10+ |
| Framework | FastMCP (mcp package) |
| HTTP Client | aiohttp (async) |
| Config | python-dotenv |

## Key Commands

```bash
# Setup (Unix/macOS)
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# Setup (Windows)
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

# Run the MCP server
python server.py

# Environment variables required
export GITCODE_TOKEN="your-token"        # Unix/macOS
set GITCODE_TOKEN=your-token             # Windows CMD
$env:GITCODE_TOKEN="your-token"          # Windows PowerShell

export GITCODE_TOOLSETS="core"           # core | extended | all | comma-separated mix
```

## Architecture

### Single-File Design

All tool implementations live in `server.py` (~2260 lines). The file is organized by API domain:

- `_request()` / `_paginated_request()` — authenticated HTTP helpers
- `@_tool` decorator — registers functions in `_ALL_TOOLS` dict
- Tool functions: `gitcode_*` naming convention
- Toolset filtering at bottom of file — controls which tools are exposed to MCP

### Toolset System

Tools are grouped into sets controlled by `GITCODE_TOOLSETS` env var:

| Level | Tools | Description |
|-------|-------|-------------|
| `core` | 22 | Essential dev workflow (repos, files, issues, PRs) |
| `extended` | 106 | + labels, milestones, releases, webhooks, orgs |
| `all` | 152 | + enterprise, protected branches/tags |

Supports mixing: `GITCODE_TOOLSETS=core,gitcode_list_releases,gitcode_list_tags`

### API Routing

- Paths starting with `/api/` → `https://api.gitcode.com{path}` (v8 API)
- All other paths → `https://api.gitcode.com/api/v5{path}` (v5 API)

## Adding New Tools

1. Define async function with `@_tool` decorator
2. Name it `gitcode_<action>` (e.g., `gitcode_list_widgets`)
3. Use `_request()` for single-page, `_paginated_request()` for list endpoints
4. Add function name to appropriate toolset set (`TOOLSET_CORE`, `TOOLSET_EXTENDED`, or both)
5. Docstring becomes the tool description shown to LLMs

## Skills

`skills/cann-community-helper/` — Built-in skill for CANN (Ascend) community developers. Copies to user's `.claude/skills/` directory for installation.

## Documentation

- `doc/tools-reference.md` — Complete reference of all 152 tools
- `doc/robot使用指南.md` — Bot usage guide (Chinese)
- `doc/robot能力列表.md` — Bot capability list (Chinese)

## Testing

测试驱动的 skill + MCP 工具优化框架，用于系统性发现和修复工具问题。

```bash
# 测试场景定义在 tests/scenarios/
# 执行日志记录在 tests/logs/{date}/
# 优化报告在 tests/reports/

# 在 Claude Code 中执行测试场景
# 语法：执行测试场景 {场景编号}
# 例如：执行测试场景 01-create-pr
```

**问题分类：**
- API 错误 — GitCode API 返回 40x/50x
- 参数问题 — 工具参数格式/类型错误
- 权限问题 — Token 权限不足（403）
- 描述问题 — 工具描述不清晰导致 AI 误用
- Skill 问题 — Skill 指令不明确

详见 `tests/FRAMEWORK.md`。

## Error Handling

server.py 内置完善的错误处理机制：

- **ErrorResponse TypedDict** — 结构化错误响应，便于 AI 理解
- **全局连接池** — `aiohttp.ClientSession` 复用连接，限制 10 连接/5 每主机
- **重试机制** — 网络错误自动重试 3 次，指数退避（1s, 2s, 3s）
- **分页请求** — `_paginated_request()` 默认获取 5 页，每页 20 条

## Development

```bash
# 调试单个工具（直接调用 server.py 中的函数）
python -c "
import asyncio
from server import gitcode_get_repo
print(asyncio.run(gitcode_get_repo('ascend', 'CANN')))
"

# 检查工具集配置
python -c "
import os
os.environ['GITCODE_TOOLSETS'] = 'core'
from server import _ALL_TOOLS, TOOLSET_CORE
print(f'Core tools: {len(TOOLSET_CORE)}')
"
```
