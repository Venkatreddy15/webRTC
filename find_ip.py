#!/usr/bin/env python3
"""
Find Local IP Address
Helps identify the correct local network IP address
"""

import socket
import subprocess
import os

def find_local_ips():
    """Find all possible local IP addresses"""
    print("🔍 Finding Local IP Addresses")
    print("=" * 40)
    print()
    
    ips_found = []
    
    # Method 1: Get from hostname
    try:
        hostname = socket.gethostname()
        local_ips = socket.gethostbyname_ex(hostname)[2]
        print("📡 From hostname:")
        for ip in local_ips:
            print(f"   • {ip}")
            if ip != "127.0.0.1":
                ips_found.append(ip)
        print()
    except Exception as e:
        print(f"❌ Could not get IP from hostname: {e}")
        print()
    
    # Method 2: Connect to external address
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            local_ip = s.getsockname()[0]
            print("🌐 From external connection:")
            print(f"   • {local_ip}")
            if local_ip != "127.0.0.1":
                ips_found.append(local_ip)
            print()
    except Exception as e:
        print(f"❌ Could not get IP from external connection: {e}")
        print()
    
    # Method 3: System commands
    try:
        if os.name == 'nt':  # Windows
            print("🪟 From Windows ipconfig:")
            result = subprocess.run(['ipconfig'], capture_output=True, text=True)
            lines = result.stdout.split('\n')
            for line in lines:
                if 'IPv4 Address' in line and ':' in line:
                    ip = line.split(':')[1].strip()
                    if ip and ip != '127.0.0.1':
                        print(f"   • {ip}")
                        ips_found.append(ip)
        else:  # Linux/Mac
            print("🐧 From Linux/Mac hostname:")
            result = subprocess.run(['hostname', '-I'], capture_output=True, text=True)
            ips = result.stdout.strip().split()
            for ip in ips:
                if ip != '127.0.0.1':
                    print(f"   • {ip}")
                    ips_found.append(ip)
        print()
    except Exception as e:
        print(f"❌ Could not get IP from system command: {e}")
        print()
    
    # Filter and display results
    print("🎯 Most Likely Local Network IPs:")
    print("=" * 40)
    
    if not ips_found:
        print("❌ No local network IPs found!")
        print("   Try running as administrator or check network settings")
        return None
    
    # Remove duplicates and filter local network IPs
    unique_ips = list(set(ips_found))
    local_network_ips = []
    
    for ip in unique_ips:
        if (ip.startswith('192.168.') or 
            ip.startswith('10.') or 
            ip.startswith('172.16.') or
            ip.startswith('172.17.') or
            ip.startswith('172.18.') or
            ip.startswith('172.19.') or
            ip.startswith('172.20.') or
            ip.startswith('172.21.') or
            ip.startswith('172.22.') or
            ip.startswith('172.23.') or
            ip.startswith('172.24.') or
            ip.startswith('172.25.') or
            ip.startswith('172.26.') or
            ip.startswith('172.27.') or
            ip.startswith('172.28.') or
            ip.startswith('172.29.') or
            ip.startswith('172.30.') or
            ip.startswith('172.31.')):
            local_network_ips.append(ip)
    
    if local_network_ips:
        print("✅ Local network IPs found:")
        for i, ip in enumerate(local_network_ips, 1):
            print(f"   {i}. {ip}")
        
        print()
        print("💡 Recommendation:")
        if local_network_ips:
            recommended = local_network_ips[0]
            print(f"   Use: {recommended} (first local network IP)")
            print(f"   Website URL: http://{recommended}:5000")
        
        return local_network_ips
    else:
        print("⚠️  No local network IPs found in common ranges")
        print("   You may need to manually check your network settings")
        return None

def main():
    """Main function"""
    print("🚀 Local IP Address Finder")
    print("=" * 40)
    print()
    
    ips = find_local_ips()
    
    if ips:
        print()
        print("🎯 Next Steps:")
        print("1. Choose the IP address that matches your network")
        print("2. Run: python generate_qr_manual.py")
        print("3. Enter the correct IP when prompted")
        print("4. Generate QR code for phone access")
    else:
        print()
        print("🔧 Troubleshooting:")
        print("1. Check if you're connected to WiFi")
        print("2. Try running as administrator")
        print("3. Check Windows Defender/Firewall settings")
        print("4. Manually check your IP with 'ipconfig' (Windows)")

if __name__ == "__main__":
    main()
