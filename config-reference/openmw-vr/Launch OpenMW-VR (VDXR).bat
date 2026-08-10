@echo off
setlocal
set "OMW_DIR=%~dp0"

echo.
echo OpenMW-VR launcher (Virtual Desktop / VDXR)
echo ===========================================
echo.
echo Use this script when playing wirelessly with Virtual Desktop.
echo Do NOT start SteamVR first.
echo.
echo Before continuing:
echo   1. Virtual Desktop Streamer - Options - OpenXR Runtime = VDXR
echo   2. Put on your Quest and connect with the Virtual Desktop app
echo   3. Make sure SteamVR is closed
echo.
echo After the game starts, open the VD performance overlay and confirm:
echo   Runtime = VDXR
echo.

cd /d "%OMW_DIR%"
echo Launching OpenMW-VR...
start "" "%OMW_DIR%openmw_vr.exe"
