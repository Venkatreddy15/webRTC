@echo off
setlocal enabledelayedexpansion

REM Default mode if not specified
if "%MODE%"=="" set MODE=wasm

echo 🚀 Starting WebRTC Object Detection...
echo 📱 Mode: %MODE%
echo.

if /i "%MODE%"=="wasm" goto :wasm_mode
if /i "%MODE%"=="server" goto :server_mode
goto :invalid_mode

:wasm_mode
echo 🌐 Starting in WASM (Browser) mode...
echo    - Uses TensorFlow.js WASM backend
echo    - Runs entirely in the browser
echo    - No server-side processing
echo.

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Error: Docker is not running. Please start Docker first.
    pause
    exit /b 1
)

REM Start the WASM frontend
echo 🐳 Starting Docker container...
docker-compose up --build -d

if errorlevel 1 (
    echo ❌ Failed to start WASM mode
    pause
    exit /b 1
)

echo ✅ WASM mode started successfully!
echo 🌐 Access your application at: http://localhost:5000
echo 📱 For mobile access, use your computer's LAN IP: http://[YOUR_IP]:5000
echo.
echo 📊 Container status:
docker ps --filter "name=webrtc-copy-frontend"
goto :end

:server_mode
echo 🖥️  Starting in Server mode...
echo    - Uses server-side processing
echo    - Requires additional server setup
echo    - Better performance for heavy workloads
echo.

echo ⚠️  Server mode is not yet implemented in this version.
echo    Please use MODE=wasm for now.
echo.
echo 💡 To implement server mode, you would need:
echo    - Python/Node.js server with OpenCV
echo    - WebSocket connections for real-time video
echo    - Server-side object detection models
pause
exit /b 1

:invalid_mode
echo ❌ Invalid mode: %MODE%
echo.
echo 📋 Available modes:
echo    MODE=wasm    - Browser-based WASM mode (default)
echo    MODE=server  - Server-side processing mode (not implemented)
echo.
echo 💡 Usage examples:
echo    start.bat              # Start with default WASM mode
echo    set MODE=wasm && start.bat    # Explicitly start WASM mode
echo    set MODE=server && start.bat  # Start server mode (not implemented)
pause
exit /b 1

:end
echo.
echo 🔧 To change modes, set the MODE environment variable:
echo    set MODE=wasm    # For WASM mode
echo    set MODE=server  # For server mode (when implemented)
echo.
echo 🛑 To stop the application:
echo    docker-compose down
echo.
pause
