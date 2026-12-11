@echo off
rem Turns arcade mode on: automatic sign-in to the Arcade account, boot into RetroBat.
rem Asks for administrator rights, then runs Scripts\Enable-ArcadeMode.ps1.
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Arcade\Scripts\Enable-ArcadeMode.ps1"
echo.
pause
