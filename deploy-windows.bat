@echo off
rem ============================================================
rem  MusicDock Windows 一键部署脚本（绿色版）
rem  双击运行即可：自动建 venv、装依赖、启动 Web 服务
rem  启动后访问 http://127.0.0.1:8765
rem ============================================================
cd /d "%~dp0"

where python >nul 2>nul
if errorlevel 1 (
  echo [错误] 未检测到 Python，请先安装 Python 3.11+（安装时勾选 Add to PATH）。
  pause
  exit /b 1
)

if not exist .venv (
  echo [1/3] 创建虚拟环境 .venv ...
  python -m venv .venv || (echo 创建 venv 失败 & pause & exit /b 1)
)

echo [2/3] 安装依赖（首次约 1-2 分钟）...
.venv\Scripts\python.exe -m pip install -e ".[dev]" || (echo 安装依赖失败 & pause & exit /b 1)

echo [3/3] 启动 MusicDock 服务 ...
echo 浏览器将自动打开 http://127.0.0.1:8765 ；直接关闭本窗口即停止服务。
.venv\Scripts\python.exe -m musicdock serve --host 127.0.0.1 --port 8765
pause
