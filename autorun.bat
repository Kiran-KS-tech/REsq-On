@echo off
echo Starting Resq-On Application...

:: Check if the user wants to run on Android emulator or Windows Desktop
echo Please select the platform to run on:
echo 1. Android Emulator (Make sure emulator is open)
echo 2. Windows Desktop
set /p choice="Enter 1 or 2: "

if "%choice%"=="1" (
    echo Launching securely on Android...
    C:\flutter_sdk\bin\flutter.bat run -d android
) else if "%choice%"=="2" (
    echo Building and launching on Windows Desktop...
    C:\flutter_sdk\bin\flutter.bat run -d windows
) else (
    echo Launching default connected device...
    C:\flutter_sdk\bin\flutter.bat run
)

pause
