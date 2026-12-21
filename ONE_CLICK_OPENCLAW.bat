@echo off
setlocal
cd /d "%~dp0"
title OpenClaw NightShift - Quick API Setup
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0scripts\Quick-Start.ps1"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo OpenClaw Quick Start exited with code %RC%.
  pause
)
exit /b %RC%
