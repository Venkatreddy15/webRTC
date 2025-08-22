#!/usr/bin/env python3
"""
Manual IP QR Code Generator for WebRTC Website
Allows manual IP input for cases where automatic detection fails
"""

import qrcode
import os

def get_manual_ip():
    """Get IP address from user input"""
    print("🔍 Manual IP Address Input")
    print("=" * 30)
    print()
    
    # Show common IP patterns
    print("Common local IP patterns:")
    print("• 192.168.1.xxx (Most common)")
    print("• 192.168.0.xxx")
    print("• 10.0.0.xxx")
    print("• 172.16.xxx.xxx")
    print()
    
    # Get IP from user
    while True:
        ip_input = input("Enter your computer's IP address: ").strip()
        
        # Basic IP validation
        if ip_input and '.' in ip_input and len(ip_input.split('.')) == 4:
            try:
                # Check if it's a valid IP format
                parts = ip_input.split('.')
                if all(0 <= int(part) <= 255 for part in parts):
                    return ip_input
                else:
                    print("❌ Invalid IP address. Each part must be 0-255.")
            except ValueError:
                print("❌ Invalid IP address format.")
        else:
            print("❌ Please enter a valid IP address (e.g., 192.168.1.100)")

def generate_qr_code(url, filename="website_qr_manual.png"):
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

def create_instructions_file(url, filename="phone_instructions_manual.txt"):
    """Create a text file with instructions for phone users"""
    instructions = f"""📱 Phone Join Instructions for WebRTC App

🌐 Website URL: {url}

📋 Steps to Join:
1. Make sure your phone is on the same WiFi as this computer
2. Open your phone's camera app
3. Point camera at the QR code (website_qr_manual.png)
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
    """Main function to generate QR code with manual IP input"""
    print("🚀 Manual IP WebRTC QR Code Generator")
    print("=" * 50)
    print()
    
    # Get IP from user
    local_ip = get_manual_ip()
    port = 5000  # Default port from docker-compose.yml
    
    # Create website URL
    website_url = f"http://{local_ip}:{port}"
    
    print()
    print(f"🌐 IP Address: {local_ip}")
    print(f"🔌 Port: {port}")
    print(f"📱 Website URL: {website_url}")
    print()
    
    # Confirm with user
    confirm = input("Is this correct? (y/n): ").strip().lower()
    if confirm not in ['y', 'yes']:
        print("❌ Cancelled. Run the script again to try a different IP.")
        return
    
    # Generate QR code
    qr_filename = "website_qr_manual.png"
    generate_qr_code(website_url, qr_filename)
    
    # Create instructions file
    instructions_filename = "phone_instructions_manual.txt"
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
