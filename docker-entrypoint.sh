#!/bin/bash

# 启动虚拟显示器 (用于无头模式的Chrome)
Xvfb :99 -screen 0 1920x1080x24 &

# 等待一下让Xvfb启动
sleep 2

# 设置Chrome相关环境变量
export DISPLAY=:99
export CHROME_BIN=/usr/bin/google-chrome
export CHROME_PATH=/usr/bin/google-chrome

# 打印启动信息
echo "=========================================="
echo "咸鱼店铺商品采集器 Docker 版本"
echo "=========================================="
echo "Chrome版本: $(google-chrome --version)"
echo "Python版本: $(python --version)"
echo "工作目录: $(pwd)"
echo "=========================================="

# 如果没有提供参数，显示使用说明
if [ $# -eq 0 ]; then
    echo "使用方法："
    echo "  docker run -it goofish-collector [店铺URL]"
    echo ""
    echo "示例："
    echo "  docker run -it goofish-collector \"https://www.goofish.com/personal?userId=133100664\""
    echo ""
    echo "或者交互式运行："
    echo "  docker run -it goofish-collector"
    echo ""
fi

# 执行传入的命令
exec "$@"
