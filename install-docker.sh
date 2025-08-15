#!/bin/bash

# Docker 自动安装脚本 (适用于 Ubuntu/Debian/CentOS)

set -e

echo "=========================================="
echo "Docker 自动安装脚本"
echo "=========================================="

# 检测操作系统
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VERSION=$VERSION_ID
else
    echo "无法检测操作系统类型"
    exit 1
fi

echo "检测到操作系统: $OS $VERSION"

# 检查是否已安装Docker
if command -v docker &> /dev/null; then
    echo "Docker已安装，版本: $(docker --version)"
    
    # 检查Docker服务是否运行
    if ! docker ps &> /dev/null; then
        echo "启动Docker服务..."
        sudo systemctl start docker
        sudo systemctl enable docker
    fi
    
    # 检查用户是否在docker组中
    if ! groups $USER | grep -q docker; then
        echo "将用户 $USER 添加到docker组..."
        sudo usermod -aG docker $USER
        echo "请注销并重新登录以使组权限生效，或运行: newgrp docker"
    fi
    
    echo "Docker已就绪！"
    exit 0
fi

echo "开始安装Docker..."

case $OS in
    ubuntu|debian)
        echo "使用 apt 安装Docker..."
        
        # 更新包索引
        sudo apt update
        
        # 安装必要的包
        sudo apt install -y \
            apt-transport-https \
            ca-certificates \
            curl \
            gnupg \
            lsb-release
        
        # 添加Docker官方GPG密钥
        curl -fsSL https://download.docker.com/linux/$OS/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
        
        # 添加Docker仓库
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/$OS $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
        
        # 更新包索引
        sudo apt update
        
        # 安装Docker
        sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
        
        # 安装docker-compose
        sudo apt install -y docker-compose
        ;;
        
    centos|rhel|fedora)
        echo "使用 yum/dnf 安装Docker..."
        
        if command -v dnf &> /dev/null; then
            PKG_MANAGER="dnf"
        else
            PKG_MANAGER="yum"
        fi
        
        # 安装必要的包
        sudo $PKG_MANAGER install -y yum-utils
        
        # 添加Docker仓库
        sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
        
        # 安装Docker
        sudo $PKG_MANAGER install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
        
        # 安装docker-compose
        sudo $PKG_MANAGER install -y docker-compose || {
            echo "通过pip安装docker-compose..."
            sudo pip3 install docker-compose
        }
        ;;
        
    arch)
        echo "使用 pacman 安装Docker..."
        sudo pacman -Syu --noconfirm docker docker-compose
        ;;
        
    *)
        echo "不支持的操作系统: $OS"
        echo "请手动安装Docker:"
        echo "1. 访问 https://docs.docker.com/engine/install/"
        echo "2. 选择您的操作系统"
        echo "3. 按照官方文档安装"
        exit 1
        ;;
esac

# 启动Docker服务
echo "启动Docker服务..."
sudo systemctl start docker
sudo systemctl enable docker

# 将用户添加到docker组
echo "将用户 $USER 添加到docker组..."
sudo usermod -aG docker $USER

# 测试Docker安装
echo "测试Docker安装..."
if sudo docker run --rm hello-world &> /dev/null; then
    echo "✅ Docker安装成功！"
    echo ""
    echo "注意事项："
    echo "1. 请注销并重新登录以使docker组权限生效"
    echo "2. 或者运行: newgrp docker"
    echo "3. 然后可以运行: ./build.sh 来构建采集器镜像"
else
    echo "❌ Docker安装可能有问题，请检查"
    exit 1
fi

echo ""
echo "=========================================="
echo "Docker安装完成！"
echo "=========================================="
