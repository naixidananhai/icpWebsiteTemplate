@echo off
chcp 65001 >nul
title 泳桔科技官网 - 本地预览

rem ---------- 进入站点目录 ----------
cd /d "%~dp0Src" 2>nul
if not exist "index.html" (
    echo.
    echo [错误] 没有找到站点目录 "Src"，请确认它和本文件在同一层。
    echo.
    pause
    exit /b 1
)

rem ---------- 自动挑一个没被占用的端口 ----------
set PORT=8080
:findport
netstat -ano | findstr ":%PORT%" | findstr "LISTENING" >nul 2>nul
if not errorlevel 1 (
    set /a PORT+=1
    goto findport
)

rem ---------- 找可用的 Python ----------
set "PY="
py -3 -c "import sys" >nul 2>nul
if not errorlevel 1 set "PY=py -3"
if not defined PY (
    python -c "import sys" >nul 2>nul
    if not errorlevel 1 set "PY=python"
)
if not defined PY (
    echo.
    echo [错误] 没有找到可用的 Python，无法启动本地预览服务。
    echo 请先安装 Python 3：https://www.python.org/downloads/
    echo 安装时记得勾选 Add Python to PATH。
    echo.
    pause
    exit /b 1
)

echo.
echo   泳桔科技官网 - 本地预览
echo   站点目录：%CD%
echo   访问地址：http://127.0.0.1:%PORT%/index.html
echo   关闭本窗口即停止服务。
echo ------------------------------------------------

if /i not "%SKIP_BROWSER%"=="1" (
    start "" /b powershell -NoProfile -Command "Start-Sleep -Seconds 3; Start-Process 'http://127.0.0.1:%PORT%/index.html'"
)

%PY% -m http.server %PORT% --bind 127.0.0.1
echo.
echo 本地服务已停止，可以关闭窗口了。
pause
