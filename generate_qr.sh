#!/bin/bash

# WebRTC QR Code Generator for Phone Access
# Generates a QR code that phones can scan to access the website

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 WebRTC QR Code Generator for Phone Access${NC}"
echo "============================================="
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    if ! command -v python &> /dev/null; then
        echo -e "${RED}❌ Python not found! Please install Python first.${NC}"
        echo ""
        echo "Install via package manager:"
        echo "  Ubuntu/Debian: sudo apt install python3 python3-pip"
        echo "  macOS: brew install python3"
        echo "  Or download from: https://python.org/downloads/"
        exit 1
    else
        PYTHON_CMD="python"
    fi
else
    PYTHON_CMD="python3"
fi

echo -e "${GREEN}✅ Python found:${NC}"
$PYTHON_CMD --version
echo ""

# Check if qrcode module is installed
if ! $PYTHON_CMD -c "import qrcode" &> /dev/null; then
    echo -e "${YELLOW}📥 Installing qrcode module...${NC}"
    
    if ! pip3 install qrcode[pil] 2>/dev/null; then
        if ! pip install qrcode[pil] 2>/dev/null; then
            echo -e "${RED}❌ Failed to install qrcode module${NC}"
            echo "Try running with sudo or use: pip3 install --user qrcode[pil]"
            exit 1
        fi
    fi
    
    echo -e "${GREEN}✅ qrcode module installed successfully${NC}"
    echo ""
else
    echo -e "${GREEN}✅ qrcode module already installed${NC}"
    echo ""
fi

# Check if WebRTC app is running
echo -e "${BLUE}🔍 Checking if WebRTC app is running...${NC}"
if ! curl -s http://localhost:5000 > /dev/null; then
    echo -e "${YELLOW}⚠️  WebRTC application not running on port 5000${NC}"
    echo ""
    echo "Please start your application first:"
    echo "./start.sh"
    echo ""
    echo "Or continue to generate QR code anyway..."
    echo ""
    read -p "Press Enter to continue..."
else
    echo -e "${GREEN}✅ WebRTC application is running on port 5000${NC}"
    echo ""
fi

# Generate QR code
echo -e "${BLUE}🎯 Generating QR code for phone access...${NC}"
$PYTHON_CMD generate_qr.py

echo ""
echo -e "${GREEN}🎉 QR code generation complete!${NC}"
echo ""
echo -e "${BLUE}📱 Next steps:${NC}"
echo "1. Open website_qr.png on your computer"
echo "2. Scan with your phone's camera"
echo "3. Allow camera permissions"
echo "4. Start using the WebRTC app!"
echo ""
echo -e "${YELLOW}💡 Tip: Make sure your phone is on the same WiFi network!${NC}"
