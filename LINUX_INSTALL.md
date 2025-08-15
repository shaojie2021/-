# Linux用户安装指南

## 🚀 一键安装（推荐）

最简单的方法，适用于大部分Linux发行版：

```bash
# 下载项目后，运行一键启动脚本
chmod +x quick-start.sh
./quick-start.sh
```

这个脚本会自动：
1. 检测并安装Docker
2. 构建采集器镜像
3. 启动采集器

## 🔧 分步安装

如果一键安装遇到问题，可以分步执行：

### 第一步：安装Docker

#### 自动安装（支持主流发行版）
```bash
chmod +x install-docker.sh
./install-docker.sh
```

#### 手动安装

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install docker.io docker-compose
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER
```

**CentOS/RHEL/Fedora:**
```bash
# CentOS/RHEL
sudo yum install docker docker-compose

# Fedora
sudo dnf install docker docker-compose

sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER
```

**Arch Linux:**
```bash
sudo pacman -S docker docker-compose
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER
```

**重要：** 安装完成后需要注销重新登录，或运行：
```bash
newgrp docker
```

### 第二步：构建镜像
```bash
chmod +x build.sh
./build.sh
```

### 第三步：运行采集器
```bash
chmod +x run-docker.sh
./run-docker.sh
```

## 📋 系统要求

- 任意主流Linux发行版（Ubuntu、Debian、CentOS、Fedora、Arch等）
- 至少2GB可用内存
- 至少1GB可用磁盘空间
- 稳定的网络连接

## 🎯 使用方法

### 交互式运行
```bash
./run-docker.sh
# 选择选项1，然后输入店铺URL
```

### 直接运行
```bash
docker run -it --rm \
  -v $(pwd)/output:/app/output \
  goofish-collector python run.py "https://www.goofish.com/personal?userId=133100664"
```

### 使用docker-compose
```bash
docker-compose run --rm goofish-collector
```

## 🐛 常见问题

### 1. 权限被拒绝
```
Error: permission denied while trying to connect to Docker daemon
```

**解决方案：**
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### 2. Docker服务未启动
```
Error: Cannot connect to the Docker daemon
```

**解决方案：**
```bash
sudo systemctl start docker
sudo systemctl enable docker
```

### 3. 端口被占用
如果遇到端口占用问题，可以停止相关容器：
```bash
docker ps
docker stop <container_id>
```

### 4. 内存不足
```bash
# 检查系统内存
free -h

# 如果内存不足，可以限制Docker内存使用
docker run -it --rm --memory=1g \
  -v $(pwd)/output:/app/output \
  goofish-collector
```

### 5. 网络问题
```bash
# 测试网络连接
docker run -it --rm goofish-collector ping www.goofish.com

# 如果网络有问题，可能需要配置代理
docker run -it --rm \
  -e HTTP_PROXY=http://proxy:port \
  -e HTTPS_PROXY=http://proxy:port \
  -v $(pwd)/output:/app/output \
  goofish-collector
```

## 🔧 高级配置

### 自定义配置
```bash
# 修改采集参数
docker run -it --rm \
  -e MAX_SCROLLS=20 \
  -e WAIT_TIME=5 \
  -v $(pwd)/output:/app/output \
  goofish-collector
```

### 后台运行
```bash
docker run -d --name goofish-collector \
  -v $(pwd)/output:/app/output \
  goofish-collector python run.py "店铺URL"

# 查看日志
docker logs -f goofish-collector

# 停止容器
docker stop goofish-collector
docker rm goofish-collector
```

### 批量采集
```bash
#!/bin/bash
SHOPS=(
  "https://www.goofish.com/personal?userId=133100664"
  "https://www.goofish.com/personal?userId=789012345"
)

for shop in "${SHOPS[@]}"; do
  echo "采集店铺: $shop"
  docker run -it --rm \
    -v $(pwd)/output:/app/output \
    goofish-collector python run.py "$shop"
  sleep 10  # 间隔10秒
done
```

## 📞 获取帮助

如果遇到问题：

1. 检查Docker版本：`docker --version`
2. 检查系统资源：`free -h` 和 `df -h`
3. 查看Docker日志：`docker logs <container_name>`
4. 重新构建镜像：`./build.sh`

## 🗑️ 卸载

如果需要完全卸载：

```bash
# 停止并删除所有容器
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)

# 删除镜像
docker rmi goofish-collector:latest

# 清理系统
docker system prune -a

# 卸载Docker（可选）
sudo apt remove docker.io docker-compose  # Ubuntu/Debian
sudo yum remove docker docker-compose     # CentOS/RHEL
```
