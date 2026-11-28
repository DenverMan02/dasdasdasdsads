@echo off
setlocal
title Pokemon Essentials Scripts.rxdata Exporter

if "%~1"=="" (
    echo Drag your Data\Scripts.rxdata file onto this BAT file,
    echo or enter its full path below.
    set /p "RXDATA=Scripts.rxdata path: "
    set "RXDATA=%RXDATA:"=%"
) else (
    set "RXDATA=%~1"
)

if not exist "%RXDATA%" (
    echo.
    echo File not found: "%RXDATA%"
    pause
    exit /b 1
)

py -3 --version >nul 2>&1
if errorlevel 1 (
    echo.
    echo Python 3 was not found. Install Python 3 and try again.
    echo https://www.python.org/downloads/
    pause
    exit /b 1
)

py -3 -c "import rubymarshal" >nul 2>&1
if errorlevel 1 (
    echo.
    echo Installing the required rubymarshal package...
    py -3 -m pip install --user rubymarshal
    if errorlevel 1 (
        echo.
        echo Dependency installation failed. See the error above.
        pause
        exit /b 1
    )
)

if not "%~2"=="" (
    py -3 "%~dp0export_scripts.py" "%RXDATA%" --output "%~2"
) else (
    py -3 "%~dp0export_scripts.py" "%RXDATA%"
)

echo.
pause
