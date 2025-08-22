@echo off
setlocal enabledelayedexpansion

REM Localtunnel Setup Script for WebRTC Application (Windows)
REM Alternative to ngrok for exposing localhost to phones

echo 🚀 Localtunnel Setup for WebRTC Application
echo Alternative to ngrok for exposing localhost to phones
echo when WiFi NAT blocks direct connections.
echo.

REM Check if Node.js is installed
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js not found. Please install Node.js first.
    echo Download from: https://nodejs.org/
    echo.
    echo Alternative: Install via winget
    echo winget install OpenJS.NodeJS
    pause
    exit /b 1
)

echo ✅ Node.js found:
node --version
echo ✅ npm found:
npm --version
echo.

REM Check if localtunnel is already installed
lt --version >nul 2>&1
if errorlevel 1 (
    echo 📥 Installing localtunnel...
    
    REM Install localtunnel globally
    npm install -g localtunnel
    if errorlevel 1 (
        echo ❌ Failed to install localtunnel
        echo Try running with administrator privileges
        pause
        exit /b 1
    ) else (
        echo ✅ Localtunnel installed successfully
        lt --version
    )
    echo.
) else (
    echo ✅ Localtunnel is already installed
    lt --version
    echo.
)

echo 📱 Creating tunnel script...
echo.

REM Create tunnel script
echo @echo off > tunnel\start_localtunnel.bat
echo REM Start localtunnel for WebRTC application (Windows) >> tunnel\start_localtunnel.bat
echo REM This exposes your localhost to the internet for phone access >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo echo 🚀 Starting localtunnel for WebRTC... >> tunnel\start_localtunnel.bat
echo echo. >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo REM Check if localtunnel is installed >> tunnel\start_localtunnel.bat
echo lt --version ^>nul 2^>^&1 >> tunnel\start_localtunnel.bat
echo if errorlevel 1 ( >> tunnel\start_localtunnel.bat
echo     echo ❌ Localtunnel not found. Please run tunnel\localtunnel_setup.bat first >> tunnel\start_localtunnel.bat
echo     pause >> tunnel\start_localtunnel.bat
echo     exit /b 1 >> tunnel\start_localtunnel.bat
echo ) >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo REM Check if WebRTC app is running >> tunnel\start_localtunnel.bat
echo curl -s http://localhost:5000 ^>nul 2^>^&1 >> tunnel\start_localtunnel.bat
echo if errorlevel 1 ( >> tunnel\start_localtunnel.bat
echo     echo ⚠️  WebRTC application not running on port 5000 >> tunnel\start_localtunnel.bat
echo     echo Please start your application first: >> tunnel\start_localtunnel.bat
echo     echo start.bat >> tunnel\start_localtunnel.bat
echo     echo. >> tunnel\start_localtunnel.bat
echo     pause >> tunnel\start_localtunnel.bat
echo ) >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo echo ✅ Starting localtunnel on port 5000... >> tunnel\start_localtunnel.bat
echo echo This will create a public URL for your phone to access. >> tunnel\start_localtunnel.bat
echo echo. >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo REM Start localtunnel with custom subdomain if available >> tunnel\start_localtunnel.bat
echo lt --port 5000 --subdomain webrtc-app >> tunnel\start_localtunnel.bat
echo. >> tunnel\start_localtunnel.bat
echo echo. >> tunnel\start_localtunnel.bat
echo echo ✅ Localtunnel stopped >> tunnel\start_localtunnel.bat
echo pause >> tunnel\start_localtunnel.bat

echo ✅ Tunnel script created: tunnel\start_localtunnel.bat
echo.

REM Create usage instructions
echo # 🌐 Localtunnel Setup for WebRTC > tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo Localtunnel is an alternative to ngrok for exposing your localhost to phones when WiFi NAT blocks direct connections. >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 🚀 Quick Start >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ### 1. Install localtunnel >> tunnel\localtunnel_README.md
echo ```bash >> tunnel\localtunnel_README.md
echo # Windows >> tunnel\localtunnel_README.md
echo tunnel\localtunnel_setup.bat >> tunnel\localtunnel_README.md
echo ``` >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ### 2. Start tunnel >> tunnel\localtunnel_README.md
echo ```bash >> tunnel\localtunnel_README.md
echo # Windows >> tunnel\localtunnel_README.md
echo tunnel\start_localtunnel.bat >> tunnel\localtunnel_README.md
echo ``` >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 📱 Phone Access >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo 1. **Start your WebRTC app**: `start.bat` >> tunnel\localtunnel_README.md
echo 2. **Start localtunnel**: `tunnel\start_localtunnel.bat` >> tunnel\localtunnel_README.md
echo 3. **Copy the public URL** (e.g., `https://webrtc-app.loca.lt`) >> tunnel\localtunnel_README.md
echo 4. **Open URL on phone** - no WiFi restrictions! >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 🔑 Free Tier Features >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo - **Unlimited tunnels** - No session limits >> tunnel\localtunnel_README.md
echo - **Custom subdomains** - Use `--subdomain webrtc-app` >> tunnel\localtunnel_README.md
echo - **HTTPS support** - Secure connections >> tunnel\localtunnel_README.md
echo - **No authentication** - Works immediately >> tunnel\localtunnel_README.md
echo - **Open source** - Free forever >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 🛠️ Troubleshooting >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ### Port already in use >> tunnel\localtunnel_README.md
echo ```bash >> tunnel\localtunnel_README.md
echo # Kill existing localtunnel processes >> tunnel\localtunnel_README.md
echo taskkill /f /im node.exe >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo # Or use different port >> tunnel\localtunnel_README.md
echo lt --port 5001 --subdomain webrtc-app >> tunnel\localtunnel_README.md
echo ``` >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ### Subdomain taken >> tunnel\localtunnel_README.md
echo ```bash >> tunnel\localtunnel_README.md
echo # Use random subdomain >> tunnel\localtunnel_README.md
echo lt --port 5000 >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo # Or try different subdomain >> tunnel\localtunnel_README.md
echo lt --port 5000 --subdomain my-webrtc-app >> tunnel\localtunnel_README.md
echo ``` >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ### Connection refused >> tunnel\localtunnel_README.md
echo - Ensure WebRTC app is running on port 5000 >> tunnel\localtunnel_README.md
echo - Check firewall settings >> tunnel\localtunnel_README.md
echo - Try restarting the application >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 📊 Benefits vs Ngrok >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ^| Feature ^| Localtunnel ^| Ngrok ^| >> tunnel\localtunnel_README.md
echo ^|---------^|-------------^|-------^| >> tunnel\localtunnel_README.md
echo ^| **Setup** ^| ✅ No account needed ^| ❌ Account required ^| >> tunnel\localtunnel_README.md
echo ^| **Authentication** ^| ✅ None ^| ❌ Token required ^| >> tunnel\localtunnel_README.md
echo ^| **Subdomains** ^| ✅ Custom available ^| ✅ Custom available ^| >> tunnel\localtunnel_README.md
echo ^| **Limits** ^| ✅ Unlimited ^| ❌ Free tier limits ^| >> tunnel\localtunnel_README.md
echo ^| **Stability** ^| ⚠️ Variable ^| ✅ More stable ^| >> tunnel\localtunnel_README.md
echo ^| **Support** ^| ⚠️ Community ^| ✅ Official support ^| >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 🔒 Security Note >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo The public URL is visible to anyone who has the link. >> tunnel\localtunnel_README.md
echo For production use, consider: >> tunnel\localtunnel_README.md
echo - Using app-level authentication >> tunnel\localtunnel_README.md
echo - Implementing rate limiting >> tunnel\localtunnel_README.md
echo - Using paid ngrok plans for private tunnels >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo ## 🌟 Pro Tips >> tunnel\localtunnel_README.md
echo. >> tunnel\localtunnel_README.md
echo 1. **Custom subdomain**: Use `--subdomain webrtc-app` for memorable URLs >> tunnel\localtunnel_README.md
echo 2. **Multiple ports**: Run multiple tunnels for different services >> tunnel\localtunnel_README.md
echo 3. **Development**: Perfect for testing on different devices >> tunnel\localtunnel_README.md
echo 4. **Demos**: Great for client presentations >> tunnel\localtunnel_README.md

echo ✅ Documentation created: tunnel\localtunnel_README.md
echo.

echo 🎯 Next Steps:
echo 1. Localtunnel is ready to use!
echo 2. Start tunnel: tunnel\start_localtunnel.bat
echo 3. Share the public URL with your phone
echo.
echo ✅ Localtunnel setup complete!
echo Your WebRTC app can now be accessed from anywhere via localtunnel.
echo.
echo 💡 Tip: Localtunnel is simpler than ngrok - no account needed!
echo.
pause
