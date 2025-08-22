#!/bin/bash

# Localtunnel Setup Script for WebRTC Application
# Alternative to ngrok for exposing localhost to phones

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Localtunnel Setup for WebRTC Application${NC}"
echo "Alternative to ngrok for exposing localhost to phones"
echo "when WiFi NAT blocks direct connections."
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js not found. Please install Node.js first.${NC}"
    echo "Download from: https://nodejs.org/"
    echo "Or install via package manager:"
    echo "  Ubuntu/Debian: sudo apt install nodejs npm"
    echo "  macOS: brew install node"
    exit 1
fi

echo -e "${GREEN}✅ Node.js found: $(node --version)${NC}"
echo -e "${GREEN}✅ npm found: $(npm --version)${NC}"
echo ""

# Check if localtunnel is already installed
if command -v lt &> /dev/null; then
    echo -e "${GREEN}✅ Localtunnel is already installed${NC}"
    lt --version
    echo ""
else
    echo -e "${YELLOW}📥 Installing localtunnel...${NC}"
    
    # Install localtunnel globally
    if npm install -g localtunnel; then
        echo -e "${GREEN}✅ Localtunnel installed successfully${NC}"
        lt --version
    else
        echo -e "${RED}❌ Failed to install localtunnel${NC}"
        echo "Try running with sudo: sudo npm install -g localtunnel"
        exit 1
    fi
    echo ""
fi

echo -e "${BLUE}📱 Creating tunnel script...${NC}"

# Create tunnel script
cat > tunnel/start_localtunnel.sh << 'EOF'
#!/bin/bash

# Start localtunnel for WebRTC application
# This exposes your localhost to the internet for phone access

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Starting localtunnel for WebRTC...${NC}"
echo ""

# Check if localtunnel is installed
if ! command -v lt &> /dev/null; then
    echo -e "${YELLOW}❌ Localtunnel not found. Please run ./tunnel/localtunnel_setup.sh first${NC}"
    exit 1
fi

# Check if WebRTC app is running
if ! curl -s http://localhost:5000 > /dev/null; then
    echo -e "${YELLOW}⚠️  WebRTC application not running on port 5000${NC}"
    echo "Please start your application first:"
    echo "./start.sh"
    echo ""
    read -p "Press Enter to continue anyway..."
fi

echo -e "${GREEN}✅ Starting localtunnel on port 5000...${NC}"
echo "This will create a public URL for your phone to access."
echo ""

# Start localtunnel
echo -e "${BLUE}🌐 Public URL will appear below:${NC}"
echo ""

# Start localtunnel with custom subdomain if available
lt --port 5000 --subdomain webrtc-app

echo ""
echo -e "${GREEN}✅ Localtunnel stopped${NC}"
EOF

chmod +x tunnel/start_localtunnel.sh

echo -e "${GREEN}✅ Tunnel script created: tunnel/start_localtunnel.sh${NC}"
echo ""

# Create Windows batch file
cat > tunnel/start_localtunnel.bat << 'EOF'
@echo off
REM Start localtunnel for WebRTC application (Windows)
REM This exposes your localhost to the internet for phone access

echo 🚀 Starting localtunnel for WebRTC...
echo.

REM Check if localtunnel is installed
lt --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Localtunnel not found. Please run tunnel\localtunnel_setup.bat first
    pause
    exit /b 1
)

REM Check if WebRTC app is running
curl -s http://localhost:5000 >nul 2>&1
if errorlevel 1 (
    echo ⚠️  WebRTC application not running on port 5000
    echo Please start your application first:
    echo start.bat
    echo.
    pause
)

echo ✅ Starting localtunnel on port 5000...
echo This will create a public URL for your phone to access.
echo.

REM Start localtunnel with custom subdomain if available
lt --port 5000 --subdomain webrtc-app

echo.
echo ✅ Localtunnel stopped
pause
EOF

echo -e "${GREEN}✅ Windows script created: tunnel/start_localtunnel.bat${NC}"
echo ""

# Create usage instructions
cat > tunnel/localtunnel_README.md << 'EOF'
# 🌐 Localtunnel Setup for WebRTC

Localtunnel is an alternative to ngrok for exposing your localhost to phones when WiFi NAT blocks direct connections.

## 🚀 Quick Start

### 1. Install localtunnel
```bash
# Linux/Mac
./tunnel/localtunnel_setup.sh

# Windows
tunnel\localtunnel_setup.bat
```

### 2. Start tunnel
```bash
# Linux/Mac
./tunnel/start_localtunnel.sh

# Windows
tunnel\start_localtunnel.bat
```

## 📱 Phone Access

1. **Start your WebRTC app**: `./start.sh`
2. **Start localtunnel**: `./tunnel/start_localtunnel.sh`
3. **Copy the public URL** (e.g., `https://webrtc-app.loca.lt`)
4. **Open URL on phone** - no WiFi restrictions!

## 🔑 Free Tier Features

- **Unlimited tunnels** - No session limits
- **Custom subdomains** - Use `--subdomain webrtc-app`
- **HTTPS support** - Secure connections
- **No authentication** - Works immediately
- **Open source** - Free forever

## 🛠️ Troubleshooting

### Port already in use
```bash
# Kill existing localtunnel processes
pkill -f "lt --port"

# Or use different port
lt --port 5001 --subdomain webrtc-app
```

### Subdomain taken
```bash
# Use random subdomain
lt --port 5000

# Or try different subdomain
lt --port 5000 --subdomain my-webrtc-app
```

### Connection refused
- Ensure WebRTC app is running on port 5000
- Check firewall settings
- Try restarting the application

## 📊 Benefits vs Ngrok

| Feature | Localtunnel | Ngrok |
|---------|-------------|-------|
| **Setup** | ✅ No account needed | ❌ Account required |
| **Authentication** | ✅ None | ❌ Token required |
| **Subdomains** | ✅ Custom available | ✅ Custom available |
| **Limits** | ✅ Unlimited | ❌ Free tier limits |
| **Stability** | ⚠️ Variable | ✅ More stable |
| **Support** | ⚠️ Community | ✅ Official support |

## 🔒 Security Note

The public URL is visible to anyone who has the link.
For production use, consider:
- Using app-level authentication
- Implementing rate limiting
- Using paid ngrok plans for private tunnels

## 🌟 Pro Tips

1. **Custom subdomain**: Use `--subdomain webrtc-app` for memorable URLs
2. **Multiple ports**: Run multiple tunnels for different services
3. **Development**: Perfect for testing on different devices
4. **Demos**: Great for client presentations
EOF

echo -e "${GREEN}✅ Documentation created: tunnel/localtunnel_README.md${NC}"
echo ""

echo -e "${BLUE}🎯 Next Steps:${NC}"
echo "1. Localtunnel is ready to use!"
echo "2. Start tunnel: ./tunnel/start_localtunnel.sh"
echo "3. Share the public URL with your phone"
echo ""
echo -e "${GREEN}✅ Localtunnel setup complete!${NC}"
echo "Your WebRTC app can now be accessed from anywhere via localtunnel."
echo ""
echo -e "${YELLOW}💡 Tip: Localtunnel is simpler than ngrok - no account needed!${NC}"
