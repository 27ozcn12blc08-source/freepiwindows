@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
title Freepi Desktop - kisayol
cd /d "%~dp0"

set "ROOT=%~dp0"
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

for /f "delims=" %%D in ('powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"') do set "DESKTOP=%%D"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"

echo.
echo  Masaustune "Freepi Desktop" kisayolu olusturuluyor...
echo  Hedef  : %ROOT%\launcher.bat
echo  Klasor : %DESKTOP%
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$lnk = '%DESKTOP%\Freepi Desktop.lnk';" ^
  "$s = (New-Object -Com WScript.Shell).CreateShortcut($lnk);" ^
  "$s.TargetPath = '%ROOT%\launcher.bat';" ^
  "$s.WorkingDirectory = '%ROOT%';" ^
  "$s.IconLocation = '%ROOT%\app\icon.ico';" ^
  "$s.Description = 'Freepi Desktop for Windows';" ^
  "$s.Save();" ^
  "Write-Output ('  OK -> ' + $lnk)"

if exist "%DESKTOP%\Freepi Desktop.lnk" (
  echo.
  echo  Tamamlandi. Simdi calistirmak icin kisayola tiklayin.
) else (
  echo.
  echo  [FAIL] Kisayol olusturulamadi.
)
echo.
pause
