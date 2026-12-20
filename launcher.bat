@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
title Freepi Desktop for Windows
cd /d "%~dp0"

set "ROOT=%~dp0"
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
rem %%~f keeps a trailing backslash; strip it so "%ROOT%" is a clean path argument
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "LOGS=%ROOT%\logs"
if not exist "%LOGS%" mkdir "%LOGS%"

echo.
echo  ==============================================
echo    Freepi Desktop for Windows  -  launcher
echo  ==============================================
echo.

rem ---------------------------------------------------------------
rem [1/4] Node.js runtime (system Node runs the agent, not Electron)
rem ---------------------------------------------------------------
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
if defined NODE_EXE goto :node_found

if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if defined NODE_EXE goto :node_found
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "NODE_EXE=%LOCALAPPDATA%\Programs\nodejs\node.exe"
if defined NODE_EXE goto :node_found
if exist "%ProgramFiles(x86)%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles(x86)%\nodejs\node.exe"
if defined NODE_EXE goto :node_found

echo [1/4] Node.js not found - installing with winget...
where winget >nul 2>nul
if errorlevel 1 goto :no_node
winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements --disable-interactivity --silent
set "PATH=%ProgramFiles%\nodejs;%PATH%"
if not exist "%ProgramFiles%\nodejs\node.exe" goto :no_node
set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"

:node_found
echo [1/4] Node: %NODE_EXE%
"%NODE_EXE%" -v

rem Version gate: free-pi-cli requires >= 22.15
"%NODE_EXE%" -e "var v=process.versions.node.split('.');process.exit(+v[0]>22||(+v[0]===22&&+v[1]>=15)?0:1)" >nul 2>nul
if not errorlevel 1 goto :node_ok
echo       Version is older than 22.15 - upgrading with winget...
winget upgrade --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements --disable-interactivity --silent
set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
:node_ok

rem npm sits next to node.exe
for %%I in ("%NODE_EXE%") do set "NODEDIR=%%~dpI"
set "NPM=%NODEDIR%npm.cmd"
if exist "%NPM%" goto :npm_found
for /f "delims=" %%P in ('where npm.cmd 2^>nul') do set "NPM=%%P"
:npm_found

rem ---------------------------------------------------------------
rem [2/4] npm dependencies
rem ---------------------------------------------------------------
set "NEED_INSTALL=0"
if not exist "%ROOT%\node_modules\electron\package.json" set "NEED_INSTALL=1"
if not exist "%ROOT%\node_modules\free-pi-cli\package.json" set "NEED_INSTALL=1"
if not exist "%ROOT%\node_modules\@xterm\xterm\lib\xterm.js" set "NEED_INSTALL=1"
if not exist "%ROOT%\node_modules\@homebridge\node-pty-prebuilt-multiarch\package.json" set "NEED_INSTALL=1"

if "%NEED_INSTALL%"=="1" (
  echo [2/4] Installing dependencies, first run takes a minute...
  "%NPM%" install --no-audit --no-fund > "%LOGS%\npm-install.log" 2>&1
  if errorlevel 1 goto :npm_failed
  echo       Dependencies installed.
) else (
  echo [2/4] Dependencies already installed.
)

rem ---------------------------------------------------------------
rem [3/4] Electron runtime binary
rem        npm's install-scripts policy skips electron's postinstall,
rem        so the binary is fetched explicitly here.
rem ---------------------------------------------------------------
if exist "%ROOT%\node_modules\electron\dist\electron.exe" (
  echo [3/4] Electron runtime present.
) else (
  echo [3/4] Downloading Electron runtime...
  "%NODE_EXE%" "%ROOT%\node_modules\electron\install.js" > "%LOGS%\electron-install.log" 2>&1
  if errorlevel 1 goto :electron_failed
)

rem ---------------------------------------------------------------
rem [4/4] Preflight
rem ---------------------------------------------------------------
echo [4/4] Running preflight checks...
"%NODE_EXE%" "%ROOT%\app\preflight.js"
if errorlevel 1 goto :preflight_failed

rem Optional agent flags, e.g.  launcher.bat --continue  or  launcher.bat --new
set "FREPI_NODE_EXE=%NODE_EXE%"
set "FREPI_AGENT_ARGS=%*"
echo.
echo  Starting Freepi Desktop...
start "" "%ROOT%\node_modules\electron\dist\electron.exe" "%ROOT%"
exit /b 0

rem --------------------------------------------------------------- errors ---

:no_node
echo.
echo  [FAIL] Node.js 22.15 or newer could not be found or installed.
echo         Install it from https://nodejs.org/ then run launcher.bat again.
start "" "https://nodejs.org/"
pause
exit /b 1

:npm_failed
echo.
echo  [FAIL] npm install failed. Last lines of %LOGS%\npm-install.log:
powershell -NoProfile -Command "Get-Content -Tail 30 '%LOGS%\npm-install.log'"
pause
exit /b 1

:electron_failed
echo.
echo  [FAIL] Electron download failed. Last lines of %LOGS%\electron-install.log:
powershell -NoProfile -Command "Get-Content -Tail 30 '%LOGS%\electron-install.log'"
echo         Check your connection and run launcher.bat again.
pause
exit /b 1

:preflight_failed
echo.
echo  [FAIL] Preflight found problems, see the [FAIL] lines above.
echo         Common fix: delete node_modules and run launcher.bat again.
pause
exit /b 1
