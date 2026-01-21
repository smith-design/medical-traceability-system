#!/bin/bash
echo "=== 医疗产品溯源防伪系统 启动脚本 (Mac) ==="

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# 检查 MySQL
echo "检查 MySQL..."
if ! pgrep -x "mysqld" > /dev/null; then
    echo "启动 MySQL..."
    brew services start mysql 2>/dev/null || brew services start mysql@5.7 2>/dev/null
    sleep 3
else
    echo "MySQL 已运行"
fi

# 检查 Redis
echo "检查 Redis..."
if ! pgrep -x "redis-server" > /dev/null; then
    echo "启动 Redis..."
    brew services start redis
    sleep 2
else
    echo "Redis 已运行"
fi

# 创建上传目录
mkdir -p ~/ewem/uploadPath

# 检查是否需要编译
if [ ! -f "ewem-admin/target/ewem-admin.jar" ]; then
    echo "首次运行，编译项目（可能需要几分钟）..."
    mvn clean package -DskipTests
fi

# 启动后端
echo "启动后端服务..."
java -jar ewem-admin/target/ewem-admin.jar &
BACKEND_PID=$!

echo "等待后端启动（约15秒）..."
sleep 15

# 检查后端是否启动成功
if curl -s http://localhost:8080 > /dev/null 2>&1; then
    echo "后端启动成功！"
else
    echo "后端可能还在启动中，请稍候..."
fi

# 启动前端
echo "启动前端服务..."
cd ewem-ui

# 检查是否需要安装依赖
if [ ! -d "node_modules" ]; then
    echo "首次运行，安装前端依赖..."
    npm install --registry=https://registry.npmmirror.com
fi

npm run dev

# 清理
echo "关闭后端服务..."
kill $BACKEND_PID 2>/dev/null
