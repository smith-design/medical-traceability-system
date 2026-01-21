#!/bin/bash

# 医疗产品溯源防伪系统 - API联通性及字段对应测试
# 端口: 8081

BASE_URL="http://localhost:8081"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

PASS=0
FAIL=0

log_pass() { echo -e "${GREEN}[PASS]${NC} $1"; ((PASS++)); }
log_fail() { echo -e "${RED}[FAIL]${NC} $1"; ((FAIL++)); }
log_info() { echo -e "${YELLOW}[INFO]${NC} $1"; }
log_field() { echo -e "   ${CYAN}✓${NC} $1"; }

echo "======================================================"
echo "  医疗产品溯源防伪系统 - 前后端联通性测试"
echo "  后端地址: $BASE_URL"
echo "======================================================"
echo ""

# 1. 测试后端服务
log_info "1. 测试后端服务连通性..."
CAPTCHA=$(curl -s "${BASE_URL}/captchaImage")
if echo "$CAPTCHA" | grep -q "uuid"; then
    UUID=$(echo "$CAPTCHA" | grep -o '"uuid":"[^"]*"' | cut -d'"' -f4)
    log_pass "后端服务正常 (UUID: ${UUID:0:8}...)"
else
    log_fail "后端服务异常"
    echo "请确保后端服务已启动"
    exit 1
fi

# 2. 登录获取Token
log_info "2. 测试登录接口..."
LOGIN_RESP=$(curl -s -X POST "${BASE_URL}/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}')

if echo "$LOGIN_RESP" | grep -q "token"; then
    TOKEN=$(echo "$LOGIN_RESP" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    log_pass "登录成功"
else
    log_fail "登录失败: $(echo "$LOGIN_RESP" | grep -o '"msg":"[^"]*"' | cut -d'"' -f4)"
    echo "尝试继续测试公开接口..."
    TOKEN=""
fi

echo ""
log_info "3. 测试业务API接口..."
echo ""

# API测试函数
test_api() {
    local name=$1
    local path=$2
    local fields=$3
    
    RESP=$(curl -s -H "Authorization: Bearer ${TOKEN}" "${BASE_URL}${path}")
    CODE=$(echo "$RESP" | grep -o '"code":[0-9]*' | cut -d':' -f2)
    
    if [ "$CODE" = "200" ]; then
        log_pass "$name 接口正常"
        
        # 检查字段
        if [ -n "$fields" ]; then
            echo "   字段检查:"
            IFS=',' read -ra FIELD_ARR <<< "$fields"
            for field in "${FIELD_ARR[@]}"; do
                if echo "$RESP" | grep -q "\"$field\""; then
                    echo -e "   ${GREEN}✓${NC} $field"
                else
                    echo -e "   ${RED}✗${NC} $field (缺失)"
                fi
            done
        fi
    else
        log_fail "$name 接口异常 (code: $CODE)"
    fi
    echo ""
}

# 测试各模块
test_api "产品管理" "/ewem/product/list?pageNum=1&pageSize=5" "code,name,barCode,approvalNumber,manufacturer,specification,validityPeriod,categoryId"
test_api "批次管理" "/ewem/batch/list?pageNum=1&pageSize=5" "number,productId,batchStatus,productionDate,expiryDate,quantity,productionLine"
test_api "码申请" "/ewem/apply/list?pageNum=1&pageSize=5" "name,quantity,applyStatus,batchId,antiLength"
test_api "溯源码" "/ewem/code/list?pageNum=1&pageSize=5" "code,antiCode,batchId,scanNum"
test_api "产品分类" "/ewem/category/list" "name,status"
test_api "溯源环节" "/ewem/link/list" "name,showName,orderNum"
test_api "扫码记录" "/ewem/scanLog/list?pageNum=1&pageSize=5" "code,longitude,latitude"

# 4. 测试溯源接口
log_info "4. 测试溯源查询接口..."
CODE_RESP=$(curl -s -H "Authorization: Bearer ${TOKEN}" "${BASE_URL}/ewem/code/list?pageNum=1&pageSize=1")
TEST_CODE=$(echo "$CODE_RESP" | grep -o '"code":"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -n "$TEST_CODE" ]; then
    TRACE_RESP=$(curl -s "${BASE_URL}/trace/${TEST_CODE}")
    if echo "$TRACE_RESP" | grep -q '"code":200'; then
        log_pass "溯源查询接口正常 (测试码: $TEST_CODE)"
    else
        log_fail "溯源查询接口异常"
    fi
else
    log_info "无测试溯源码数据"
fi

echo ""
echo "======================================================"
echo "                    测试报告"
echo "======================================================"
echo ""
echo -e "通过: ${GREEN}$PASS${NC}"
echo -e "失败: ${RED}$FAIL${NC}"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✅ 所有测试通过！项目可以交付。${NC}"
else
    echo -e "${YELLOW}⚠️ 存在 $FAIL 个测试失败，请检查。${NC}"
fi
echo ""
