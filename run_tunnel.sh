#!/bin/bash
echo "正在启动内网穿透(localhost.run)..."
echo "请将下方生成的类似 http://xxxx.localhost.run 的网址复制下来"
echo "注意：请勿关闭此窗口，关闭后外网将无法访问"
echo "---------------------------------------------"
ssh -o StrictHostKeyChecking=no -i ~/.ssh/id_rsa_localhost_run -R 80:localhost:1024 nokey@localhost.run
