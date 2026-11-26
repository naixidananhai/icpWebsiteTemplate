@echo off
chcp 65001 >nul
title 批量生成站点 - 按主体清单批量出站
cd /d "%~dp0"

rem 按 主体清单.csv 逐个主体生成，结果在 发布\ 下，并输出生成记录 CSV
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0生成全部.ps1"

echo.
pause
