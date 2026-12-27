@echo off
cd /d "%~dp0"
start "" "%SystemRoot%\System32\conhost.exe" powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\window.ps1 starwars
