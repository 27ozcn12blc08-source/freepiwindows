@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
title Freepi Desktop - guncelle
cd /d "%~dp0"

set "ROOT=%~dp0"
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "LOGS=%ROOT%\logs"
if not exist "%LOGS%" mkdir "%LOGS%"

set "NODE_EXE="
for /f "delims=" %%P in ('where node.exe 2^>nul') do (
  if not defined NODE_EXE (
    if not "%%~zP"=="" (
      if %%~zP GTR 0 (
        "%%P" -e "process.exit(0)" >nul 2>nul
        if not errorlevel 1 set "NODE_EXE=%%P"
      )
    )
  )
)
if not defined NODE_EXE if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if not defined NODE_EXE (
  echo  [FAIL] Node.js bulunamadi. Once launcher.bat calistirin.
  pause
  exit /b 1
)
for %%I in ("%NODE_EXE%") do set "NODEDIR=%%~dpI"
set "NPM=%NODEDIR%npm.cmd"

echo.
echo  [1/3] free-pi-cli guncelleniyor...
"%NPM%" install free-pi-cli@latest --no-audit --no-fund > "%LOGS%\update.log" 2>&1
if errorlevel 1 goto :failed

echo  [2/3] Diger bagliliklar guncelleniyor...
"%NPM%" update --no-audit --no-fund >> "%LOGS%\update.log" 2>&1
if errorlevel 1 goto :failed

echo  [3/3] Electron runtime kontrol ediliyor...
if not exist "%ROOT%\node_modules\electron\dist\electron.exe" (
  "%NODE_EXE%" "%ROOT%\node_modules\electron\install.js" >> "%LOGS%\update.log" 2>&1
  if errorlevel 1 goto :failed
)

echo.
"%NODE_EXE%" "%ROOT%\app\preflight.js"
echo.
echo  Guncelleme tamamlandi.
pause
exit /b 0

:failed
echo.
echo  [FAIL] Guncelleme basarisiz. Ayrinti: %LOGS%\update.log
powershell -NoProfile -Command "Get-Content -Tail 30 '%LOGS%\update.log'"
pause
exit /b 1
