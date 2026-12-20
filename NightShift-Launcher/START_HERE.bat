@echo off
setlocal
cd /d "%~dp0.."
title OpenClaw NightShift Starter
echo.
echo OpenClaw NightShift - quick check
echo.
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js was not found. Install a supported Node.js version first.
  pause
  exit /b 1
)
if not exist "openclaw-main\openclaw.mjs" (
  echo The OpenClaw source folder is missing.
  echo Expected: %CD%\openclaw-main\openclaw.mjs
  echo Extract the full OpenClaw source beside the NightShift-Launcher folder.
  pause
  exit /b 1
)
pushd "openclaw-main"
node openclaw.mjs --version
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" echo The CLI check failed. Dependencies may need to be installed and the project built.
pause
exit /b %RC%
