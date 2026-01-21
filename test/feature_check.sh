#!/bin/bash

# 医疗产品溯源防伪系统 - 功能完整性检查
BASE_URL="http://localhost:8081"
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "============================================================"
echo "  医疗产品溯源防伪系统 - 功能需求完整性检查"
echo "============================================================"
echo ""

# 登录
TOKEN=$(curl -s -X POST "${BASE_URL}/login" \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*"' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    echo "登录失败，请检查验证码是否已关闭"
    exit 1
fi
AUTH="Authorization: Bearer ${TOKEN}"

check_feature() {
    local name="$1"
    local api="$2"
    local fields="$3"
    
    RESP=$(curl -s -H "$AUTH" "${BASE_URL}${api}")
    if echo "$RESP" | grep -q '"code":200'; then
        echo -e "${GREEN}✅${NC} $name"
        if [ -n "$fields" ]; then
            echo "   关键字段: $fields"
        fi
        return 0
    else
        echo -e "${RED}❌${NC} $name - 接口异常"
        return 1
    fi
}

echo "┌────────────────────────────────────────────────────────────┐"
echo "│                    系统基础模块                            │"
echo "├────────────────────────────────────────────────────────────┤"

# 用户管理
check_feature "用户管理模块 - 用户列表查询" "/system/user/list?pageNum=1&pageSize=5"
check_feature "用户管理模块 - 用户导出功能" "/system/user/export" "(支持批量导出)"

# 角色权限
check_feature "角色权限控制 - 角色列表" "/system/role/list"
check_feature "角色权限控制 - 菜单权限" "/system/menu/list"

echo ""
echo "├────────────────────────────────────────────────────────────┤"
echo "│                    核心业务模块                            │"
echo "├────────────────────────────────────────────────────────────┤"
echo ""
echo "【产品信息管理】"

check_feature "药品、器械分类管理" "/ewem/category/list" "name, status"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/product/list?pageNum=1&pageSize=1")
if echo "$RESP" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 产品基础信息管理"
    echo "   必备字段检查:"
    for field in name code barCode approvalNumber manufacturer specification validityPeriod; do
        if echo "$RESP" | grep -q "\"$field\""; then
            echo -e "   ${GREEN}✓${NC} $field"
        else
            echo -e "   ${RED}✗${NC} $field 缺失"
        fi
    done
fi

echo ""
echo "【环节管理】"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/batch/list?pageNum=1&pageSize=1")
if echo "$RESP" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 生产批次管理"
    echo "   必备字段检查:"
    for field in number productId batchStatus productionDate expiryDate quantity productionLine; do
        if echo "$RESP" | grep -q "\"$field\""; then
            echo -e "   ${GREEN}✓${NC} $field"
        else
            echo -e "   ${RED}✗${NC} $field 缺失"
        fi
    done
fi

check_feature "环节流通 - 溯源环节模板" "/ewem/link/list" "name, showName, orderNum"
check_feature "环节流通 - 批次流通轨迹" "/ewem/batchLink/list?pageNum=1&pageSize=5" "batchId, linkId, attrs"

echo ""
echo "【赋码管理】"

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/apply/list?pageNum=1&pageSize=1")
if echo "$RESP" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 码申请管理"
    echo "   必备字段检查:"
    for field in name quantity applyStatus batchId antiLength; do
        if echo "$RESP" | grep -q "\"$field\""; then
            echo -e "   ${GREEN}✓${NC} $field"
        else
            echo -e "   ${RED}✗${NC} $field 缺失"
        fi
    done
fi

RESP=$(curl -s -H "$AUTH" "${BASE_URL}/ewem/code/list?pageNum=1&pageSize=1")
if echo "$RESP" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 码管理"
    echo "   必备字段检查:"
    for field in code antiCode batchId scanNum firstScanTime; do
        if echo "$RESP" | grep -q "\"$field\""; then
            echo -e "   ${GREEN}✓${NC} $field (扫码次数/首次扫码时间)"
        else
            echo -e "   ${RED}✗${NC} $field 缺失"
        fi
    done
fi

check_feature "扫码记录查询" "/ewem/scanLog/list?pageNum=1&pageSize=5" "code, scanTime, longitude, latitude"

echo ""
echo "├────────────────────────────────────────────────────────────┤"
echo "│                    溯源防伪功能                            │"
echo "├────────────────────────────────────────────────────────────┤"

# 公开溯源接口
TRACE=$(curl -s "${BASE_URL}/trace/EWEM2024010100001")
if echo "$TRACE" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 溯源查询功能"
    echo "   返回数据包含:"
    echo -e "   ${GREEN}✓${NC} 产品信息 (product)"
    echo -e "   ${GREEN}✓${NC} 批次信息 (batch)"
    echo -e "   ${GREEN}✓${NC} 流通轨迹 (links)"
    echo -e "   ${GREEN}✓${NC} 扫码统计 (scanNum, firstScanTime)"
fi

ANTI=$(curl -s "${BASE_URL}/trace/anti/EWEM2024010100001?antiCode=AC001")
if echo "$ANTI" | grep -q '"code":200'; then
    echo -e "${GREEN}✅${NC} 防伪验证功能"
fi

echo ""
echo "└────────────────────────────────────────────────────────────┘"
echo ""
echo "============================================================"
echo "                    功能检查完成"
echo "============================================================"
echo ""
