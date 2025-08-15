# 咸鱼店铺商品链接采集器

[![Docker Build](https://github.com/shaojie2021/xianyu_shop/actions/workflows/docker-build.yml/badge.svg)](https://github.com/shaojie2021/xianyu_shop/actions/workflows/docker-build.yml)
[![Docker Image](https://img.shields.io/docker/image-size/shaojie2021/goofish-collector/latest)](https://hub.docker.com/r/shaojie2021/goofish-collector)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

一个功能完整的咸鱼(Goofish)店铺商品信息采集工具，支持自动滚动页面、提取商品链接、过滤已售出商品和去重功能。

## 功能特点

✅ **URL自动清理**: 自动清理URL参数，只保留必要的userId参数  
✅ **智能滚动**: 使用Selenium自动滚动页面加载更多商品  
✅ **数据提取**: 提取商品标题、价格、卖家、链接等完整信息  
✅ **智能过滤**: 自动过滤已售出商品和重复链接  
✅ **结果保存**: 保存为JSON格式，便于后续处理  
✅ **详细日志**: 记录采集过程，便于调试和监控  

## 🚀 快速开始

### 从GitHub安装

```bash
# 克隆项目
git clone https://github.com/shaojie2021/xianyu_shop.git
cd xianyu_shop

# 选择安装方式（推荐Docker）
```

## 环境要求

### Docker方式（推荐）
- Docker 20.0+
- Docker Compose 1.27+
- 至少2GB内存

### 本地安装方式
- Python 3.7+
- Chrome浏览器
- ChromeDriver (自动下载)

## 安装方式

### 方式一：Docker安装（推荐）

使用Docker可以避免环境配置问题，一键运行：

#### Linux用户

**一键安装（推荐）：**
```bash
# 克隆项目
git clone https://github.com/shaojie2021/xianyu_shop.git
cd xianyu_shop

# 一键启动
chmod +x quick-start.sh
./quick-start.sh
```

**分步安装：**
```bash
# 1. 给脚本执行权限
chmod +x install-docker.sh build.sh run-docker.sh

# 2. 自动安装Docker（可选，如果未安装）
./install-docker.sh

# 3. 构建和运行
./build.sh
./run-docker.sh
```

📖 **详细的Linux安装指南：** [LINUX_INSTALL.md](LINUX_INSTALL.md)

#### Windows用户
```bash
# 1. 克隆项目
git clone https://github.com/shaojie2021/xianyu_shop.git
cd xianyu_shop

# 2. 构建Docker镜像
build.bat

# 3. 运行采集器
run-docker.bat
```

#### 通用方法
```bash
# 使用docker-compose
docker-compose build
docker-compose run --rm goofish-collector
```

详细的Docker使用说明请查看 [DOCKER_README.md](DOCKER_README.md)

### 方式二：本地安装

```bash
pip install -r requirements.txt
```

## 快速使用

### 方法1: 使用简化脚本

```bash
python run_collector.py
```

然后输入店铺URL，例如:
```
https://www.goofish.com/personal?spm=a21ybx.item.itemHeader.1.5e723da6B88pVm&userId=133100664
```

### 方法2: 命令行参数

```bash
python run_collector.py "https://www.goofish.com/personal?userId=133100664"
```

### 方法3: 直接调用主程序

```bash
python goofish_collector.py
```

## 功能详解

### 1. URL处理功能

程序会自动将输入的URL:
```
https://www.goofish.com/personal?spm=a21ybx.item.itemHeader.1.5e723da6B88pVm&userId=133100664
```

转换为清理后的URL:
```
https://www.goofish.com/personal?userId=133100664
```

### 2. 页面滚动功能

使用JavaScript自动滚动页面:
```javascript
window.scrollTo(0, document.body.scrollHeight)
```

- 自动检测页面高度变化
- 支持设置最大滚动次数
- 智能停止当没有新内容时

### 3. 商品信息提取

从HTML中提取以下信息:
- 商品标题
- 商品价格
- 卖家名称
- 商品链接
- 售出状态

### 4. 过滤功能

- **已售出过滤**: 检测`maskWrap--Wvn7jvNG`类名，自动跳过已售出商品
- **重复链接过滤**: 使用Set数据结构自动去重

## 配置选项

在 `config.py` 中可以调整以下参数:

```python
COLLECTOR_CONFIG = {
    'headless': False,      # 是否无头模式
    'wait_time': 3,         # 页面加载等待时间
    'max_scrolls': 15,      # 最大滚动次数
    'scroll_pause': 2.0,    # 滚动间隔时间
    'output_dir': 'output', # 输出目录
}
```

## 输出格式

采集结果保存为JSON格式:

```json
{
  "collected_at": "2024-01-15T10:30:00",
  "total_count": 50,
  "products": [
    {
      "title": "商品标题",
      "url": "https://www.goofish.com/item?id=123456",
      "price": "¥79.99",
      "seller": "店铺名称",
      "is_sold_out": false,
      "collected_at": "2024-01-15T10:30:00"
    }
  ]
}
```

## 文件结构

```
.
├── goofish_collector.py    # 主采集器类
├── run_collector.py        # 简化运行脚本
├── config.py              # 配置文件
├── requirements.txt       # 依赖文件
├── README.md             # 说明文档
├── output/               # 输出目录
└── goofish_collector.log # 日志文件
```

## 使用示例

```python
from goofish_collector import GoofishCollector

# 创建采集器实例
collector = GoofishCollector(headless=True, wait_time=3)

# 采集店铺商品
shop_url = "https://www.goofish.com/personal?userId=133100664"
products = collector.collect_shop_products(shop_url, max_scrolls=10)

# 保存结果
if products:
    output_file = collector.save_results(products)
    print(f"采集到 {len(products)} 个商品，结果保存至: {output_file}")
```

## 注意事项

1. **Chrome浏览器**: 确保安装了Chrome浏览器
2. **网络环境**: 需要能够正常访问咸鱼网站
3. **反爬虫**: 程序已加入反检测措施，但请合理使用
4. **使用频率**: 建议适当控制采集频率，避免给服务器造成压力

## 故障排除

### 1. ChromeDriver问题
如果遇到ChromeDriver相关错误:
```bash
pip install webdriver-manager
```

### 2. 权限问题
确保Python脚本有写入权限:
```bash
chmod +x run_collector.py
```

### 3. 网络问题
检查网络连接和防火墙设置

## 更新日志

- v1.0.0: 初始版本，支持基本采集功能
- 支持URL参数清理
- 支持页面自动滚动
- 支持商品信息提取
- 支持已售出和重复过滤

## 免责声明

本工具仅用于学习和研究目的，请遵守网站的使用条款和robots.txt文件。使用者需要对使用本工具产生的任何后果负责。
