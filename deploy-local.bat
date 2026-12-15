@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: Resolve the WoW installation path
set "SCRIPT_ROOT=%~dp0"
set "GAME_PATH_FILE=%SCRIPT_ROOT%.gamepath"
set "WOW_ROOT=%~1"
set "SAVE_GAME_PATH=0"
if defined WOW_ROOT set "SAVE_GAME_PATH=1"
if not defined WOW_ROOT if exist "%GAME_PATH_FILE%" (
    set /p "WOW_ROOT="<"%GAME_PATH_FILE%"
)
if not defined WOW_ROOT set "WOW_ROOT=C:\Games\World of Warcraft"

if not exist "%WOW_ROOT%\" (
    if defined WOW_ROOT echo WoW installation root was not found: "%WOW_ROOT%"
    set "PROMPTED_WOW_ROOT="
    set /p "PROMPTED_WOW_ROOT=Enter the World of Warcraft installation path: "
    if defined PROMPTED_WOW_ROOT (
        set "WOW_ROOT=!PROMPTED_WOW_ROOT:"=!"
        set "SAVE_GAME_PATH=1"
    )
)

echo Rarity local deployment
echo Source: %SCRIPT_ROOT%
echo WoW:    %WOW_ROOT%
echo.

:: Validate the installation and repository contents
if not exist "%WOW_ROOT%\" (
    echo ERROR: WoW installation root was not found: "%WOW_ROOT%"
    echo Usage: "%~nx0" ["C:\path\to\World of Warcraft"]
    pause
    exit /b 1
)

for %%F in (Bindings.xml CHANGES.MD Core.lua LICENSE Locales.lua Options_Defaults.lua Rarity.toc) do (
    if not exist "%SCRIPT_ROOT%%%F" (
        echo ERROR: Required source file is missing: %%F
        pause
        exit /b 1
    )
)

for %%D in (Core DB Icons Utils) do (
    if not exist "%SCRIPT_ROOT%%%D\" (
        echo ERROR: Required source folder is missing: %%D
        pause
        exit /b 1
    )
)

if not exist "%SCRIPT_ROOT%Modules\Options\" (
    echo ERROR: Required source folder is missing: Modules\Options
    pause
    exit /b 1
)

:: Discover installed WoW versions
set /a VERSION_COUNT=0
for /d %%D in ("%WOW_ROOT%\*") do (
    if exist "%%~fD\Interface\AddOns\" (
        set /a VERSION_COUNT+=1
        set "VERSION_!VERSION_COUNT!=%%~fD"
        set "VERSION_NAME_!VERSION_COUNT!=%%~nxD"
        echo   [!VERSION_COUNT!] %%~nxD
    )
)

if %VERSION_COUNT% EQU 0 (
    echo ERROR: No WoW versions with Interface\AddOns were found in "%WOW_ROOT%".
    pause
    exit /b 1
)

if "%SAVE_GAME_PATH%"=="1" > "%GAME_PATH_FILE%" echo %WOW_ROOT%

echo   [A] All versions
echo.
set "SELECTION=A"
set /p "SELECTION=Deploy to which version? [A]: "
if not defined SELECTION set "SELECTION=A"

if /i "%SELECTION%"=="A" (
    for /l %%I in (1,1,%VERSION_COUNT%) do (
        call :deploy "!VERSION_%%I!"
        if errorlevel 1 goto :deployment_failed
    )
    goto :deployment_complete
)

set "SELECTED_PATH="
for /l %%I in (1,1,%VERSION_COUNT%) do (
    if "%SELECTION%"=="%%I" set "SELECTED_PATH=!VERSION_%%I!"
)

if not defined SELECTED_PATH (
    echo ERROR: Invalid selection "%SELECTION%".
    pause
    exit /b 1
)

call :deploy "%SELECTED_PATH%"
if errorlevel 1 goto :deployment_failed
goto :deployment_complete

:deploy
set "VERSION_PATH=%~1"
for %%V in ("%VERSION_PATH%") do set "VERSION_NAME=%%~nxV"
set "ADDONS_PATH=%VERSION_PATH%\Interface\AddOns"
set "RARITY_PATH=%ADDONS_PATH%\Rarity"
set "OPTIONS_PATH=%ADDONS_PATH%\Rarity_Options"

echo.
echo Deploying to %VERSION_NAME%...
if not exist "%RARITY_PATH%\" mkdir "%RARITY_PATH%"

for %%F in (Bindings.xml CHANGES.MD Core.lua LICENSE Locales.lua Options_Defaults.lua Rarity.toc) do (
    if exist "%RARITY_PATH%\%%F" del /q "%RARITY_PATH%\%%F"
    copy /y "%SCRIPT_ROOT%%%F" "%RARITY_PATH%\%%F" >nul
    if errorlevel 1 exit /b 1
)

for %%D in (Core DB Icons Utils) do (
    if exist "%RARITY_PATH%\%%D\" rmdir /s /q "%RARITY_PATH%\%%D"
    xcopy "%SCRIPT_ROOT%%%D" "%RARITY_PATH%\%%D" /e /i /q /y >nul
    if errorlevel 1 exit /b 1
)

if exist "%OPTIONS_PATH%\" rmdir /s /q "%OPTIONS_PATH%"
xcopy "%SCRIPT_ROOT%Modules\Options" "%OPTIONS_PATH%" /e /i /q /y >nul
if errorlevel 1 exit /b 1

echo   Rarity updated; Rarity\Libs was preserved.
echo   Rarity_Options updated.
exit /b 0

:deployment_failed
echo.
echo ERROR: Deployment failed.
pause
exit /b 1

:deployment_complete
echo.
echo Deployment complete.
pause
exit /b 0
