@echo off
chcp 65001 >nul
echo.
echo ========================================
echo    LX Music Player - HTTP Server
echo ========================================
echo.

REM skill_dir = 父目录（scripts\ 的上一级）
set "SCRIPT_DIR=%~dp0"
set "SKILL_DIR=%SCRIPT_DIR:~0,-1%"
for %%i in ("%SKILL_DIR%") do set "SKILL_DIR=%%~fi"

REM Generate config.js into assets/
python "%SCRIPT_DIR%gen_config.py"

if %errorlevel% neq 0 (
    echo [WARNING] Failed to generate config.js, using defaults
) else (
    echo [OK] config.js generated to assets\
)

echo.
if "%~1"=="lan" (
    echo  Mode: LAN ^(accessible from other devices^)
    echo  Local: http://localhost:8080/lx-player.html
    echo  LAN:   http://YOUR_IP:8080/lx-player.html
    echo.
    echo  Press Ctrl+C to stop
    echo.
    cd /d "%SKILL_DIR%"
    python -m http.server 8080 --bind 0.0.0.0
) else (
    echo  Mode: Local ^(localhost only^)
    echo  Player: http://localhost:8080/lx-player.html
    echo.
    echo  Tip: use "lan" parameter for LAN access
    echo       %~nx0 lan
    echo.
    echo  Press Ctrl+C to stop
    echo.
    cd /d "%SKILL_DIR%"
    python -m http.server 8080 --bind 127.0.0.1
)
