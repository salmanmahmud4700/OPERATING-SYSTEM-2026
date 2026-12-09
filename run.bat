@echo off
setlocal
cd /d "%~dp0"
title NEXUS-OS Hospital Edition
set "BASH="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined BASH if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "BASH=%LocalAppData%\Programs\Git\bin\bash.exe"
if not defined BASH for /f "delims=" %%B in ('where bash 2^>nul') do if not defined BASH set "BASH=%%B"
if not defined BASH goto demo
echo [NEXUS-OS] Running bash engine...
"%BASH%" nexus.sh --all --export
if errorlevel 1 goto demo
echo [NEXUS-OS] Done. Opening LOCAL mode dashboard.
start "" "%~dp0dashboard\index.html"
goto end
:demo
echo.
echo  Bash was not found (or the engine failed).
echo  No problem - opening the dashboard in LIVE DEMO mode (pure JavaScript).
echo  Install Git for Windows if you want LOCAL mode.
echo.
start "" "%~dp0dashboard\index.html?mode=demo"
:end
endlocal
