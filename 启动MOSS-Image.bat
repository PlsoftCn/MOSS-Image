@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title MOSS-Image 启动器

echo ==========================================
echo   MOSS-Image 本地启动器
echo   目录: %CD%
echo ==========================================
echo.

where python >nul 2>nul
if errorlevel 1 (
    echo [错误] 未找到 python，请先安装 Python 3.10+ 并勾选 Add to PATH。
    pause
    exit /b 1
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PYVER=%%v
echo [信息] 系统 Python: %PYVER%  ^(项目要求 ^>=3.10^)
if exist ".venv\Scripts\python.exe" (echo [信息] 已存在虚拟环境 .venv) else (echo [提示] 尚未创建虚拟环境，选 1 会自动建)

where nvidia-smi >nul 2>nul
if errorlevel 1 (
    echo [警告] 未检测到 NVIDIA 显卡 / nvidia-smi，将只能走 CPU 或 MPS，速度很慢。
) else (
    for /f "skip=1 tokens=*" %%g in ('nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2^>nul') do echo [信息] GPU: %%g
)

echo.
echo [1] 创建虚拟环境并安装依赖  ^(pip install -r requirements.txt + ^[ui^]^)
echo [2] 启动 Gradio 界面        ^(python gradio_app.py --model OpenMOSS-Team/MOSS-Image-Base^)
echo [3] 低显存模式启动          ^(--profile minimal，显存 ^<12 GiB 时用^)
echo [4] 环境自检               ^(python / torch / 显存 / 模型缓存^)
echo [0] 退出
echo.
set /p CHOICE=请选择 [0-4]: 

if "%CHOICE%"=="1" (
    if not exist ".venv\Scripts\python.exe" (
        echo [1/3] 创建虚拟环境...
        python -m venv .venv
    )
    echo [2/3] 升级 pip...
    ".venv\Scripts\python.exe" -m pip install --upgrade pip
    echo [3/3] 安装依赖 ^(首次下载 torch 体积较大，请耐心等^)...
    ".venv\Scripts\python.exe" -m pip install -r requirements.txt
    ".venv\Scripts\python.exe" -m pip install -e ".[ui]"
    echo.
    echo 依赖安装结束。若报错请把最后 20 行贴给助手。
    pause
    exit /b 0
)
if "%CHOICE%"=="2" (
    if not exist ".venv\Scripts\python.exe" (echo [错误] 请先选 1 安装依赖。& pause & exit /b 1)
    ".venv\Scripts\python.exe" gradio_app.py --model OpenMOSS-Team/MOSS-Image-Base
    pause
    exit /b 0
)
if "%CHOICE%"=="3" (
    if not exist ".venv\Scripts\python.exe" (echo [错误] 请先选 1 安装依赖。& pause & exit /b 1)
    ".venv\Scripts\python.exe" gradio_app.py --profile minimal --model OpenMOSS-Team/MOSS-Image-Base
    pause
    exit /b 0
)
if "%CHOICE%"=="4" (
    echo [1] Python: 
    if exist ".venv\Scripts\python.exe" ( ".venv\Scripts\python.exe" -c "import sys;print(sys.version)" ) else ( python -c "import sys;print(sys.version)" )
    echo [2] torch / GPU:
    if exist ".venv\Scripts\python.exe" ( ".venv\Scripts\python.exe" -c "import torch;print('torch',torch.__version__,'cuda',torch.cuda.is_available())" ) else ( echo   未装虚拟环境，跳过 )
    echo [3] 模型缓存目录 %USERPROFILE%\.cache\huggingface
    if exist "%USERPROFILE%\.cache\huggingface" ( dir /b "%USERPROFILE%\.cache\huggingface" ) else ( echo   空：模型尚未下载 )
    pause
    exit /b 0
)
exit /b 0
