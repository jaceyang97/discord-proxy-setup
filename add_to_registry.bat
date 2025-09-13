@echo off
echo Adding Discord Proxy Setup to Windows startup...

REM Get the current directory
set "scriptPath=%~dp0discord_proxy_setup.ps1"

REM Add to HKEY_CURRENT_USER startup
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run" /v "DiscordProxySetup" /t REG_SZ /d "powershell -ExecutionPolicy Bypass -File \"%scriptPath%\"" /f

if %errorlevel% equ 0 (
    echo Successfully added to Windows startup!
    echo The script will now run when you log in.
) else (
    echo Failed to add to startup.
)

pause
