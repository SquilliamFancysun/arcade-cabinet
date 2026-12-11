@echo off
rem Run once in a new administrator account after its first sign-in.
rem Applies the cabinet baseline, installs VS Code with Claude Code, and signs in to GitHub.
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Arcade\Scripts\Initialize-AdminProfile.ps1"
echo.
pause
