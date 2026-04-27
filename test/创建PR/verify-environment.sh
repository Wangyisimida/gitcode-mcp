#!/bin/bash
# 环境验证脚本
# 验证 GitCode MCP 开发环境是否就绪
#
# 使用方式:
#   chmod +x test/verify-environment.sh
#   ./test/verify-environment.sh
#
# 环境变量:
#   GITCODE_TOKEN  - GitCode API 令牌（必需）
#   TEST_REPO      - 测试仓库（可选，默认 cann/ops-transformer）

set -euo pipefail

# 临时文件路径
TEMP_REPO_JSON="/tmp/gitcode_repo.json"

# 清理临时文件的函数
cleanup() {
    if [ -f "$TEMP_REPO_JSON" ]; then
        rm -f "$TEMP_REPO_JSON"
    fi
}

# 使用 trap 在脚本退出时清理临时文件
trap cleanup EXIT

PASS_COUNT=0
FAIL_COUNT=0
REPO="${TEST_REPO:-cann/ops-transformer}"

pass() {
    echo "  [PASS] $1"
    PASS_COUNT=$((PASS_COUNT + 1))
}

fail() {
    echo "  [FAIL] $1"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

echo "=== 环境验证 ==="
echo ""

# 步骤1: 检查环境变量 GITCODE_TOKEN
echo "步骤1: 检查环境变量 GITCODE_TOKEN"
if [ -n "${GITCODE_TOKEN:-}" ]; then
    TOKEN_LENGTH=${#GITCODE_TOKEN}
    pass "GITCODE_TOKEN 已设置 (长度: ${TOKEN_LENGTH})"
else
    fail "GITCODE_TOKEN 未设置"
fi
echo ""

# 步骤2: 测试网络连接
echo "步骤2: 测试网络连接"
HTTP_CODE=$(curl -s --connect-timeout 10 -o /dev/null -w "%{http_code}" https://api.gitcode.com || echo "000")
if [ "$HTTP_CODE" != "000" ]; then
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "404" ]; then
        pass "网络连接正常 (HTTP ${HTTP_CODE})"
    elif [ "$HTTP_CODE" = "401" ] || [ "$HTTP_CODE" = "403" ]; then
        pass "网络连接正常，但需要认证 (HTTP ${HTTP_CODE})"
    else
        pass "网络连接正常 (HTTP ${HTTP_CODE})"
    fi
else
    fail "网络连接失败 (无法连接到 https://api.gitcode.com)"
fi
echo ""

# 步骤3: 验证仓库访问权限
echo "步骤3: 验证仓库访问权限"
if [ -n "${GITCODE_TOKEN:-}" ]; then
    HTTP_CODE=$(curl -s --connect-timeout 10 -o "$TEMP_REPO_JSON" \
        -w "%{http_code}" \
        -H "Authorization: Bearer ${GITCODE_TOKEN}" \
        "https://api.gitcode.com/api/v5/repos/${REPO}")

    if [ "$HTTP_CODE" = "200" ]; then
        STARS=$(python3 -c "import json; print(json.load(open('${TEMP_REPO_JSON}')).get('stargazers_count', 'N/A'))" 2>/dev/null || echo "N/A")
        FORKS=$(python3 -c "import json; print(json.load(open('${TEMP_REPO_JSON}')).get('forks_count', 'N/A'))" 2>/dev/null || echo "N/A")
        pass "仓库 ${REPO} 可访问 (Stars: ${STARS}, Forks: ${FORKS})"
    else
        fail "仓库 ${REPO} 访问失败 (HTTP ${HTTP_CODE})"
    fi
else
    fail "跳过仓库访问验证 (GITCODE_TOKEN 未设置)"
fi
echo ""

# 汇总
echo "=== 验证结果 ==="
TOTAL=$((PASS_COUNT + FAIL_COUNT))
echo "通过: ${PASS_COUNT}/${TOTAL}"

if [ "$FAIL_COUNT" -gt 0 ]; then
    echo "失败: ${FAIL_COUNT}/${TOTAL}"
    echo "状态: 未通过"
    exit 1
else
    echo "状态: 全部通过"
    exit 0
fi
