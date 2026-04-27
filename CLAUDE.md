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
# Setup
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# Run the MCP server
python server.py

# Environment variables required
export GITCODE_TOKEN="your-token"
export GITCODE_TOOLSETS="core"  # core | extended | all | comma-separated mix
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
