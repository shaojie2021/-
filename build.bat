@echo off
chcp 65001 >nul

echo ==========================================
echo 咸鱼店铺采集器 Docker 构建脚本
echo ==========================================

:: 检查Docker是否安装
docker --version >nul 2>&1
if errorlevel 1 (
    echo 错误: 未找到Docker，请先安装Docker Desktop
    pause
    exit /b 1
)

:: 检查docker-compose是否安装
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo 警告: 未找到docker-compose，将使用纯Docker命令
    set USE_COMPOSE=false
) else (
    set USE_COMPOSE=true
)

echo 开始构建Docker镜像...

if "%USE_COMPOSE%"=="true" (
    :: 使用docker-compose构建
    echo 使用docker-compose构建...
    docker-compose build --no-cache
    
    if errorlevel 0 (
        echo ✅ 构建成功！
        echo.
        echo 使用方法：
        echo 1. 交互式运行：
        echo    docker-compose run --rm goofish-collector
        echo.
        echo 2. 直接传递店铺URL：
        echo    docker-compose run --rm goofish-collector python run.py "店铺URL"
        echo.
        echo 3. 后台运行：
        echo    docker-compose up -d
    ) else (
        echo ❌ 构建失败！
        pause
        exit /b 1
    )
) else (
    :: 使用纯Docker命令构建
    echo 使用Docker命令构建...
    docker build -t goofish-collector:latest .
    
    if errorlevel 0 (
        echo ✅ 构建成功！
        echo.
        echo 使用方法：
        echo 1. 交互式运行：
        echo    docker run -it --rm -v %cd%/output:/app/output goofish-collector
        echo.
        echo 2. 直接传递店铺URL：
        echo    docker run -it --rm -v %cd%/output:/app/output goofish-collector python run.py "店铺URL"
    ) else (
        echo ❌ 构建失败！
        pause
        exit /b 1
    )
)

echo.
echo ==========================================
echo 构建完成！查看 DOCKER_README.md 了解详细使用方法
echo ==========================================
pause
