# 贡献指南

感谢您对咸鱼店铺采集器项目的关注！我们欢迎所有形式的贡献。

## 🚀 如何贡献

### 报告问题

如果您发现了bug或有功能建议，请：

1. 在[Issues](https://github.com/shaojie2021/xianyu_shop/issues)中搜索是否已有相关问题
2. 如果没有，请创建新的issue，包含：
   - 清晰的标题和描述
   - 重现步骤（如果是bug）
   - 期望的行为
   - 实际的行为
   - 环境信息（操作系统、Docker版本等）

### 提交代码

1. **Fork 项目**
   ```bash
   # 点击GitHub页面右上角的Fork按钮
   ```

2. **克隆您的Fork**
   ```bash
   git clone https://github.com/shaojie2021/xianyu_shop.git
   cd xianyu_shop
   ```

3. **创建功能分支**
   ```bash
   git checkout -b feature/your-feature-name
   # 或
   git checkout -b fix/your-bug-fix
   ```

4. **进行开发**
   - 遵循现有的代码风格
   - 添加必要的测试
   - 更新文档

5. **测试您的更改**
   ```bash
   # 构建Docker镜像
   docker build -t goofish-collector-test .
   
   # 测试基本功能
   docker run --rm goofish-collector-test python --version
   docker run --rm goofish-collector-test python -c "import goofish_collector; print('Import successful')"
   ```

6. **提交更改**
   ```bash
   git add .
   git commit -m "feat: add new feature" # 使用语义化提交信息
   ```

7. **推送到您的Fork**
   ```bash
   git push origin feature/your-feature-name
   ```

8. **创建Pull Request**
   - 在GitHub上点击"New Pull Request"
   - 填写PR模板
   - 等待代码审查

## 📝 提交信息规范

请使用语义化提交信息：

- `feat:` 新功能
- `fix:` 修复bug
- `docs:` 文档更新
- `style:` 代码格式调整
- `refactor:` 代码重构
- `test:` 测试相关
- `chore:` 构建或辅助工具更改

示例：
```
feat: add support for multiple shop URLs
fix: resolve Chrome driver compatibility issue
docs: update installation instructions
```

## 🧪 开发环境设置

### 使用Docker开发
```bash
# 构建开发镜像
docker build -t goofish-collector-dev .

# 挂载源码进行开发
docker run -it --rm \
  -v $(pwd):/app \
  -v $(pwd)/output:/app/output \
  goofish-collector-dev bash
```

### 本地开发
```bash
# 创建虚拟环境
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 或
venv\Scripts\activate     # Windows

# 安装依赖
pip install -r requirements.txt

# 运行测试
python run.py
```

## 🔍 代码审查标准

提交的代码应该：

1. **功能完整** - 确保新功能完全实现
2. **代码质量** - 遵循Python PEP 8规范
3. **文档完善** - 重要功能需要添加文档
4. **测试覆盖** - 关键功能需要测试
5. **兼容性** - 确保Docker环境下正常运行

## 🎯 开发重点

当前项目欢迎以下类型的贡献：

### 高优先级
- 🐛 Bug修复
- 📈 性能优化
- 🔒 安全性改进
- 📱 跨平台兼容性

### 中优先级
- ✨ 新功能（如支持更多网站）
- 📚 文档改进
- 🧪 测试覆盖率提升
- 🔧 配置选项扩展

### 低优先级
- 🎨 UI/UX改进
- 📦 依赖更新
- 🏗️ 代码重构

## 📋 PR检查清单

提交PR前请确保：

- [ ] 代码能够正常运行
- [ ] Docker镜像能够成功构建
- [ ] 更新了相关文档
- [ ] 遵循了提交信息规范
- [ ] 测试了主要功能
- [ ] 没有引入新的安全风险

## 🤝 行为准则

参与本项目的所有人都应该：

- 尊重他人，保持友善
- 接受建设性的批评
- 专注于对社区最有利的事情
- 对其他社区成员表示同理心

## 📞 获取帮助

如果您需要帮助：

1. 查看[文档](README.md)和[FAQ](FAQ.md)
2. 在[Discussions](https://github.com/shaojie2021/xianyu_shop/discussions)中提问
3. 在[Issues](https://github.com/shaojie2021/xianyu_shop/issues)中报告问题

## 🎉 贡献者

感谢所有为项目做出贡献的开发者！

<!-- 这里会自动显示贡献者列表 -->

---

## 📤 项目维护者指南

### 发布新版本

使用项目提供的发布脚本：

```bash
chmod +x release.sh
./release.sh
```

### GitHub项目设置

如果您是项目维护者，需要设置GitHub仓库：

1. **创建GitHub仓库**
2. **上传代码**：
   ```bash
   git init
   git add .
   git commit -m "feat: initial commit"
   git remote add origin https://github.com/shaojie2021/xianyu_shop.git
   git push -u origin main
   ```
3. **设置GitHub Actions密钥**（可选）：
   - `DOCKER_USERNAME`: Docker Hub用户名
   - `DOCKER_PASSWORD`: Docker Hub密码

### 替换占位符

在所有文件中替换：
- `YOUR_USERNAME` → shaojie2021
- `YOUR_REPO_NAME` → xianyu_shop

---

再次感谢您的贡献！每一个贡献都让这个项目变得更好。
