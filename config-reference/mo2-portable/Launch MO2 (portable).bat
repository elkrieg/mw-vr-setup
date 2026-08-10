@echo off
setlocal
set "MO2_DIR=%~dp0"

rem Force the instance picker so this install does not silently reopen an
rem existing global instance from AppData / registry.
reg add "HKCU\Software\Mod Organizer Team\Mod Organizer" /v CurrentInstance /t REG_SZ /d "" /f >nul

echo.
echo Launching local MO2 (portable instance in this folder).
echo If a picker appears: choose the Portable instance here, not AppData.
echo.

cd /d "%MO2_DIR%"
start "" "%MO2_DIR%ModOrganizer.exe"
