@echo off
rem Turns arcade mode off and restores the settings it changed.
rem Asks for administrator rights, then runs Scripts\Disable-ArcadeMode.ps1.
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Arcade\Scripts\Disable-ArcadeMode.ps1"
echo.
pause
