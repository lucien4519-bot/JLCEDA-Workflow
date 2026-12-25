@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" if not "%~1"=="--quiet" exit /b 2
if not exist "%~dp0EasyEDA-Bridge.bat" exit /b 1
call "%~dp0EasyEDA-Bridge.bat" status
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
