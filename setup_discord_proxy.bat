@echo off
echo Discord Proxy Setup
echo ===================

REM Check if PowerShell is available
powershell -Command "Get-Host" >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: PowerShell is not available
    pause
    exit /b 1
)

REM Run the PowerShell script
echo Running Discord proxy setup...
powershell -ExecutionPolicy Bypass -File "%~dp0discord_proxy_setup.ps1"

if %errorlevel% equ 0 (
    echo.
    echo Setup completed successfully!
    echo You can now start Discord and it will use the proxy server.
) else (
    echo.
    echo Setup failed. Please check the error messages above.
)

echo.
pause
