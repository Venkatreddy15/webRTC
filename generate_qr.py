#!/usr/bin/env python3
"""
QR Code Generator for WebRTC Website
Generates a QR code that phones can scan to access the website
"""

import qrcode
import socket
import webbrowser
import os
from pathlib import Path

def get_local_ip():
    """Get the correct local IP address of this machine"""
    try:
        # Method 1: Get all network interfaces
        hostname = socket.gethostname()
        local_ips = socket.gethostbyname_ex(hostname)[2]
        
        # Filter out localhost and find the most likely local network IP
        valid_ips = []
        for ip in local_ips:
            if ip.startswith('192.168.') or ip.startswith('10.') or ip.startswith('172.'):
                valid_ips.append(ip)
        
        if valid_ips:
            # Return the first valid local network IP
            return valid_ips[0]
        
        # Method 2: Connect to external address to determine local IP
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            local_ip = s.getsockname()[0]
            if local_ip != "127.0.0.1":
                return local_ip
        
        # Method 3: Try to get from network interface
        try:
            import subprocess
            if os.name == 'nt':  # Windows
                result = subprocess.run(['ipconfig'], capture_output=True, text=True)
                lines = result.stdout.split('\n')
                for line in lines:
                    if 'IPv4 Address' in line and '192.168.' in line:
                        ip = line.split(':')[1].strip()
                        if ip and ip != '127.0.0.1':
                            return ip
            else:  # Linux/Mac
                result = subprocess.run(['hostname', '-I'], capture_output=True, text=True)
                ips = result.stdout.strip().split()
                for ip in ips:
                    if ip.startswith('192.168.') or ip.startswith('10.') or ip.startswith('172.'):
                        return ip
        except:
            pass
        
        # Fallback: return localhost
        return "127.0.0.1"
        
    except Exception as e:
        print(f"⚠️  Warning: Could not determine local IP: {e}")
        return "127.0.0.1"

def generate_qr_code(url, filename="website_qr.png"):
    """Generate QR code for the given URL"""
    # Create QR code instance
    qr = qrcode.QRCode(
        version=1,
        error_correction=qrcode.constants.ERROR_CORRECT_L,
        box_size=10,
        border=4,
    )
    
    # Add data to QR code
    qr.add_data(url)
    qr.make(fit=True)
    
    # Create image
    img = qr.make_image(fill_color="black", back_color="white")
    
    # Save image
    img.save(filename)
    print(f"✅ QR code saved as: {filename}")
    
    return filename

def create_instructions_file(url, filename="phone_instructions.txt"):
    """Create a text file with instructions for phone users"""
    instructions = f"""📱 Phone Join Instructions for WebRTC App

🌐 Website URL: {url}

📋 Steps to Join:
1. Make sure your phone is on the same WiFi as this computer
2. Open your phone's camera app
3. Point camera at the QR code (website_qr.png)
4. Tap the notification that appears
5. Allow camera permissions when prompted
6. Start using the WebRTC app!

🔧 Alternative Methods:
- Type the URL directly in your phone's browser
- Share the QR code image with others

📱 Supported Browsers:
- Chrome (Android/iOS)
- Safari (iOS)
- Firefox (Android/iOS)
- Edge (Android/iOS)

⚠️  Requirements:
- Same WiFi network
- Modern mobile browser
- Camera permissions enabled
- HTTPS or localhost (for camera access)

🚀 Features Available:
- Real-time object detection
- Camera switching (front/back)
- Performance metrics
- Benchmark tools

Need help? Check the main README.md file for troubleshooting.
"""
    
    with open(filename, 'w', encoding='utf-8') as f:
        f.write(instructions)
    
    print(f"✅ Instructions saved as: {filename}")

def main():
    """Main function to generate QR code and instructions"""
    print("🚀 WebRTC Website QR Code Generator")
    print("=" * 50)
    
    # Get local IP
    local_ip = get_local_ip()
    port = 5000  # Default port from docker-compose.yml
    
    # Create website URL
    website_url = f"http://{local_ip}:{port}"
    
    print(f"🌐 Local IP Address: {local_ip}")
    print(f"🔌 Port: {port}")
    print(f"📱 Website URL: {website_url}")
    print()
    
    # Ask user to confirm IP
    if local_ip != "127.0.0.1":
        print("🔍 Detected IP address. If this is wrong, you can:")
        print("1. Check your IP manually with 'ipconfig' (Windows) or 'hostname -I' (Linux/Mac)")
        print("2. Edit the generated QR code manually")
        print("3. Run the script again")
        print()
    
    # Generate QR code
    qr_filename = "website_qr.png"
    generate_qr_code(website_url, qr_filename)
    
    # Create instructions file
    instructions_filename = "phone_instructions.txt"
    create_instructions_file(website_url, instructions_filename)
    
    print()
    print("🎯 Next Steps:")
    print(f"1. 📱 Scan the QR code ({qr_filename}) with your phone")
    print(f"2. 📖 Read instructions in {instructions_filename}")
    print(f"3. 🌐 Open {website_url} on your phone")
    print()
    
    # Try to open the QR code image
    try:
        if os.name == 'nt':  # Windows
            os.startfile(qr_filename)
        elif os.name == 'posix':  # macOS and Linux
            if os.system(f"open {qr_filename}") != 0:  # macOS
                os.system(f"xdg-open {qr_filename}")  # Linux
        print("✅ QR code image opened automatically")
    except Exception:
        print("ℹ️  QR code image saved - open it manually to scan")
    
    print()
    print("💡 Tip: Make sure your WebRTC app is running before scanning!")
    print("   Run: ./start.sh (Linux/Mac) or start.bat (Windows)")

if __name__ == "__main__":
    main()
