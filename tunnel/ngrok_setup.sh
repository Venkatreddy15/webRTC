#!/bin/bash

# Ngrok Setup Script for WebRTC Application
# Exposes localhost to phones when WiFi NAT blocks direct connections

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Ngrok Setup for WebRTC Application${NC}"
echo "This script sets up ngrok to expose your localhost to phones"
echo "when WiFi NAT blocks direct connections."
echo ""

# Check if ngrok is already installed
if command -v ngrok &> /dev/null; then
    echo -e "${GREEN}✅ Ngrok is already installed${NC}"
    ngrok version
    echo ""
else
    echo -e "${YELLOW}📥 Installing ngrok...${NC}"
    
    # Detect OS and install ngrok
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        if command -v apt-get &> /dev/null; then
            # Ubuntu/Debian
            echo "Installing ngrok on Ubuntu/Debian..."
            curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
            echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | sudo tee /etc/apt/sources.list.d/ngrok.list
            sudo apt update && sudo apt install ngrok
        elif command -v yum &> /dev/null; then
            # CentOS/RHEL
            echo "Installing ngrok on CentOS/RHEL..."
            curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/yum.repos.d/ngrok.repo >/dev/null
            sudo yum install ngrok
        else
            echo "Installing ngrok manually..."
            wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz
            tar xvzf ngrok-v3-stable-linux-amd64.tgz
            sudo mv ngrok /usr/local/bin/
            rm ngrok-v3-stable-linux-amd64.tgz
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &> /dev/null; then
            echo "Installing ngrok via Homebrew..."
            brew install ngrok/ngrok/ngrok
        else
            echo "Installing ngrok manually..."
            curl -O https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-darwin-amd64.zip
            unzip ngrok-v3-stable-darwin-amd64.zip
            sudo mv ngrok /usr/local/bin/
            rm ngrok-v3-stable-darwin-amd64.zip
        fi
    else
        echo -e "${RED}❌ Unsupported OS: $OSTYPE${NC}"
        echo "Please install ngrok manually from: https://ngrok.com/download"
        exit 1
    fi
    
    # Verify installation
    if command -v ngrok &> /dev/null; then
        echo -e "${GREEN}✅ Ngrok installed successfully${NC}"
        ngrok version
    else
        echo -e "${RED}❌ Failed to install ngrok${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${BLUE}🔑 Setting up ngrok authentication...${NC}"
echo "You need to create a free account at https://ngrok.com"
echo "1. Go to https://ngrok.com and sign up for free"
echo "2. Get your authtoken from the dashboard"
echo "3. Run: ngrok config add-authtoken YOUR_TOKEN_HERE"
echo ""

# Check if ngrok is authenticated
if ngrok config check &> /dev/null; then
    echo -e "${GREEN}✅ Ngrok is already authenticated${NC}"
else
    echo -e "${YELLOW}⚠️  Ngrok needs authentication${NC}"
    echo "Run this command with your authtoken:"
    echo "ngrok config add-authtoken YOUR_TOKEN_HERE"
    echo ""
fi

echo -e "${BLUE}📱 Creating tunnel script...${NC}"

# Create tunnel script
cat > tunnel/start_ngrok.sh << 'EOF'
#!/bin/bash

# Start ngrok tunnel for WebRTC application
# This exposes your localhost to the internet for phone access

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Starting ngrok tunnel for WebRTC...${NC}"
echo ""

# Check if ngrok is installed
if ! command -v ngrok &> /dev/null; then
    echo -e "${YELLOW}❌ Ngrok not found. Please run ./tunnel/ngrok_setup.sh first${NC}"
    exit 1
fi

# Check if ngrok is authenticated
if ! ngrok config check &> /dev/null; then
    echo -e "${YELLOW}❌ Ngrok not authenticated. Please run:${NC}"
    echo "ngrok config add-authtoken YOUR_TOKEN_HERE"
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

echo -e "${GREEN}✅ Starting ngrok tunnel on port 5000...${NC}"
echo "This will create a public URL for your phone to access."
echo ""

# Start ngrok tunnel
echo -e "${BLUE}🌐 Public URL will appear below:${NC}"
echo ""

# Start ngrok with HTTP tunnel on port 5000
ngrok http 5000

echo ""
echo -e "${GREEN}✅ Ngrok tunnel stopped${NC}"
EOF

chmod +x tunnel/start_ngrok.sh

echo -e "${GREEN}✅ Tunnel script created: tunnel/start_ngrok.sh${NC}"
echo ""

# Create Windows batch file
cat > tunnel/start_ngrok.bat << 'EOF'
@echo off
REM Start ngrok tunnel for WebRTC application (Windows)
REM This exposes your localhost to the internet for phone access

echo 🚀 Starting ngrok tunnel for WebRTC...
echo.

REM Check if ngrok is installed
ngrok version >nul 2>&1
if errorlevel 1 (
    echo ❌ Ngrok not found. Please run tunnel\ngrok_setup.bat first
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

echo ✅ Starting ngrok tunnel on port 5000...
echo This will create a public URL for your phone to access.
echo.

REM Start ngrok with HTTP tunnel on port 5000
ngrok http 5000

echo.
echo ✅ Ngrok tunnel stopped
pause
EOF

echo -e "${GREEN}✅ Windows script created: tunnel/start_ngrok.bat${NC}"
echo ""

# Create usage instructions
cat > tunnel/README.md << 'EOF'
# 🌐 Ngrok Tunnel Setup for WebRTC

This tunnel allows phones to access your WebRTC application even when WiFi NAT blocks direct connections.

## 🚀 Quick Start

### 1. Install ngrok
```bash
# Linux/Mac
./tunnel/ngrok_setup.sh

# Windows
tunnel\ngrok_setup.bat
```

### 2. Create free account
- Go to [https://ngrok.com](https://ngrok.com)
- Sign up for free account
- Get your authtoken from dashboard

### 3. Authenticate ngrok
```bash
ngrok config add-authtoken YOUR_TOKEN_HERE
```

### 4. Start tunnel
```bash
# Linux/Mac
./tunnel/start_ngrok.sh

# Windows
tunnel\start_ngrok.bat
```

## 📱 Phone Access

1. **Start your WebRTC app**: `./start.sh`
2. **Start ngrok tunnel**: `./tunnel/start_ngrok.sh`
3. **Copy the public URL** (e.g., `https://abc123.ngrok.io`)
4. **Open URL on phone** - no WiFi restrictions!

## 🔑 Free Tier Limits

- **4 tunnels per session**
- **40 connections per minute**
- **2 sessions per minute**
- **Perfect for testing and demos**

## 🛠️ Troubleshooting

### Port already in use
```bash
# Kill existing ngrok processes
pkill ngrok

# Or use different port
ngrok http 5001
```

### Authentication failed
```bash
# Check config
ngrok config check

# Re-authenticate
ngrok config add-authtoken YOUR_TOKEN_HERE
```

### Connection refused
- Ensure WebRTC app is running on port 5000
- Check firewall settings
- Try restarting the application

## 📊 Benefits

✅ **No WiFi restrictions** - Works from anywhere  
✅ **Public URL** - Easy to share with phones  
✅ **HTTPS support** - Secure connections  
✅ **Real-time logs** - Monitor connections  
✅ **Free tier** - No cost for testing  

## 🔒 Security Note

The public URL is visible to anyone who has the link.
For production use, consider:
- Using ngrok's authentication features
- Implementing app-level security
- Using paid ngrok plans for private tunnels
EOF

echo -e "${GREEN}✅ Documentation created: tunnel/README.md${NC}"
echo ""

echo -e "${BLUE}🎯 Next Steps:${NC}"
echo "1. Create free account at https://ngrok.com"
echo "2. Get your authtoken from dashboard"
echo "3. Run: ngrok config add-authtoken YOUR_TOKEN_HERE"
echo "4. Start tunnel: ./tunnel/start_ngrok.sh"
echo ""
echo -e "${GREEN}✅ Ngrok setup complete!${NC}"
echo "Your WebRTC app can now be accessed from anywhere via ngrok tunnel."
