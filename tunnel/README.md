# 🌐 Tunnel Solutions for WebRTC

This directory contains solutions for exposing your localhost WebRTC application to phones when WiFi NAT blocks direct connections.

## 🚀 Quick Start

### Option 1: Use Master Script (Recommended)
```bash
# Linux/Mac
./tunnel/start_tunnel.sh

# Windows
tunnel\start_tunnel.bat
```

### Option 2: Direct Service Usage
```bash
# Ngrok
./tunnel/start_ngrok.sh          # Linux/Mac
tunnel\start_ngrok.bat          # Windows

# Localtunnel
./tunnel/start_localtunnel.sh    # Linux/Mac
tunnel\start_localtunnel.bat    # Windows
```

## 📱 Phone Access Workflow

1. **Start WebRTC App**: `./start.sh` or `start.bat`
2. **Start Tunnel**: Choose your preferred service
3. **Copy Public URL**: Share with your phone
4. **Access from Phone**: No WiFi restrictions!

## 🔧 Service Comparison

| Feature | Ngrok | Localtunnel |
|---------|-------|-------------|
| **Setup** | Account + Token | No account needed |
| **Authentication** | Required | None |
| **Free Tier** | Limited | Unlimited |
| **Stability** | High | Variable |
| **Custom URLs** | ✅ | ✅ |
| **HTTPS** | ✅ | ✅ |
| **Support** | Official | Community |

## 🌟 Ngrok (Professional Choice)

### Pros
- ✅ **Stable & Reliable** - Enterprise-grade service
- ✅ **Custom Subdomains** - Memorable URLs
- ✅ **Official Support** - Professional backing
- ✅ **Advanced Features** - Request inspection, replay

### Cons
- ❌ **Account Required** - Must sign up
- ❌ **Free Tier Limits** - 4 tunnels, 40 connections/min
- ❌ **Authentication** - Token setup needed

### Setup
```bash
# Linux/Mac
./tunnel/ngrok_setup.sh

# Windows
tunnel\ngrok_setup.bat
```

### Usage
```bash
# Start tunnel
./tunnel/start_ngrok.sh

# Custom subdomain
ngrok http 5000 --subdomain my-webrtc-app
```

## 🚀 Localtunnel (Developer Choice)

### Pros
- ✅ **No Account** - Works immediately
- ✅ **Unlimited** - No usage restrictions
- ✅ **Simple Setup** - Just install and run
- ✅ **Open Source** - Free forever

### Cons
- ⚠️ **Variable Stability** - Community-maintained
- ⚠️ **Limited Support** - Community help only
- ⚠️ **Random URLs** - Unless custom subdomain

### Setup
```bash
# Linux/Mac
./tunnel/localtunnel_setup.sh

# Windows
tunnel\localtunnel_setup.bat
```

### Usage
```bash
# Start tunnel
./tunnel/start_localtunnel.sh

# Custom subdomain
lt --port 5000 --subdomain webrtc-app
```

## 🛠️ Troubleshooting

### Common Issues

#### Port Already in Use
```bash
# Kill existing processes
pkill ngrok                    # Linux/Mac
taskkill /f /im ngrok.exe     # Windows

pkill -f "lt --port"          # Linux/Mac
taskkill /f /im node.exe      # Windows
```

#### Connection Refused
- Ensure WebRTC app is running on port 5000
- Check firewall settings
- Verify Docker container is active

#### Authentication Failed (Ngrok)
```bash
# Check config
ngrok config check

# Re-authenticate
ngrok config add-authtoken YOUR_TOKEN_HERE
```

#### Subdomain Taken
```bash
# Try different subdomain
ngrok http 5000 --subdomain my-webrtc-app-123
lt --port 5000 --subdomain webrtc-app-2024
```

### Service-Specific Issues

#### Ngrok
- **Rate Limited**: Upgrade to paid plan
- **Token Expired**: Re-authenticate with new token
- **Subdomain Conflict**: Use random or different name

#### Localtunnel
- **Connection Drops**: Restart tunnel
- **Slow Performance**: Try different region
- **Subdomain Unavailable**: Use random subdomain

## 🔒 Security Considerations

### Public Access
- **URLs are public** - Anyone with link can access
- **No built-in auth** - Implement app-level security
- **HTTPS provided** - Secure connections

### Recommendations
1. **Development Only** - Don't use for production
2. **App Security** - Implement authentication if needed
3. **Rate Limiting** - Consider app-level restrictions
4. **Monitoring** - Watch for unusual traffic

## 📊 Performance Tips

### Ngrok
- Use custom subdomains for consistency
- Monitor free tier usage
- Consider paid plans for production

### Localtunnel
- Restart tunnel if performance degrades
- Use custom subdomains when possible
- Monitor connection stability

## 🎯 Use Cases

### Development & Testing
- ✅ **Phone Testing** - Test on real devices
- ✅ **Client Demos** - Show progress remotely
- ✅ **Team Collaboration** - Share work-in-progress
- ✅ **Cross-Device Testing** - Test on various phones

### Production Considerations
- ⚠️ **Limited Use** - Not recommended for production
- ⚠️ **Security** - Public access concerns
- ⚠️ **Reliability** - Service dependencies
- ⚠️ **Scaling** - Not designed for high traffic

## 🚀 Advanced Usage

### Multiple Tunnels
```bash
# Run multiple services simultaneously
ngrok http 5000 --subdomain webrtc-main &
lt --port 5001 --subdomain webrtc-backup &
```

### Custom Configuration
```bash
# Ngrok config file
ngrok config edit

# Localtunnel options
lt --port 5000 --subdomain webrtc-app --local-host 127.0.0.1
```

### Integration with Scripts
```bash
# Start tunnel after app
./start.sh && ./tunnel/start_tunnel.sh

# Auto-restart on failure
while true; do ./tunnel/start_localtunnel.sh; sleep 5; done
```

## 📚 Additional Resources

### Ngrok
- [Official Documentation](https://ngrok.com/docs)
- [Free Account Signup](https://ngrok.com/signup)
- [Pricing Plans](https://ngrok.com/pricing)

### Localtunnel
- [GitHub Repository](https://github.com/localtunnel/localtunnel)
- [NPM Package](https://www.npmjs.com/package/localtunnel)
- [Community Support](https://github.com/localtunnel/localtunnel/issues)

### WebRTC
- [WebRTC Documentation](https://webrtc.org/)
- [Browser Compatibility](https://caniuse.com/webrtc)
- [Security Guidelines](https://webrtc.org/security/)

## 🤝 Contributing

Found an issue or have a suggestion?
1. Check existing issues
2. Create detailed bug report
3. Test on multiple platforms
4. Submit pull request

## 📄 License

This tunnel setup is part of the WebRTC Object Detection project.
Use responsibly and respect service terms of use.
