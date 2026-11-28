@echo off
setlocal DisableDelayedExpansion
title Pokemon Essentials Scripts.rxdata Exporter
echo Exporter launcher: v2 - corrected path input

rem Use labels instead of a parenthesized IF block here. Variables set by
rem SET /P must be expanded only after the user has entered the path.
if not "%~1"=="" goto :use_argument

echo Drag your Data\Scripts.rxdata file onto this BAT file,
echo or enter its full path below.
set /p "RXDATA=Scripts.rxdata path: "
goto :normalize_path

:use_argument
set "RXDATA=%~1"

:normalize_path
rem Accept paths pasted with surrounding double quotes.
rem Keep delayed expansion disabled so exclamation marks in paths survive.
set "RXDATA=%RXDATA:"=%"

if not defined RXDATA goto :missing_input
if not exist "%RXDATA%" goto :file_not_found

py -3 --version >nul 2>&1
if errorlevel 1 goto :python_missing

py -3 -c "import rubymarshal" >nul 2>&1
if errorlevel 1 goto :install_dependency

goto :run_export

:install_dependency
echo.
echo Installing the required rubymarshal package...
py -3 -m pip install --user rubymarshal
if errorlevel 1 goto :dependency_failed

:run_export
if not "%~2"=="" goto :with_output

py -3 "%~dp0export_scripts.py" "%RXDATA%"
goto :export_finished

:with_output
py -3 "%~dp0export_scripts.py" "%RXDATA%" --output "%~2"

:export_finished
set "EXPORT_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %EXPORT_EXIT%

:missing_input
echo.
echo No Scripts.rxdata path was entered.
goto :failed

:file_not_found
echo.
echo File not found: "%RXDATA%"
echo Check that the drive, folder names, and filename are correct.
goto :failed

:python_missing
echo.
echo Python 3 was not found. Install Python 3 and try again.
echo https://www.python.org/downloads/
goto :failed

:dependency_failed
echo.
echo Dependency installation failed. See the error above.
goto :failed

:failed
pause
exit /b 1
