@echo off
if not exist "%~dp0build\TacticalStrike.exe" exit /b 1
start "Tactical Strike - OpenGL" "%~dp0build\TacticalStrike.exe" --rendering-method gl_compatibility %*
