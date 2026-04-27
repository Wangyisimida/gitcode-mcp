#!/bin/bash
# 环境验证脚本
# 验证 GitCode MCP 开发环境是否就绪
#
# 使用方式:
#   chmod +x test/verify-environment.sh
#   ./test/verify-environment.sh

set -euo pipefail

PASS_COUNT=0
FAIL_COUNT=0
REPO="cann/ops-transformer"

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
if curl -s --connect-timeout 10 -o /dev/null -w "%{http_code}" https://api.gitcode.com | grep -qE "^(200|404)$"; then
    pass "网络连接正常 (能连接到 https://api.gitcode.com)"
else
    fail "网络连接失败"
fi
echo ""

# 步骤3: 验证仓库访问权限
echo "步骤3: 验证仓库访问权限"
if [ -n "${GITCODE_TOKEN:-}" ]; then
    HTTP_CODE=$(curl -s --connect-timeout 10 -o /tmp/gitcode_repo.json \
        -w "%{http_code}" \
        -H "Authorization: Bearer ${GITCODE_TOKEN}" \
        "https://api.gitcode.com/api/v5/repos/${REPO}")

    if [ "$HTTP_CODE" = "200" ]; then
        STARS=$(python3 -c "import json; print(json.load(open('/tmp/gitcode_repo.json')).get('stargazers_count', 'N/A'))" 2>/dev/null || echo "N/A")
        FORKS=$(python3 -c "import json; print(json.load(open('/tmp/gitcode_repo.json')).get('forks_count', 'N/A'))" 2>/dev/null || echo "N/A")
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
