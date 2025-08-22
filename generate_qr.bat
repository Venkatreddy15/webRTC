@echo off
echo 🚀 WebRTC QR Code Generator for Phone Access
echo =============================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python not found! Please install Python first.
    echo.
    echo Download from: https://python.org/downloads/
    echo Or install via winget: winget install Python.Python.3.11
    echo.
    pause
    exit /b 1
)

echo ✅ Python found:
python --version
echo.

REM Check if qrcode module is installed
python -c "import qrcode" >nul 2>&1
if errorlevel 1 (
    echo 📥 Installing qrcode module...
    pip install qrcode[pil]
    if errorlevel 1 (
        echo ❌ Failed to install qrcode module
        echo Try running as administrator or use: pip install --user qrcode[pil]
        pause
        exit /b 1
    )
    echo ✅ qrcode module installed successfully
    echo.
) else (
    echo ✅ qrcode module already installed
    echo.
)

REM Check if WebRTC app is running
echo 🔍 Checking if WebRTC app is running...
curl -s http://localhost:5000 >nul 2>&1
if errorlevel 1 (
    echo ⚠️  WebRTC application not running on port 5000
    echo.
    echo Please start your application first:
    echo start.bat
    echo.
    echo Or continue to generate QR code anyway...
    echo.
    pause
) else (
    echo ✅ WebRTC application is running on port 5000
    echo.
)

REM Generate QR code
echo 🎯 Generating QR code for phone access...
python generate_qr.py

echo.
echo 🎉 QR code generation complete!
echo.
echo 📱 Next steps:
echo 1. Open website_qr.png on your computer
echo 2. Scan with your phone's camera
echo 3. Allow camera permissions
echo 4. Start using the WebRTC app!
echo.
pause
