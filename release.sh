#!/bin/bash

# 项目发布脚本

set -e

echo "=========================================="
echo "咸鱼店铺采集器 - 项目发布脚本"
echo "=========================================="

# 检查是否在git仓库中
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "错误: 当前目录不是git仓库"
    exit 1
fi

# 检查工作区是否干净
if ! git diff-index --quiet HEAD --; then
    echo "错误: 工作区有未提交的更改，请先提交所有更改"
    git status
    exit 1
fi

# 获取当前版本
CURRENT_VERSION=$(git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0")
echo "当前版本: $CURRENT_VERSION"

# 提示用户输入新版本
echo ""
echo "请选择版本类型："
echo "1. 补丁版本 (x.x.X) - 修复bug"
echo "2. 小版本 (x.X.x) - 新功能"
echo "3. 大版本 (X.x.x) - 重大更新"
echo "4. 自定义版本"
echo ""
read -p "请选择 (1-4): " version_type

case $version_type in
    1)
        NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. -v OFS=. '{$NF = $NF + 1 ; print}')
        ;;
    2)
        NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. -v OFS=. '{$(NF-1) = $(NF-1) + 1; $NF = 0; print}')
        ;;
    3)
        NEW_VERSION=$(echo $CURRENT_VERSION | awk -F. -v OFS=. '{$1 = substr($1,1,1) substr($1,2) + 1; $2 = 0; $3 = 0; print}')
        ;;
    4)
        read -p "请输入版本号 (格式: vX.Y.Z): " NEW_VERSION
        if [[ ! $NEW_VERSION =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            echo "错误: 版本号格式不正确"
            exit 1
        fi
        ;;
    *)
        echo "无效选择"
        exit 1
        ;;
esac

echo "新版本: $NEW_VERSION"
read -p "确认发布版本 $NEW_VERSION? (y/N): " confirm

if [[ $confirm != [yY] ]]; then
    echo "发布已取消"
    exit 0
fi

# 更新版本信息（如果有版本文件）
if [ -f "version.py" ]; then
    echo "__version__ = '${NEW_VERSION#v}'" > version.py
    git add version.py
fi

# 生成更新日志
echo ""
echo "生成更新日志..."
CHANGELOG_FILE="CHANGELOG.md"
if [ ! -f "$CHANGELOG_FILE" ]; then
    cat > "$CHANGELOG_FILE" << EOF
# 更新日志

所有重要更改都会记录在此文件中。

## [$NEW_VERSION] - $(date +%Y-%m-%d)

### 新增
- 请手动添加新功能说明

### 修改
- 请手动添加修改说明

### 修复
- 请手动添加修复说明

EOF
else
    # 在现有CHANGELOG前面插入新版本
    temp_file=$(mktemp)
    cat > "$temp_file" << EOF
# 更新日志

所有重要更改都会记录在此文件中。

## [$NEW_VERSION] - $(date +%Y-%m-%d)

### 新增
- 请手动添加新功能说明

### 修改
- 请手动添加修改说明

### 修复
- 请手动添加修复说明

EOF
    tail -n +3 "$CHANGELOG_FILE" >> "$temp_file"
    mv "$temp_file" "$CHANGELOG_FILE"
fi

echo "请编辑 $CHANGELOG_FILE 文件，添加本次更新的详细信息"
read -p "按回车键继续..."

# 提交更改
git add .
git commit -m "chore: bump version to $NEW_VERSION" || echo "没有新的更改需要提交"

# 创建标签
echo "创建Git标签..."
git tag -a "$NEW_VERSION" -m "Release $NEW_VERSION"

# 推送到远程仓库
echo "推送到远程仓库..."
git push origin main || git push origin master
git push origin "$NEW_VERSION"

echo ""
echo "✅ 发布完成！"
echo "版本: $NEW_VERSION"
echo "标签已创建并推送到远程仓库"
echo ""
echo "后续步骤:"
echo "1. GitHub Actions 将自动构建 Docker 镜像"
echo "2. 在 GitHub 上创建 Release 页面"
echo "3. 更新项目文档（如有需要）"
echo ""
echo "GitHub Release URL:"
echo "https://github.com/shaojie2021/xianyu_shop/releases/new?tag=$NEW_VERSION"
