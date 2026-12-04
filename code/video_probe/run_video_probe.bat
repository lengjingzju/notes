@echo off

if "%~1"=="" (
    echo 请把要探测的文件夹拖到本 bat 上运行。
    pause
    exit /b
)

set "INPUT=%~1"

echo 探测: %INPUT%
echo.

powershell -ExecutionPolicy Bypass -File "%~dp0video_probe.ps1" "%INPUT%"

pause