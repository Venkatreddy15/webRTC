@echo off
setlocal enabledelayedexpansion

REM Ngrok Setup Script for WebRTC Application (Windows)
REM Exposes localhost to phones when WiFi NAT blocks direct connections

echo 🚀 Ngrok Setup for WebRTC Application
echo This script sets up ngrok to expose your localhost to phones
echo when WiFi NAT blocks direct connections.
echo.

REM Check if ngrok is already installed
ngrok version >nul 2>&1
if errorlevel 1 (
    echo 📥 Installing ngrok...
    
    REM Check if winget is available (Windows 10 1709+)
    winget --version >nul 2>&1
    if errorlevel 1 (
        echo Installing ngrok manually...
        echo Please download ngrok from: https://ngrok.com/download
        echo Extract ngrok.exe to a folder in your PATH
        echo.
        echo Alternative: Install winget and run: winget install ngrok
        pause
        exit /b 1
    ) else (
        echo Installing ngrok via winget...
        winget install ngrok
        if errorlevel 1 (
            echo ❌ Failed to install ngrok via winget
            echo Please install manually from: https://ngrok.com/download
            pause
            exit /b 1
        )
    )
    
    REM Verify installation
    ngrok version >nul 2>&1
    if errorlevel 1 (
        echo ❌ Failed to install ngrok
        pause
        exit /b 1
    ) else (
        echo ✅ Ngrok installed successfully
        ngrok version
    )
) else (
    echo ✅ Ngrok is already installed
    ngrok version
)

echo.
echo 🔑 Setting up ngrok authentication...
echo You need to create a free account at https://ngrok.com
echo 1. Go to https://ngrok.com and sign up for free
echo 2. Get your authtoken from the dashboard
echo 3. Run: ngrok config add-authtoken YOUR_TOKEN_HERE
echo.

REM Check if ngrok is authenticated
ngrok config check >nul 2>&1
if errorlevel 1 (
    echo ⚠️  Ngrok needs authentication
    echo Run this command with your authtoken:
    echo ngrok config add-authtoken YOUR_TOKEN_HERE
    echo.
) else (
    echo ✅ Ngrok is already authenticated
)

echo 📱 Creating tunnel script...
echo.

REM Create tunnel script
echo @echo off > tunnel\start_ngrok.bat
echo REM Start ngrok tunnel for WebRTC application (Windows) >> tunnel\start_ngrok.bat
echo REM This exposes your localhost to the internet for phone access >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo echo 🚀 Starting ngrok tunnel for WebRTC... >> tunnel\start_ngrok.bat
echo echo. >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo REM Check if ngrok is installed >> tunnel\start_ngrok.bat
echo ngrok version ^>nul 2^>^&1 >> tunnel\start_ngrok.bat
echo if errorlevel 1 ( >> tunnel\start_ngrok.bat
echo     echo ❌ Ngrok not found. Please run tunnel\ngrok_setup.bat first >> tunnel\start_ngrok.bat
echo     pause >> tunnel\start_ngrok.bat
echo     exit /b 1 >> tunnel\start_ngrok.bat
echo ) >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo REM Check if ngrok is authenticated >> tunnel\start_ngrok.bat
echo if not ngrok config check ^>nul 2^>^&1 ( >> tunnel\start_ngrok.bat
echo     echo ❌ Ngrok not authenticated. Please run: >> tunnel\start_ngrok.bat
echo     echo ngrok config add-authtoken YOUR_TOKEN_HERE >> tunnel\start_ngrok.bat
echo     pause >> tunnel\start_ngrok.bat
echo     exit /b 1 >> tunnel\start_ngrok.bat
echo ) >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo REM Check if WebRTC app is running >> tunnel\start_ngrok.bat
echo curl -s http://localhost:5000 ^>nul 2^>^&1 >> tunnel\start_ngrok.bat
echo if errorlevel 1 ( >> tunnel\start_ngrok.bat
echo     echo ⚠️  WebRTC application not running on port 5000 >> tunnel\start_ngrok.bat
echo     echo Please start your application first: >> tunnel\start_ngrok.bat
echo     echo start.bat >> tunnel\start_ngrok.bat
echo     echo. >> tunnel\start_ngrok.bat
echo     pause >> tunnel\start_ngrok.bat
echo ) >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo echo ✅ Starting ngrok tunnel on port 5000... >> tunnel\start_ngrok.bat
echo echo This will create a public URL for your phone to access. >> tunnel\start_ngrok.bat
echo echo. >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo REM Start ngrok with HTTP tunnel on port 5000 >> tunnel\start_ngrok.bat
echo ngrok http 5000 >> tunnel\start_ngrok.bat
echo. >> tunnel\start_ngrok.bat
echo echo. >> tunnel\start_ngrok.bat
echo echo ✅ Ngrok tunnel stopped >> tunnel\start_ngrok.bat
echo pause >> tunnel\start_ngrok.bat

echo ✅ Tunnel script created: tunnel\start_ngrok.bat
echo.

REM Create usage instructions
echo # 🌐 Ngrok Tunnel Setup for WebRTC > tunnel\README.md
echo. >> tunnel\README.md
echo This tunnel allows phones to access your WebRTC application even when WiFi NAT blocks direct connections. >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 🚀 Quick Start >> tunnel\README.md
echo. >> tunnel\README.md
echo ### 1. Install ngrok >> tunnel\README.md
echo ```bash >> tunnel\README.md
echo # Windows >> tunnel\README.md
echo tunnel\ngrok_setup.bat >> tunnel\README.md
echo ``` >> tunnel\README.md
echo. >> tunnel\README.md
echo ### 2. Create free account >> tunnel\README.md
echo - Go to [https://ngrok.com](https://ngrok.com) >> tunnel\README.md
echo - Sign up for free account >> tunnel\README.md
echo - Get your authtoken from dashboard >> tunnel\README.md
echo. >> tunnel\README.md
echo ### 3. Authenticate ngrok >> tunnel\README.md
echo ```bash >> tunnel\README.md
echo ngrok config add-authtoken YOUR_TOKEN_HERE >> tunnel\README.md
echo ``` >> tunnel\README.md
echo. >> tunnel\README.md
echo ### 4. Start tunnel >> tunnel\README.md
echo ```bash >> tunnel\README.md
echo # Windows >> tunnel\README.md
echo tunnel\start_ngrok.bat >> tunnel\README.md
echo ``` >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 📱 Phone Access >> tunnel\README.md
echo. >> tunnel\README.md
echo 1. **Start your WebRTC app**: `start.bat` >> tunnel\README.md
echo 2. **Start ngrok tunnel**: `tunnel\start_ngrok.bat` >> tunnel\README.md
echo 3. **Copy the public URL** (e.g., `https://abc123.ngrok.io`) >> tunnel\README.md
echo 4. **Open URL on phone** - no WiFi restrictions! >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 🔑 Free Tier Limits >> tunnel\README.md
echo. >> tunnel\README.md
echo - **4 tunnels per session** >> tunnel\README.md
echo - **40 connections per minute** >> tunnel\README.md
echo - **2 sessions per minute** >> tunnel\README.md
echo - **Perfect for testing and demos** >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 🛠️ Troubleshooting >> tunnel\README.md
echo. >> tunnel\README.md
echo ### Port already in use >> tunnel\README.md
echo ```bash >> tunnel\README.md
echo # Kill existing ngrok processes >> tunnel\README.md
echo taskkill /f /im ngrok.exe >> tunnel\README.md
echo. >> tunnel\README.md
echo # Or use different port >> tunnel\README.md
echo ngrok http 5001 >> tunnel\README.md
echo ``` >> tunnel\README.md
echo. >> tunnel\README.md
echo ### Authentication failed >> tunnel\README.md
echo ```bash >> tunnel\README.md
echo # Check config >> tunnel\README.md
echo ngrok config check >> tunnel\README.md
echo. >> tunnel\README.md
echo # Re-authenticate >> tunnel\README.md
echo ngrok config add-authtoken YOUR_TOKEN_HERE >> tunnel\README.md
echo ``` >> tunnel\README.md
echo. >> tunnel\README.md
echo ### Connection refused >> tunnel\README.md
echo - Ensure WebRTC app is running on port 5000 >> tunnel\README.md
echo - Check firewall settings >> tunnel\README.md
echo - Try restarting the application >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 📊 Benefits >> tunnel\README.md
echo. >> tunnel\README.md
echo ✅ **No WiFi restrictions** - Works from anywhere  >> tunnel\README.md
echo ✅ **Public URL** - Easy to share with phones  >> tunnel\README.md
echo ✅ **HTTPS support** - Secure connections  >> tunnel\README.md
echo ✅ **Real-time logs** - Monitor connections  >> tunnel\README.md
echo ✅ **Free tier** - No cost for testing  >> tunnel\README.md
echo. >> tunnel\README.md
echo ## 🔒 Security Note >> tunnel\README.md
echo. >> tunnel\README.md
echo The public URL is visible to anyone who has the link. >> tunnel\README.md
echo For production use, consider: >> tunnel\README.md
echo - Using ngrok's authentication features >> tunnel\README.md
echo - Implementing app-level security >> tunnel\README.md
echo - Using paid ngrok plans for private tunnels >> tunnel\README.md

echo ✅ Documentation created: tunnel\README.md
echo.

echo 🎯 Next Steps:
echo 1. Create free account at https://ngrok.com
echo 2. Get your authtoken from dashboard
echo 3. Run: ngrok config add-authtoken YOUR_TOKEN_HERE
echo 4. Start tunnel: tunnel\start_ngrok.bat
echo.
echo ✅ Ngrok setup complete!
echo Your WebRTC app can now be accessed from anywhere via ngrok tunnel.
echo.
pause
