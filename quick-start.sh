#!/bin/bash

# 咸鱼店铺采集器一键启动脚本 (Linux)

set -e

echo "=========================================="
echo "咸鱼店铺采集器一键启动脚本"
echo "=========================================="

# 给脚本执行权限
echo "设置脚本权限..."
chmod +x install-docker.sh build.sh run-docker.sh

# 检查Docker是否安装
if ! command -v docker &> /dev/null; then
    echo "Docker未安装，开始自动安装..."
    ./install-docker.sh
    
    echo ""
    echo "Docker安装完成！请注销重新登录或运行以下命令："
    echo "  newgrp docker"
    echo "  然后重新运行此脚本: ./quick-start.sh"
    exit 0
fi

# 检查Docker是否可以运行
if ! docker ps &> /dev/null; then
    echo "Docker需要sudo权限或用户不在docker组中"
    echo "尝试启动Docker服务..."
    sudo systemctl start docker || {
        echo "无法启动Docker服务，请检查Docker安装"
        exit 1
    }
    
    # 检查用户是否在docker组中
    if ! groups $USER | grep -q docker; then
        echo "将用户添加到docker组..."
        sudo usermod -aG docker $USER
        echo ""
        echo "请注销重新登录或运行以下命令："
        echo "  newgrp docker"
        echo "  然后重新运行此脚本: ./quick-start.sh"
        exit 0
    fi
fi

# 检查镜像是否存在，如果不存在则构建
if ! docker images goofish-collector:latest --format "table {{.Repository}}" | grep -q goofish-collector; then
    echo "Docker镜像不存在，开始构建..."
    ./build.sh
fi

echo ""
echo "🎉 环境准备完成！启动采集器..."
echo ""

# 运行采集器
./run-docker.sh
