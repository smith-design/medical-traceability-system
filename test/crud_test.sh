#!/bin/bash

# =====================================================
# 医疗产品溯源防伪系统 - CRUD完整测试
# =====================================================

BASE_URL="http://localhost:8081"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

log_pass() { echo -e "${GREEN}[PASS]${NC} $1"; ((PASS++)); }
log_fail() { echo -e "${RED}[FAIL]${NC} $1"; ((FAIL++)); }
log_info() { echo -e "${YELLOW}[INFO]${NC} $1"; }

echo ""
echo "======================================================"
echo "  医疗产品溯源防伪系统 - CRUD功能完整测试"
echo "======================================================"
echo ""

# =====================================================
# 1. 登录获取Token
# =====================================================
log_info "1. 登录获取Token..."

LOGIN_RESP=$(curl -s -X POST "${BASE_URL}/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}')

if echo "$LOGIN_RESP" | grep -q "token"; then
    TOKEN=$(echo "$LOGIN_RESP" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    log_pass "登录成功"
else
    MSG=$(echo "$LOGIN_RESP" | grep -o '"msg":"[^"]*"' | cut -d'"' -f4)
    log_fail "登录失败: $MSG"
    echo "请确保验证码已关闭，或手动登录后再测试"
    exit 1
fi

AUTH="Authorization: Bearer ${TOKEN}"
echo ""

# =====================================================
# 2. 产品分类 CRUD
# =====================================================
log_info "2. 产品分类模块 CRUD 测试"

# 查询列表
RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/category/list")
if echo "$RESP" | grep -q '"code":200'; then
    log_pass "分类-查询列表"
else
    log_fail "分类-查询列表"
fi

# 新增
NEW_CAT=$(curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" \
    "${BASE_URL}/ewem/category" \
    -d '{"name":"测试分类","status":"0","remark":"自动化测试"}')
if echo "$NEW_CAT" | grep -q '"code":200'; then
    log_pass "分类-新增"
else
    log_fail "分类-新增: $(echo "$NEW_CAT" | grep -o '"msg":"[^"]*"')"
fi

# 获取新增的ID
CAT_LIST=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/category/list?name=测试分类")
CAT_ID=$(echo "$CAT_LIST" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -n "$CAT_ID" ]; then
    # 查询详情
    RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/category/${CAT_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "分类-查询详情 (ID: $CAT_ID)"
    else
        log_fail "分类-查询详情"
    fi
    
    # 修改
    RESP=$(curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" \
        "${BASE_URL}/ewem/category" \
        -d "{\"id\":$CAT_ID,\"name\":\"测试分类-已修改\",\"status\":\"0\"}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "分类-修改"
    else
        log_fail "分类-修改"
    fi
    
    # 删除
    RESP=$(curl -s -X DELETE -H "$AUTH" "${BASE_URL}/ewem/category/${CAT_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "分类-删除"
    else
        log_fail "分类-删除"
    fi
fi

echo ""

# =====================================================
# 3. 产品管理 CRUD
# =====================================================
log_info "3. 产品管理模块 CRUD 测试"

# 查询列表
RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/product/list?pageNum=1&pageSize=10")
if echo "$RESP" | grep -q '"code":200'; then
    TOTAL=$(echo "$RESP" | grep -o '"total":[0-9]*' | cut -d':' -f2)
    log_pass "产品-查询列表 (共 $TOTAL 条)"
else
    log_fail "产品-查询列表"
fi

# 新增
NEW_PROD=$(curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" \
    "${BASE_URL}/ewem/product" \
    -d '{
        "code":"TEST001",
        "name":"测试产品",
        "barCode":"1234567890123",
        "approvalNumber":"测试批准文号",
        "manufacturer":"测试厂商",
        "specification":"测试规格",
        "storageCondition":"常温保存",
        "validityPeriod":24,
        "categoryId":1,
        "status":"0"
    }')
if echo "$NEW_PROD" | grep -q '"code":200'; then
    log_pass "产品-新增"
else
    log_fail "产品-新增: $(echo "$NEW_PROD" | grep -o '"msg":"[^"]*"')"
fi

# 获取新增的ID
PROD_LIST=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/product/list?code=TEST001")
PROD_ID=$(echo "$PROD_LIST" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -n "$PROD_ID" ]; then
    # 查询详情
    RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/product/${PROD_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "产品-查询详情 (ID: $PROD_ID)"
    else
        log_fail "产品-查询详情"
    fi
    
    # 修改
    RESP=$(curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" \
        "${BASE_URL}/ewem/product" \
        -d "{\"id\":$PROD_ID,\"code\":\"TEST001\",\"name\":\"测试产品-已修改\",\"barCode\":\"1234567890123\",\"status\":\"0\"}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "产品-修改"
    else
        log_fail "产品-修改"
    fi
    
    # 删除
    RESP=$(curl -s -X DELETE -H "$AUTH" "${BASE_URL}/ewem/product/${PROD_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "产品-删除"
    else
        log_fail "产品-删除"
    fi
fi

echo ""

# =====================================================
# 4. 批次管理 CRUD
# =====================================================
log_info "4. 批次管理模块 CRUD 测试"

# 查询列表
RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/batch/list?pageNum=1&pageSize=10")
if echo "$RESP" | grep -q '"code":200'; then
    TOTAL=$(echo "$RESP" | grep -o '"total":[0-9]*' | cut -d':' -f2)
    log_pass "批次-查询列表 (共 $TOTAL 条)"
else
    log_fail "批次-查询列表"
fi

# 新增
NEW_BATCH=$(curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" \
    "${BASE_URL}/ewem/batch" \
    -d '{
        "number":"TEST20241209",
        "productId":1,
        "batchStatus":"0",
        "productionDate":"2024-12-09",
        "expiryDate":"2027-12-09",
        "quantity":1000,
        "productionLine":"测试生产线",
        "status":"0"
    }')
if echo "$NEW_BATCH" | grep -q '"code":200'; then
    log_pass "批次-新增"
else
    log_fail "批次-新增: $(echo "$NEW_BATCH" | grep -o '"msg":"[^"]*"')"
fi

# 获取新增的ID
BATCH_LIST=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/batch/list?number=TEST20241209")
BATCH_ID=$(echo "$BATCH_LIST" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -n "$BATCH_ID" ]; then
    # 查询详情
    RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/batch/${BATCH_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "批次-查询详情 (ID: $BATCH_ID)"
    else
        log_fail "批次-查询详情"
    fi
    
    # 修改
    RESP=$(curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" \
        "${BASE_URL}/ewem/batch" \
        -d "{\"id\":$BATCH_ID,\"number\":\"TEST20241209\",\"productId\":1,\"quantity\":2000,\"status\":\"0\"}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "批次-修改"
    else
        log_fail "批次-修改"
    fi
    
    # 删除
    RESP=$(curl -s -X DELETE -H "$AUTH" "${BASE_URL}/ewem/batch/${BATCH_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "批次-删除"
    else
        log_fail "批次-删除"
    fi
fi

echo ""

# =====================================================
# 5. 溯源环节 CRUD
# =====================================================
log_info "5. 溯源环节模块 CRUD 测试"

# 查询列表
RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/link/list")
if echo "$RESP" | grep -q '"code":200'; then
    log_pass "环节-查询列表"
else
    log_fail "环节-查询列表"
fi

# 新增
NEW_LINK=$(curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" \
    "${BASE_URL}/ewem/link" \
    -d '{"name":"测试环节","showName":"测试环节显示","orderNum":99,"visible":"0","status":"0"}')
if echo "$NEW_LINK" | grep -q '"code":200'; then
    log_pass "环节-新增"
else
    log_fail "环节-新增"
fi

# 获取ID并测试修改删除
LINK_LIST=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/link/list?name=测试环节")
LINK_ID=$(echo "$LINK_LIST" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -n "$LINK_ID" ]; then
    RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/link/${LINK_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "环节-查询详情"
    else
        log_fail "环节-查询详情"
    fi
    
    RESP=$(curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" \
        "${BASE_URL}/ewem/link" \
        -d "{\"id\":$LINK_ID,\"name\":\"测试环节-已修改\",\"showName\":\"已修改\",\"orderNum\":99,\"status\":\"0\"}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "环节-修改"
    else
        log_fail "环节-修改"
    fi
    
    RESP=$(curl -s -X DELETE -H "$AUTH" "${BASE_URL}/ewem/link/${LINK_ID}")
    if echo "$RESP" | grep -q '"code":200'; then
        log_pass "环节-删除"
    else
        log_fail "环节-删除"
    fi
fi

echo ""

# =====================================================
# 6. 码申请 查询测试
# =====================================================
log_info "6. 码申请模块测试"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/apply/list?pageNum=1&pageSize=10")
if echo "$RESP" | grep -q '"code":200'; then
    TOTAL=$(echo "$RESP" | grep -o '"total":[0-9]*' | cut -d':' -f2)
    log_pass "码申请-查询列表 (共 $TOTAL 条)"
else
    log_fail "码申请-查询列表"
fi

echo ""

# =====================================================
# 7. 溯源码 查询测试
# =====================================================
log_info "7. 溯源码模块测试"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/code/list?pageNum=1&pageSize=10")
if echo "$RESP" | grep -q '"code":200'; then
    TOTAL=$(echo "$RESP" | grep -o '"total":[0-9]*' | cut -d':' -f2)
    log_pass "溯源码-查询列表 (共 $TOTAL 条)"
else
    log_fail "溯源码-查询列表"
fi

echo ""

# =====================================================
# 8. 扫码记录 查询测试
# =====================================================
log_info "8. 扫码记录模块测试"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/scanLog/list?pageNum=1&pageSize=10")
if echo "$RESP" | grep -q '"code":200'; then
    TOTAL=$(echo "$RESP" | grep -o '"total":[0-9]*' | cut -d':' -f2)
    log_pass "扫码记录-查询列表 (共 $TOTAL 条)"
else
    log_fail "扫码记录-查询列表"
fi

echo ""

# =====================================================
# 9. 溯源查询 (公开接口)
# =====================================================
log_info "9. 溯源查询接口测试 (公开)"

RESP=$(curl -s "${BASE_URL}/trace/EWEM2024010100001")
if echo "$RESP" | grep -q '"code":200'; then
    log_pass "溯源查询正常"
else
    log_fail "溯源查询异常"
fi

RESP=$(curl -s "${BASE_URL}/trace/anti/EWEM2024010100001?antiCode=AC001")
if echo "$RESP" | grep -q '"code":200'; then
    log_pass "防伪验证正常"
else
    log_fail "防伪验证异常"
fi

echo ""

# =====================================================
# 测试报告
# =====================================================
echo "======================================================"
echo "                 CRUD 测试报告"
echo "======================================================"
echo ""
echo -e "  通过: ${GREEN}$PASS${NC}"
echo -e "  失败: ${RED}$FAIL${NC}"
RATE=$(echo "scale=1; $PASS * 100 / ($PASS + $FAIL)" | bc)
echo -e "  通过率: ${GREEN}${RATE}%${NC}"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✅ 所有CRUD功能测试通过！${NC}"
else
    echo -e "${YELLOW}⚠️  存在 $FAIL 个测试失败${NC}"
fi
echo ""
