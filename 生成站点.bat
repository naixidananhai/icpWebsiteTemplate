@echo off
chcp 65001 >nul
title 生成站点 - 按主体信息替换占位符
cd /d "%~dp0"

rem 用系统自带的 Windows PowerShell 执行，避免 pwsh 未安装或路径异常
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0替换.ps1"

echo.
pause
