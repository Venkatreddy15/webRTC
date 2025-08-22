#!/bin/bash

# Default mode if not specified
MODE=${MODE:-wasm}

echo "🚀 Starting WebRTC Object Detection..."
echo "📱 Mode: $MODE"
echo ""

case "$MODE" in
  "wasm"|"WASM")
    echo "🌐 Starting in WASM (Browser) mode..."
    echo "   - Uses TensorFlow.js WASM backend"
    echo "   - Runs entirely in the browser"
    echo "   - No server-side processing"
    echo ""
    
    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
      echo "❌ Error: Docker is not running. Please start Docker first."
      exit 1
    fi
    
    # Start the WASM frontend
    echo "🐳 Starting Docker container..."
    docker-compose up --build -d
    
    if [ $? -eq 0 ]; then
      echo "✅ WASM mode started successfully!"
      echo "🌐 Access your application at: http://localhost:5000"
      echo "📱 For mobile access, use your computer's LAN IP: http://[YOUR_IP]:5000"
      echo ""
      echo "📊 Container status:"
      docker ps --filter "name=webrtc-copy-frontend"
    else
      echo "❌ Failed to start WASM mode"
      exit 1
    fi
    ;;
    
  "server"|"SERVER")
    echo "🖥️  Starting in Server mode..."
    echo "   - Uses server-side processing"
    echo "   - Requires additional server setup"
    echo "   - Better performance for heavy workloads"
    echo ""
    
    echo "⚠️  Server mode is not yet implemented in this version."
    echo "   Please use MODE=wasm for now."
    echo ""
    echo "💡 To implement server mode, you would need:"
    echo "   - Python/Node.js server with OpenCV"
    echo "   - WebSocket connections for real-time video"
    echo "   - Server-side object detection models"
    exit 1
    ;;
    
  *)
    echo "❌ Invalid mode: $MODE"
    echo ""
    echo "📋 Available modes:"
    echo "   MODE=wasm    - Browser-based WASM mode (default)"
    echo "   MODE=server  - Server-side processing mode (not implemented)"
    echo ""
    echo "💡 Usage examples:"
    echo "   ./start.sh              # Start with default WASM mode"
    echo "   MODE=wasm ./start.sh    # Explicitly start WASM mode"
    echo "   MODE=server ./start.sh  # Start server mode (not implemented)"
    exit 1
    ;;
esac

echo ""
echo "🔧 To change modes, set the MODE environment variable:"
echo "   export MODE=wasm    # For WASM mode"
echo "   export MODE=server  # For server mode (when implemented)"
echo ""
echo "🛑 To stop the application:"
echo "   docker-compose down"
