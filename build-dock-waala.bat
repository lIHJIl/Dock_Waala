@echo off
setlocal EnableExtensions
title Dock Waala - One-Click APK Builder

:: Configure local toolchain paths (uses %LOCALAPPDATA% so no username is hardcoded)
if not defined ANDROID_HOME set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "PATH=C:\src\flutter\bin;C:\Program Files\Git\cmd;%ANDROID_HOME%\platform-tools;%ANDROID_HOME%\cmdline-tools\latest\bin;%PATH%"

where flutter >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Flutter was not found on PATH or in C:\src\flutter\bin.
    echo Please install Flutter or add its bin folder to PATH.
    pause
    exit /b 1
)

echo ========================================
echo    Dock Waala - One-Click APK Builder
echo ========================================
echo.
echo   [1] Debug APK   (fast, for testing)
echo   [2] Release APK (optimized)
echo.
set "CHOICE="
set /p "CHOICE=Select build type [1/2, default=1]: "

if "%CHOICE%"=="2" (
    set "BUILD_MODE=release"
    set "APK_FILE=app-release.apk"
) else (
    set "BUILD_MODE=debug"
    set "APK_FILE=app-debug.apk"
)

cd /d "%~dp0my-dock-app"
if errorlevel 1 (
    echo [ERROR] Could not find my-dock-app folder next to this script.
    pause
    exit /b 1
)

echo.
echo [1/2] Fetching dependencies (flutter pub get)...
call flutter pub get
if errorlevel 1 (
    echo.
    echo [ERROR] flutter pub get failed.
    pause
    exit /b 1
)

echo.
echo [2/2] Building %BUILD_MODE% APK (flutter build apk --%BUILD_MODE%)...
call flutter build apk --%BUILD_MODE%
if errorlevel 1 (
    echo.
    echo [ERROR] APK build failed. Check the output above.
    pause
    exit /b 1
)

set "APK_DIR=%~dp0my-dock-app\build\app\outputs\flutter-apk"
echo.
echo ========================================
echo  BUILD SUCCEEDED!
echo  APK: %APK_DIR%\%APK_FILE%
echo ========================================
if exist "%APK_DIR%" start "" explorer "%APK_DIR%"
echo.
pause
