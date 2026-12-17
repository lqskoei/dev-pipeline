@echo off
chcp 65001 >nul
title Dev Pipeline V1.0.0 - GitHub Upload
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0upload-to-github.ps1"
if errorlevel 1 (
  echo.
  echo Upload did not complete. Please read the message above.
)
echo.
pause
