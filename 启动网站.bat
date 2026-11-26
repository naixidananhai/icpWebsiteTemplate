@echo off
chcp 65001 >nul
title 本地预览

cd /d "%~dp0"

rem ---------- 优先预览 发布 目录里最新生成的一份站点 ----------
set "SITE="
if exist "发布" (
    for /f "delims=" %%D in ('powershell -NoProfile -Command "if (Test-Path -LiteralPath '发布') { $d = Get-ChildItem -LiteralPath '发布' -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if ($d) { Write-Output $d.FullName } }"') do set "SITE=%%D"
)
if not defined SITE set "SITE=%~dp0Src"

cd /d "%SITE%" 2>nul
if not exist "index.html" (
    echo.
    echo [错误] 没有找到可预览的站点目录：
    echo        %SITE%
    echo 请先双击 生成站点.bat 生成发布目录，或确认 Src 目录存在。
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
echo   本地预览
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
