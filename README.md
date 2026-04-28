# GitCode MCP Server

> **LLM 安装提示** — 粘贴到 Claude Code、Gemini CLI、Codex 或 OpenCode：
>
> ```
> Clone https://gitcode.com/hello_simida/gitcode-mcp.git, create a Python venv inside it, pip install -r requirements.txt, then add it to my MCP config with command pointing to .venv/bin/python and args pointing to server.py. Set env GITCODE_TOKEN to <my-token> and GITCODE_TOOLSETS to all, then install the skill cann-community-helper for me.
> ```

GitCode API 的 MCP 服务器，让 Claude 和其他 AI 助手能够与 GitCode 仓库、Issue、Pull Request 等进行交互。

## 功能特性

- **152 个工具** 覆盖 GitCode API v5 和 v8
- **3 个工具集等级** 控制上下文占用：
  - `core`（22 个工具，约 2K tokens）— 核心开发流程
  - `extended`（106 个工具，约 10K tokens）— 完整 CRUD 操作
  - `all`（152 个工具，约 15K tokens）— 所有可用接口
- Bearer Token 认证
- 异步 HTTP 连接池

## 快速开始

### 前置条件

- Python 3.10+
- GitCode 个人访问令牌（[在此获取](https://gitcode.com/setting/token-classic)）

### 安装

**🚀 国内用户加速**：使用清华镜像可大幅提升安装速度

```bash
git clone https://gitcode.com/hello_simida/gitcode-mcp.git
cd gitcode-mcp
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

### 配置 Claude Code

添加到 `~/.claude.json`：

```json
{
  "mcpServers": {
    "gitcode": {
      "type": "stdio",
      "command": "/path/to/gitcode-mcp-server/.venv/bin/python",
      "args": ["/path/to/gitcode-mcp-server/server.py"],
      "env": {
        "GITCODE_TOKEN": "your-token-here",
        "GITCODE_TOOLSETS": "all"
      }
    }
  }
}
```

### 配置 Claude Desktop

添加到 `claude_desktop_config.json`：

```json
{
  "mcpServers": {
    "gitcode": {
      "command": "/path/to/gitcode-mcp-server/.venv/bin/python",
      "args": ["/path/to/gitcode-mcp-server/server.py"],
      "env": {
        "GITCODE_TOKEN": "your-token-here",
        "GITCODE_TOOLSETS": "all"
      }
    }
  }
}
```

## 工具集说明

| 等级 | 工具数 | 约 Tokens | 说明 |
|------|-------|---------|------|
| `core` | 22 | ~2K | 仓库、文件、分支、提交、Issue、PR、搜索 |
| `extended` | 106 | ~10K | + 标签、里程碑、Tag、Release、Webhook、组织、成员 |
| `all` | 152 | ~15K | + 企业、保护分支/Tag、PR 评审者/测试者 |

通过 `GITCODE_TOOLSETS` 环境变量设置。默认值：`core`。

也可以通过逗号分隔混合工具集和单个工具：

```
GITCODE_TOOLSETS=core,gitcode_list_releases,gitcode_list_tags
```

**👉 完整工具文档请见 [doc/tools-reference.md](doc/tools-reference.md)**

## 环境变量

| 变量 | 必需 | 默认值 | 说明 |
|------|------|-------|------|
| `GITCODE_TOKEN` | 是 | — | GitCode 个人访问令牌 |
| `GITCODE_TOOLSETS` | 否 | `core` | 工具集等级：`core`、`extended`、`all` 或逗号分隔组合 |

也可以在项目目录下创建 `.env` 文件配置这些变量。

## Skills

本项目包含一个为 CANN（昇腾）社区开发者设计的内置技能。

### cann-community-helper

帮助 CANN（昇腾/Ascend）开源社区开发者在 GitCode 平台上完成工作流操作的技能。

**安装方式：**

复制技能到项目的 `.claude/skills` 目录：

```bash
mkdir -p .claude/skills
cp -r skills/cann-community-helper .claude/skills/
```

**功能列表：**

| 功能 | 说明 |
|------|------|
| **创建 PR** | 使用模板创建 PR，触发 `/compile` 进行 CI 编译 |
| **代码检视** | 检视 PR 代码，提交 `/lgtm` 评论 |
| **自动检视** | 集成 ascendc-code-review 进行自动化代码检视 |
| **CodeCheck 修复** | 解析并自动修复 CodeCheck 扫描问题 |
| **Bot 命令** | 触发机器人命令：`/compile`、`/lgtm`、`/approve`、`/check-pr`、`/merge`、`/kind`、`/priority`、`/sig`、`/assign` |
| **创建 Issue** | 使用 CANN 社区模板创建 Issue |
| **PR 合入排查** | 诊断并解决 PR 合入失败问题 |

**触发短语：**

- PR 相关：`创建 PR` / `提 PR` / `合入 PR`
- 检视相关：`检视` / `review` / `lgtm`
- CodeCheck：`修复 codecheck` / `自动修复 codecheck`
- Bot 命令：`/compile` / `/approve` / `/check-pr` / `/merge`
- Issue：`创建 issue` / `关联 issue`

**核心原则：**

1. **禁止自动推送** — 所有代码修改需用户确认后才可提交
2. **Bot 驱动流程** — 标签和合入由 GitCode Bot 通过评论命令管理
3. **模板合规** — 使用 CANN 社区 PR/Issue 模板

**脚本：**

| 脚本 | 用途 |
|------|------|
| `scripts/install-ascendc-code-review.sh` | 从 GitCode 安装 ascendc-code-review 技能 |
| `scripts/pr-auto-review.sh` | Worktree 管理和 Gist 上传辅助 |

## 致谢

本项目基于并参考了 ZoroPoskai 的 [gitcode-mcp-server](https://github.com/ZoroPoskai/gitcode-mcp-server.git)。

## 许可证

[MIT](LICENSE)