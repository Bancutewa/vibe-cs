@echo off
if not exist "%~dp0build\TacticalStrike.exe" (
  echo Run tools\bootstrap.ps1 and tools\build.ps1 first.
  pause
  exit /b 1
)
start "Tactical Strike" "%~dp0build\TacticalStrike.exe" %*
