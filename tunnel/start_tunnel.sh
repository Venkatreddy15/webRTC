#!/bin/bash

# Master Tunnel Script for WebRTC Application
# Choose between ngrok and localtunnel for exposing localhost to phones

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${BLUE}🌐 WebRTC Tunnel Manager${NC}"
echo "Choose your tunnel service to expose localhost to phones"
echo "when WiFi NAT blocks direct connections."
echo ""

# Function to check if service is available
check_service() {
    local service_name=$1
    local command=$2
    
    if command -v $command &> /dev/null; then
        echo -e "${GREEN}✅ $service_name: Available${NC}"
        return 0
    else
        echo -e "${RED}❌ $service_name: Not installed${NC}"
        return 1
    fi
}

# Function to check if service is authenticated
check_auth() {
    local service_name=$1
    local command=$2
    
    if $command config check &> /dev/null 2>&1; then
        echo -e "${GREEN}✅ $service_name: Authenticated${NC}"
        return 0
    else
        echo -e "${YELLOW}⚠️  $service_name: Needs authentication${NC}"
        return 1
    fi
}

# Check available services
echo -e "${CYAN}🔍 Checking available tunnel services...${NC}"
echo ""

ngrok_available=false
localtunnel_available=false

if check_service "Ngrok" "ngrok"; then
    ngrok_available=true
    if check_auth "Ngrok" "ngrok"; then
        ngrok_ready=true
    else
        ngrok_ready=false
    fi
fi

if check_service "Localtunnel" "lt"; then
    localtunnel_available=true
    localtunnel_ready=true  # Localtunnel doesn't need auth
fi

echo ""

# If no services available, show setup options
if ! $ngrok_available && ! $localtunnel_available; then
    echo -e "${RED}❌ No tunnel services available${NC}"
    echo ""
    echo -e "${YELLOW}📥 Setup Options:${NC}"
    echo "1. Install ngrok: ./tunnel/ngrok_setup.sh"
    echo "2. Install localtunnel: ./tunnel/localtunnel_setup.sh"
    echo ""
    echo "💡 Recommendation: Start with localtunnel (no account needed)"
    exit 1
fi

# Show available options
echo -e "${CYAN}🚀 Available Tunnel Options:${NC}"
echo ""

if $ngrok_available; then
    if $ngrok_ready; then
        echo -e "${GREEN}1. Ngrok (Ready to use)${NC}"
    else
        echo -e "${YELLOW}1. Ngrok (Needs authentication)${NC}"
    fi
fi

if $localtunnel_available; then
    echo -e "${GREEN}2. Localtunnel (Ready to use)${NC}"
fi

echo ""

# Get user choice
read -p "Choose tunnel service (1-2): " choice

case $choice in
    1)
        if $ngrok_available; then
            if $ngrok_ready; then
                echo -e "${GREEN}🚀 Starting ngrok tunnel...${NC}"
                ./tunnel/start_ngrok.sh
            else
                echo -e "${YELLOW}⚠️  Ngrok needs authentication${NC}"
                echo "Run: ngrok config add-authtoken YOUR_TOKEN_HERE"
                echo "Get token from: https://ngrok.com"
                exit 1
            fi
        else
            echo -e "${RED}❌ Ngrok not available${NC}"
            exit 1
        fi
        ;;
    2)
        if $localtunnel_available; then
            echo -e "${GREEN}🚀 Starting localtunnel...${NC}"
            ./tunnel/start_localtunnel.sh
        else
            echo -e "${RED}❌ Localtunnel not available${NC}"
            exit 1
        fi
        ;;
    *)
        echo -e "${RED}❌ Invalid choice${NC}"
        exit 1
        ;;
esac
