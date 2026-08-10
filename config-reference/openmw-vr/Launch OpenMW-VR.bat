@echo off
setlocal
set "OMW_DIR=%~dp0"
set "STEAMVR=C:\Program Files (x86)\Steam\steamapps\common\SteamVR\bin\win64\vrstartup.exe"

echo.
echo OpenMW-VR launcher
echo ==================
echo.
echo Before continuing:
echo   1. Put on your VR headset
echo   2. Make sure it is powered on and tracked
echo   3. SteamVR should show a green "Ready" status
echo.
echo Virtual Desktop users: use "Launch OpenMW-VR (VDXR).bat" instead.
echo That path skips SteamVR for better performance.
echo.

if exist "%STEAMVR%" (
    echo Starting SteamVR...
    start "" "%STEAMVR%"
    echo Waiting 12 seconds for SteamVR to initialize...
    timeout /t 12 /nobreak >nul
) else (
    echo SteamVR not found. Start it manually from Steam first.
    pause
)

cd /d "%OMW_DIR%"
echo Launching OpenMW-VR...
start "" "%OMW_DIR%openmw_vr.exe"
