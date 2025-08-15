@echo off
chcp 65001 >nul

echo ==========================================
echo 咸鱼店铺采集器 Docker 运行脚本
echo ==========================================

:: 检查Docker是否运行
docker ps >nul 2>&1
if errorlevel 1 (
    echo 错误: Docker未运行或未安装，请先启动Docker Desktop
    pause
    exit /b 1
)

:: 检查镜像是否存在
docker images goofish-collector:latest --format "table {{.Repository}}" | findstr goofish-collector >nul
if errorlevel 1 (
    echo 镜像不存在，开始构建...
    call build.bat
    if errorlevel 1 (
        echo 构建失败，退出
        pause
        exit /b 1
    )
)

:: 创建输出目录
if not exist "output" mkdir output

echo.
echo 请选择运行方式：
echo 1. 交互式运行（手动输入店铺URL）
echo 2. 直接传递店铺URL
echo 3. 退出
echo.
set /p choice=请选择 (1-3): 

if "%choice%"=="1" (
    echo 启动交互式模式...
    docker run -it --rm -v %cd%/output:/app/output goofish-collector
) else if "%choice%"=="2" (
    set /p shop_url=请输入店铺URL: 
    if not "!shop_url!"=="" (
        echo 开始采集: !shop_url!
        docker run -it --rm -v %cd%/output:/app/output goofish-collector python run.py "!shop_url!"
    ) else (
        echo 错误: 请提供有效的店铺URL
    )
) else if "%choice%"=="3" (
    echo 退出程序
    exit /b 0
) else (
    echo 无效选择，退出程序
)

pause
