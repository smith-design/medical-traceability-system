#!/bin/bash
echo "正在启动 ngrok 内网穿透..."
echo "请将下方 Forwarding 行显示的类似 https://xxxx.ngrok-free.app 的网址复制下来"
echo "注意：请勿关闭此窗口"
echo "---------------------------------------------"
ngrok http 1024
