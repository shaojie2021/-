#!/bin/bash

# 咸鱼店铺采集器 Docker 运行脚本 (Linux版)

set -e

echo "=========================================="
echo "咸鱼店铺采集器 Docker 运行脚本"
echo "=========================================="

# 检查Docker是否运行
if ! docker ps &> /dev/null; then
    echo "错误: Docker未运行或未安装，请先安装并启动Docker"
    echo "Ubuntu/Debian安装命令:"
    echo "  sudo apt update && sudo apt install docker.io docker-compose"
    echo "  sudo systemctl start docker"
    echo "  sudo usermod -aG docker \$USER"
    echo ""
    echo "CentOS/RHEL安装命令:"
    echo "  sudo yum install docker docker-compose"
    echo "  sudo systemctl start docker"
    echo "  sudo usermod -aG docker \$USER"
    exit 1
fi

# 检查镜像是否存在
if ! docker images goofish-collector:latest --format "table {{.Repository}}" | grep -q goofish-collector; then
    echo "镜像不存在，开始构建..."
    ./build.sh
    if [ $? -ne 0 ]; then
        echo "构建失败，退出"
        exit 1
    fi
fi

# 创建输出目录
mkdir -p output

echo ""
echo "请选择运行方式："
echo "1. 交互式运行（手动输入店铺URL）"
echo "2. 直接传递店铺URL"
echo "3. 使用docker-compose运行"
echo "4. 退出"
echo ""
read -p "请选择 (1-4): " choice

case $choice in
    1)
        echo "启动交互式模式..."
        docker run -it --rm \
            -v "$(pwd)/output:/app/output" \
            -v "$(pwd)/logs:/app/logs" \
            goofish-collector
        ;;
    2)
        read -p "请输入店铺URL: " shop_url
        if [ -n "$shop_url" ]; then
            echo "开始采集: $shop_url"
            docker run -it --rm \
                -v "$(pwd)/output:/app/output" \
                -v "$(pwd)/logs:/app/logs" \
                goofish-collector python run.py "$shop_url"
        else
            echo "错误: 请提供有效的店铺URL"
            exit 1
        fi
        ;;
    3)
        echo "使用docker-compose运行..."
        if command -v docker-compose &> /dev/null; then
            docker-compose run --rm goofish-collector
        else
            echo "错误: 未找到docker-compose，请先安装"
            echo "安装命令: sudo apt install docker-compose"
            exit 1
        fi
        ;;
    4)
        echo "退出程序"
        exit 0
        ;;
    *)
        echo "无效选择，退出程序"
        exit 1
        ;;
esac

echo ""
echo "采集完成！结果保存在 output/ 目录中"
