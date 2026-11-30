@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
title BuBuTV 一键运行

where node >nul 2>nul
if errorlevel 1 (
  echo [错误] 未检测到 Node.js，请先安装 Node 18 或更高版本。
  pause
  exit /b 1
)

set "PASSWORD=bubutv"
set /p "PWD_INPUT=请输入访问密码（直接回车默认 bubutv）: "
if defined PWD_INPUT set "PASSWORD=%PWD_INPUT%"

if not exist node_modules (
  echo.
  echo [1/3] 首次运行，安装依赖（可能需要几分钟）...
  call npm install
  if errorlevel 1 (
    echo [错误] 依赖安装失败，请检查网络后重试。
    pause
    exit /b 1
  )
)

if /i "%~1"=="dev" (
  echo.
  echo [2/2] 开发模式启动：http://localhost:8080
  call npm run dev
  goto end
)

set "NEED_BUILD="
if /i "%~1"=="rebuild" set "NEED_BUILD=1"
if not exist .next set "NEED_BUILD=1"

if defined NEED_BUILD (
  echo.
  echo [2/3] 构建生产包（首次或 rebuild 时较慢）...
  call npm run build
  if errorlevel 1 (
    echo [错误] 构建失败。
    pause
    exit /b 1
  )
)

echo.
echo [3/3] 启动服务：http://localhost:8080
echo       访问密码：%PASSWORD%
echo       按 Ctrl+C 停止服务
echo.
call npm start

:end
pause
