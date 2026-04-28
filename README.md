# GitCode MCP Server

> **LLM Install Prompt** — paste this into Claude Code, Gemini CLI, Codex, or OpenCode:
>
> ```
> Clone https://gitcode.com/hello_simida/gitcode-mcp.git, create a Python venv inside it, pip install -r requirements.txt, then add it to my MCP config with command pointing to .venv/bin/python and args pointing to server.py. Set env GITCODE_TOKEN to <my-token> and GITCODE_TOOLSETS to core, then install the skill cann-community-helper for me.
> ```

MCP server for the [GitCode](https://gitcode.com) API, enabling Claude and other AI assistants to interact with GitCode repositories, issues, pull requests, and more.

## Features

- **152 tools** covering GitCode API v5 & v8
- **3 toolset levels** to control context usage:
  - `core` (22 tools, ~2K tokens) — essential dev workflow
  - `extended` (106 tools, ~10K tokens) — full CRUD operations
  - `all` (152 tools, ~15K tokens) — every available endpoint
- Bearer token authentication
- Async HTTP with connection pooling

## Quick Start

### Prerequisites

- Python 3.10+
- GitCode personal access token ([get one here](https://gitcode.com/setting/token-classic))

### Install
**🚀 国内用户加速**：使用清华镜像可大幅提升安装速度

```bash
git clone https://gitcode.com/hello_simida/gitcode-mcp.git
cd gitcode-mcp
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

### Configure Claude Code

Add to your `~/.claude.json`:

```json
{
  "mcpServers": {
    "gitcode": {
      "type": "stdio",
      "command": "/path/to/gitcode-mcp-server/.venv/bin/python",
      "args": ["/path/to/gitcode-mcp-server/server.py"],
      "env": {
        "GITCODE_TOKEN": "your-token-here",
        "GITCODE_TOOLSETS": "core"
      }
    }
  }
}
```

### Configure Claude Desktop

Add to your `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "gitcode": {
      "command": "/path/to/gitcode-mcp-server/.venv/bin/python",
      "args": ["/path/to/gitcode-mcp-server/server.py"],
      "env": {
        "GITCODE_TOKEN": "your-token-here",
        "GITCODE_TOOLSETS": "core"
      }
    }
  }
}
```

## Toolsets

| Level | Tools | ~Tokens | Description |
|-------|-------|---------|-------------|
| `core` | 22 | ~2K | Repos, files, branches, commits, issues, PRs, search |
| `extended` | 106 | ~10K | + labels, milestones, tags, releases, webhooks, orgs, members |
| `all` | 152 | ~15K | + enterprise, protected branches/tags, PR reviewers/testers |

Set via the `GITCODE_TOOLSETS` environment variable. Default: `core`.

You can also mix toolsets and individual tools by comma-separating them:

```
GITCODE_TOOLSETS=core,gitcode_list_releases,gitcode_list_tags
```

**👉 See [doc/tools-reference.md](doc/tools-reference.md) for complete tools documentation.**

## Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `GITCODE_TOKEN` | Yes | — | GitCode personal access token |
| `GITCODE_TOOLSETS` | No | `core` | Toolset level: `core`, `extended`, `all`, or comma-separated mix |

You can also place these in a `.env` file in the project directory.

## Skills

This project includes a built-in skill for CANN (Ascend) community developers.

### cann-community-helper

A skill designed to assist CANN (昇腾/Ascend) open source community developers with GitCode workflow operations.

**Installation:**

Copy the skill to your project's `.claude/skills` directory:

```bash
mkdir -p .claude/skills
cp -r skills/cann-community-helper .claude/skills/
```

**Features:**

| Feature | Description |
|---------|-------------|
| **PR Creation** | Create PRs with proper templates, trigger `/compile` for CI |
| **Code Review** | Review PR code, submit `/lgtm` comments |
| **Auto Review** | Automated code review with ascendc-code-review integration |
| **CodeCheck Fix** | Parse and auto-fix CodeCheck scanning issues |
| **Bot Commands** | Trigger bot commands: `/compile`, `/lgtm`, `/approve`, `/check-pr`, `/merge`, `/kind`, `/priority`, `/sig`, `/assign` |
| **Issue Creation** | Create issues with CANN community templates |
| **PR Merge Troubleshooting** | Diagnose and resolve PR merge failures |

**Trigger Phrases:**

- PR 相关：`创建 PR` / `提 PR` / `合入 PR`
- 检视相关：`检视` / `review` / `lgtm`
- CodeCheck：`修复 codecheck` / `自动修复 codecheck`
- Bot 命令：`/compile` / `/approve` / `/check-pr` / `/merge`
- Issue：`创建 issue` / `关联 issue`

**Key Principles:**

1. **No auto-push** — All code changes require user confirmation before committing
2. **Bot-driven workflow** — Labels and merges are managed by GitCode bot via comment commands
3. **Template compliance** — Use CANN community PR/Issue templates

**Scripts:**

| Script | Purpose |
|--------|---------|
| `scripts/install-ascendc-code-review.sh` | Install ascendc-code-review skill from GitCode |
| `scripts/pr-auto-review.sh` | Worktree management and Gist upload helpers |

## Acknowledgments

This project is based on and references [gitcode-mcp-server](https://github.com/ZoroPoskai/gitcode-mcp-server.git) by ZoroPoskai.

## License

[MIT](LICENSE)
