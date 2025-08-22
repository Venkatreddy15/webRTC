@echo off
setlocal enabledelayedexpansion

REM Master Tunnel Script for WebRTC Application (Windows)
REM Choose between ngrok and localtunnel for exposing localhost to phones

echo 🌐 WebRTC Tunnel Manager
echo Choose your tunnel service to expose localhost to phones
echo when WiFi NAT blocks direct connections.
echo.

REM Function to check if service is available
set "ngrok_available=false"
set "localtunnel_available=false"
set "ngrok_ready=false"
set "localtunnel_ready=false"

REM Check ngrok availability
ngrok version >nul 2>&1
if errorlevel 1 (
    echo ❌ Ngrok: Not installed
) else (
    echo ✅ Ngrok: Available
    set "ngrok_available=true"
    
    REM Check ngrok authentication
    ngrok config check >nul 2>&1
    if errorlevel 1 (
        echo ⚠️  Ngrok: Needs authentication
    ) else (
        echo ✅ Ngrok: Authenticated
        set "ngrok_ready=true"
    )
)

REM Check localtunnel availability
lt --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Localtunnel: Not installed
) else (
    echo ✅ Localtunnel: Available
    set "localtunnel_available=true"
    set "localtunnel_ready=true"
)

echo.

REM If no services available, show setup options
if "%ngrok_available%"=="false" if "%localtunnel_available%"=="false" (
    echo ❌ No tunnel services available
    echo.
    echo 📥 Setup Options:
    echo 1. Install ngrok: tunnel\ngrok_setup.bat
    echo 2. Install localtunnel: tunnel\localtunnel_setup.bat
    echo.
    echo 💡 Recommendation: Start with localtunnel (no account needed)
    pause
    exit /b 1
)

REM Show available options
echo 🚀 Available Tunnel Options:
echo.

if "%ngrok_available%"=="true" (
    if "%ngrok_ready%"=="true" (
        echo 1. Ngrok (Ready to use)
    ) else (
        echo 1. Ngrok (Needs authentication)
    )
)

if "%localtunnel_available%"=="true" (
    echo 2. Localtunnel (Ready to use)
)

echo.

REM Get user choice
set /p choice="Choose tunnel service (1-2): "

if "%choice%"=="1" (
    if "%ngrok_available%"=="true" (
        if "%ngrok_ready%"=="true" (
            echo 🚀 Starting ngrok tunnel...
            call tunnel\start_ngrok.bat
        ) else (
            echo ⚠️  Ngrok needs authentication
            echo Run: ngrok config add-authtoken YOUR_TOKEN_HERE
            echo Get token from: https://ngrok.com
            pause
            exit /b 1
        )
    ) else (
        echo ❌ Ngrok not available
        pause
        exit /b 1
    )
) else if "%choice%"=="2" (
    if "%localtunnel_available%"=="true" (
        echo 🚀 Starting localtunnel...
        call tunnel\start_localtunnel.bat
    ) else (
        echo ❌ Localtunnel not available
        pause
        exit /b 1
    )
) else (
    echo ❌ Invalid choice
    pause
    exit /b 1
)
