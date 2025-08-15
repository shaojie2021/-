# 咸鱼店铺商品采集器 - Docker版本

这是一个Docker化的咸鱼店铺商品采集器，可以让用户无需安装Python环境和Chrome浏览器，直接通过Docker运行。

## 🚀 快速开始

### Linux用户

#### 自动安装Docker（推荐）
```bash
# 1. 给脚本执行权限
chmod +x install-docker.sh build.sh run-docker.sh

# 2. 自动安装Docker（支持Ubuntu/Debian/CentOS/Fedora/Arch）
./install-docker.sh

# 3. 注销重新登录或运行
newgrp docker

# 4. 构建镜像
./build.sh

# 5. 运行采集器
./run-docker.sh
```

#### 手动安装Docker
如果自动安装失败，请参考以下命令：

**Ubuntu/Debian:**
```bash
# 安装Docker
sudo apt update
sudo apt install docker.io docker-compose
sudo systemctl start docker
sudo usermod -aG docker $USER

# 注销重新登录后
chmod +x build.sh run-docker.sh
./build.sh
./run-docker.sh
```

**CentOS/RHEL:**
```bash
# 安装Docker
sudo yum install docker docker-compose
sudo systemctl start docker
sudo usermod -aG docker $USER

# 注销重新登录后
chmod +x build.sh run-docker.sh
./build.sh
./run-docker.sh
```

**Arch Linux:**
```bash
# 安装Docker
sudo pacman -S docker docker-compose
sudo systemctl start docker
sudo usermod -aG docker $USER

# 注销重新登录后
chmod +x build.sh run-docker.sh
./build.sh
./run-docker.sh
```

### Windows用户

直接双击运行：
- `build.bat` - 构建镜像
- `run-docker.bat` - 运行采集器

### 方法一：使用docker-compose（推荐）

1. **克隆项目文件**
   ```bash
   git clone https://github.com/shaojie2021/xianyu_shop.git
   cd xianyu_shop
   ```

2. **构建并运行**
   ```bash
   docker-compose up --build
   ```

3. **运行采集器**
   ```bash
   # 交互式运行（手动输入店铺URL）
   docker-compose run --rm goofish-collector
   
   # 或者直接传递店铺URL
   docker-compose run --rm goofish-collector python run.py "https://www.goofish.com/personal?userId=133100664"
   ```

### 方法二：使用预构建镜像（最简单）

直接使用GitHub自动构建的镜像：

```bash
# 从GitHub Container Registry拉取
docker pull ghcr.io/shaojie2021/xianyu_shop:latest

# 运行采集器
docker run -it --rm \
  -v $(pwd)/output:/app/output \
  ghcr.io/shaojie2021/xianyu_shop:latest
```

### 方法三：使用Docker命令

1. **克隆并构建镜像**
   ```bash
   git clone https://github.com/shaojie2021/xianyu_shop.git
   cd xianyu_shop
   docker build -t goofish-collector .
   ```

2. **运行容器**
   ```bash
   # 交互式运行
   docker run -it --rm \
     -v $(pwd)/output:/app/output \
     goofish-collector
   
   # 直接传递店铺URL
   docker run -it --rm \
     -v $(pwd)/output:/app/output \
     goofish-collector python run.py "https://www.goofish.com/personal?userId=133100664"
   ```

## 📋 系统要求

- Docker 20.0+
- Docker Compose 1.27+
- 至少2GB可用内存
- 稳定的网络连接

## 🔧 配置说明

### 环境变量

可以通过环境变量自定义配置：

```bash
docker run -it --rm \
  -e SHOP_URL="https://www.goofish.com/personal?userId=133100664" \
  -e MAX_SCROLLS=20 \
  -v $(pwd)/output:/app/output \
  goofish-collector
```

### 挂载卷

- `/app/output` - 采集结果输出目录
- `/app/logs` - 日志文件目录

## 📁 输出文件

采集完成后，结果文件会保存在 `output/` 目录中：

- `goofish_products_YYYYMMDD_HHMMSS.json` - 详细的商品信息JSON文件
- 控制台会直接输出清洁的商品链接列表

## 🎯 使用示例

### 基础使用
```bash
# 使用docker-compose
docker-compose run --rm goofish-collector

# 使用docker命令
docker run -it --rm -v $(pwd)/output:/app/output goofish-collector
```

### 批量采集多个店铺
```bash
#!/bin/bash
SHOPS=(
  "https://www.goofish.com/personal?userId=133100664"
  "https://www.goofish.com/personal?userId=789012345"
  "https://www.goofish.com/personal?userId=456789123"
)

for shop in "${SHOPS[@]}"; do
  echo "采集店铺: $shop"
  docker run -it --rm \
    -v $(pwd)/output:/app/output \
    goofish-collector python run.py "$shop"
  sleep 10  # 间隔10秒避免过于频繁
done
```

### Windows用户
```cmd
# PowerShell
docker run -it --rm -v ${PWD}/output:/app/output goofish-collector

# Command Prompt
docker run -it --rm -v %cd%/output:/app/output goofish-collector
```

## 🛠️ 故障排除

### 常见问题

1. **Chrome启动失败**
   ```
   解决方案：确保Docker有足够的内存分配（至少2GB）
   ```

2. **网络连接问题**
   ```bash
   # 检查网络连接
   docker run -it --rm goofish-collector ping www.goofish.com
   ```

3. **权限问题**
   ```bash
   # Linux/Mac用户可能需要调整输出目录权限
   chmod 755 output/
   ```

4. **内存不足**
   ```bash
   # 增加Docker内存限制
   docker run -it --rm --memory=2g -v $(pwd)/output:/app/output goofish-collector
   ```

### 调试模式

如果需要调试，可以进入容器：

```bash
# 进入容器shell
docker run -it --rm goofish-collector bash

# 在容器内手动运行
python run.py
```

## 📊 性能优化

### 资源配置

在 `docker-compose.yml` 中可以调整资源限制：

```yaml
deploy:
  resources:
    limits:
      memory: 4G      # 增加内存限制
      cpus: '2.0'     # 增加CPU限制
```

### 并发采集

```bash
# 并发采集多个店铺（注意控制并发数量）
for i in {1..3}; do
  docker run -d --name collector-$i \
    -v $(pwd)/output:/app/output \
    goofish-collector python run.py "$shop_url_$i" &
done
wait
```

## 🔒 安全注意事项

1. **使用频率控制**：避免过于频繁的请求
2. **遵守网站规则**：遵守robots.txt和使用条款
3. **数据使用**：仅用于学习和研究目的
4. **网络安全**：在安全的网络环境中运行

## 🆕 版本更新

### 更新镜像
```bash
# 重新构建镜像
docker-compose build --no-cache

# 或者
docker build --no-cache -t goofish-collector .
```

### 清理旧镜像
```bash
# 清理未使用的镜像
docker image prune

# 强制清理所有未使用的镜像
docker image prune -a
```

## 📞 技术支持

如果遇到问题，请检查：

1. Docker和Docker Compose版本
2. 系统内存是否充足（推荐4GB+）
3. 网络连接是否正常
4. 输出目录权限是否正确

## 📄 许可证

本项目仅用于学习和研究目的，请遵守相关法律法规和网站使用条款。
