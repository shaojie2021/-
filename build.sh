#!/bin/bash

# 咸鱼店铺采集器 Docker 构建脚本

set -e  # 遇到错误时退出

echo "=========================================="
echo "咸鱼店铺采集器 Docker 构建脚本"
echo "=========================================="

# 检查Docker是否安装
if ! command -v docker &> /dev/null; then
    echo "错误: 未找到Docker，请先安装Docker"
    exit 1
fi

# 检查docker-compose是否安装
if ! command -v docker-compose &> /dev/null; then
    echo "警告: 未找到docker-compose，将使用纯Docker命令"
    USE_COMPOSE=false
else
    USE_COMPOSE=true
fi

echo "开始构建Docker镜像..."

if [ "$USE_COMPOSE" = true ]; then
    # 使用docker-compose构建
    echo "使用docker-compose构建..."
    docker-compose build --no-cache
    
    if [ $? -eq 0 ]; then
        echo "✅ 构建成功！"
        echo ""
        echo "使用方法："
        echo "1. 交互式运行："
        echo "   docker-compose run --rm goofish-collector"
        echo ""
        echo "2. 直接传递店铺URL："
        echo "   docker-compose run --rm goofish-collector python run.py \"店铺URL\""
        echo ""
        echo "3. 后台运行："
        echo "   docker-compose up -d"
    else
        echo "❌ 构建失败！"
        exit 1
    fi
else
    # 使用纯Docker命令构建
    echo "使用Docker命令构建..."
    docker build -t goofish-collector:latest .
    
    if [ $? -eq 0 ]; then
        echo "✅ 构建成功！"
        echo ""
        echo "使用方法："
        echo "1. 交互式运行："
        echo "   docker run -it --rm -v \$(pwd)/output:/app/output goofish-collector"
        echo ""
        echo "2. 直接传递店铺URL："
        echo "   docker run -it --rm -v \$(pwd)/output:/app/output goofish-collector python run.py \"店铺URL\""
    else
        echo "❌ 构建失败！"
        exit 1
    fi
fi

echo ""
echo "=========================================="
echo "构建完成！查看 DOCKER_README.md 了解详细使用方法"
echo "=========================================="
