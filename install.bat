@echo off
rem Disvoke installer for Windows: installs, updates or removes a release from GitHub after
rem checking its SHA-256 checksum against the release's SHA256SUMS file.
rem
rem   curl -fsSLo disvoke-install.bat https://sh.rewindinity.dev/disvoke.bat && disvoke-install.bat
rem   install.bat [install^|update^|uninstall^|status] [/y]
rem
rem Needs Windows 10 1803 or newer (curl.exe and certutil.exe are built in).
rem Source: https://github.com/rewindinity/Disvoke/blob/main/install.bat
setlocal EnableExtensions

rem --- project settings ------------------------------------------------------------------
set "APP_NAME=Disvoke"
set "BIN_NAME=disvoke"
set "REPO=rewindinity/Disvoke"
set "PLATFORMS=windows-x86_64 windows-arm64"
rem GUI=1 adds a Start menu shortcut; GUI=0 adds the install folder to the user PATH.
set "GUI=1"
set "INSTALL_DIR=%LOCALAPPDATA%\Programs\%APP_NAME%"
set "SHORTCUT=%APPDATA%\Microsoft\Windows\Start Menu\Programs\%APP_NAME%.lnk"

rem --- arguments -------------------------------------------------------------------------
set "ACTION="
set "YES=0"
:args
if "%~1"=="" goto args_done
if /i "%~1"=="install" set "ACTION=install"
if /i "%~1"=="update" set "ACTION=update"
if /i "%~1"=="uninstall" set "ACTION=uninstall"
if /i "%~1"=="status" set "ACTION=status"
if /i "%~1"=="/y" set "YES=1"
if /i "%~1"=="--yes" set "YES=1"
shift
goto args
:args_done
rem Without an action the menu is shown; keep the window open at the end (double-click use).
set "INTERACTIVE=0"
if not defined ACTION set "INTERACTIVE=1"

rem --- platform --------------------------------------------------------------------------
set "ARCH=x86_64"
if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "ARCH=arm64"
if /i "%PROCESSOR_ARCHITEW6432%"=="ARM64" set "ARCH=arm64"
set "PLATFORM=windows-%ARCH%"
echo  %PLATFORMS% | findstr /c:" %PLATFORM%" >nul
if errorlevel 1 (
  rem An x86_64 build runs on Windows on ARM through emulation.
  if "%ARCH%"=="arm64" (
    set "PLATFORM=windows-x86_64"
  ) else (
    echo error: %APP_NAME% has no release for %PLATFORM%.
    goto fail
  )
)
set "ASSET=%BIN_NAME%-%PLATFORM%.exe"
where curl >nul 2>nul || (echo error: curl.exe is required ^(Windows 10 1803 or newer^). & goto fail)

set "CURRENT="
if exist "%INSTALL_DIR%\VERSION" set /p CURRENT=<"%INSTALL_DIR%\VERSION"

if not defined ACTION call :menu
if "%ACTION%"=="quit" goto done
if "%ACTION%"=="install" call :install
if "%ACTION%"=="update" call :update
if "%ACTION%"=="uninstall" call :uninstall
if "%ACTION%"=="status" call :status
if errorlevel 1 goto fail
goto done

rem --- menu ------------------------------------------------------------------------------
:menu
echo.
echo  %APP_NAME% installer
echo  https://github.com/%REPO%
echo.
if defined CURRENT (echo   Installed: %CURRENT% ^(%INSTALL_DIR%^)) else (echo   Not installed yet.)
echo.
echo   1^) Install
echo   2^) Update
echo   3^) Uninstall
echo   4^) Quit
echo.
choice /c 1234 /n /m "Choose [1-4]: "
if errorlevel 4 (set "ACTION=quit" & exit /b 0)
if errorlevel 3 (set "ACTION=uninstall" & exit /b 0)
if errorlevel 2 (set "ACTION=update" & exit /b 0)
set "ACTION=install"
exit /b 0

rem --- latest release tag ----------------------------------------------------------------
:latest_tag
set "TAG="
set "URL="
for /f "delims=" %%U in ('curl -fsSLI -o nul -w "%%{url_effective}" "https://github.com/%REPO%/releases/latest"') do set "URL=%%U"
if not defined URL (echo error: cannot reach github.com & exit /b 1)
echo %URL% | findstr /c:"/releases/tag/" >nul || (echo error: %REPO% has no published release yet & exit /b 1)
for %%T in ("%URL:/=" "%") do set "TAG=%%~T"
exit /b 0

rem --- install ---------------------------------------------------------------------------
:install
if not defined TAG call :latest_tag
if errorlevel 1 exit /b 1
echo ==^> Installing %APP_NAME% %TAG% (%PLATFORM%) into %INSTALL_DIR%
if defined CURRENT echo     currently installed: %CURRENT%
if "%YES%"=="0" (
  choice /c YN /m "Continue"
  if errorlevel 2 (echo cancelled & exit /b 1)
)
set "WORK=%TEMP%\%BIN_NAME%-install-%RANDOM%%RANDOM%"
mkdir "%WORK%" || exit /b 1
curl -fL --retry 3 -sS -o "%WORK%\%ASSET%" "https://github.com/%REPO%/releases/download/%TAG%/%ASSET%" || (echo error: download failed & goto install_fail)
curl -fL --retry 3 -sS -o "%WORK%\SHA256SUMS" "https://github.com/%REPO%/releases/download/%TAG%/SHA256SUMS" || (echo error: download failed & goto install_fail)
call :verify "%WORK%\%ASSET%" "%ASSET%" "%WORK%\SHA256SUMS" || goto install_fail
echo  ok checksum verified
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%" || goto install_fail
copy /y "%WORK%\%ASSET%" "%INSTALL_DIR%\%BIN_NAME%.exe" >nul || (echo error: cannot write %INSTALL_DIR%\%BIN_NAME%.exe ^(is %APP_NAME% running?^) & goto install_fail)
>"%INSTALL_DIR%\VERSION" echo %TAG%
rd /s /q "%WORK%" 2>nul
echo  ok installed %INSTALL_DIR%\%BIN_NAME%.exe
if "%GUI%"=="1" (call :add_shortcut) else (call :add_path)
echo ==^> %APP_NAME% %TAG% is ready
exit /b 0
:install_fail
rd /s /q "%WORK%" 2>nul
exit /b 1

rem --- checksum: verify FILE NAME SUMS ---------------------------------------------------
:verify
set "HASH="
for /f "skip=1 delims=" %%H in ('certutil -hashfile "%~1" SHA256') do if not defined HASH set "HASH=%%H"
set "HASH=%HASH: =%"
findstr /i /c:"%HASH%  %~2" /c:"%HASH% *%~2" "%~3" >nul
if errorlevel 1 (echo error: checksum mismatch for %~2 & exit /b 1)
exit /b 0

rem --- update ----------------------------------------------------------------------------
:update
if not defined CURRENT (echo error: %APP_NAME% is not installed & exit /b 1)
call :latest_tag
if errorlevel 1 exit /b 1
if "%CURRENT%"=="%TAG%" (echo  ok %APP_NAME% %CURRENT% is the latest release & exit /b 0)
echo Update available: %CURRENT% -^> %TAG%
call :install
exit /b %errorlevel%

rem --- uninstall -------------------------------------------------------------------------
:uninstall
if not exist "%INSTALL_DIR%" (echo error: %APP_NAME% is not installed & exit /b 1)
echo ==^> Removing %APP_NAME% from %INSTALL_DIR%
if "%YES%"=="0" (
  choice /c YN /m "Continue"
  if errorlevel 2 (echo cancelled & exit /b 1)
)
if exist "%SHORTCUT%" del /q "%SHORTCUT%"
if "%GUI%"=="0" call :remove_path
rd /s /q "%INSTALL_DIR%" || (echo error: cannot remove %INSTALL_DIR% ^(is %APP_NAME% running?^) & exit /b 1)
echo  ok removed %APP_NAME%
echo     Your settings were kept in %APPDATA%\disvoke. Delete them by hand if you wish.
exit /b 0

rem --- status ----------------------------------------------------------------------------
:status
if defined CURRENT (echo %APP_NAME% %CURRENT% installed at %INSTALL_DIR%) else (echo %APP_NAME% is not installed)
exit /b 0

rem --- Start menu shortcut / user PATH ---------------------------------------------------
:add_shortcut
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:SHORTCUT); $s.TargetPath=(Join-Path $env:INSTALL_DIR ($env:BIN_NAME+'.exe')); $s.WorkingDirectory=$env:INSTALL_DIR; $s.Save()" >nul 2>nul && echo  ok added %APP_NAME% to the Start menu
exit /b 0

:add_path
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=[Environment]::GetEnvironmentVariable('Path','User'); if(-not $p){$p=''}; if(($p -split ';') -notcontains $env:INSTALL_DIR){[Environment]::SetEnvironmentVariable('Path',($p.TrimEnd(';')+';'+$env:INSTALL_DIR).TrimStart(';'),'User'); 'added'}" | findstr added >nul && echo  ok added %INSTALL_DIR% to your PATH ^(open a new terminal^)
exit /b 0

:remove_path
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=[Environment]::GetEnvironmentVariable('Path','User'); if($p){[Environment]::SetEnvironmentVariable('Path',(($p -split ';') | Where-Object {$_ -and $_ -ne $env:INSTALL_DIR}) -join ';','User')}" >nul 2>nul
exit /b 0

:fail
if "%INTERACTIVE%"=="1" pause
endlocal
exit /b 1

:done
rem Keep the window open when the menu was used (for example after a double-click).
if "%INTERACTIVE%"=="1" pause
endlocal
exit /b 0
