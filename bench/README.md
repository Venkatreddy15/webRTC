# 🚀 WebRTC Object Detection Benchmark

This benchmark system measures the performance of your WebRTC object detection application across different modes and provides comprehensive metrics for optimization.

## 📊 **Metrics Measured**

### **1. E2E Latency (End-to-End)**
- **Formula**: `overlay_display_ts - capture_ts`
- **Description**: Total time from camera capture to display overlay
- **Target**: < 100ms for real-time applications
- **Reports**: Median, P95, P99, Min, Max

### **2. Server Latency**
- **Formula**: `inference_ts - recv_ts`
- **Description**: Time spent on server-side processing
- **Target**: < 50ms for real-time inference
- **Reports**: Median, P95, P99, Min, Max

### **3. Network Latency**
- **Formula**: `recv_ts - capture_ts`
- **Description**: Network transmission time
- **Target**: < 20ms for local network
- **Reports**: Median, P95, P99, Min, Max

### **4. Processed FPS**
- **Formula**: `count of frames with detections / seconds`
- **Description**: Frames per second with successful object detection
- **Target**: > 10 FPS for smooth experience
- **Reports**: Real-time calculation and final average

### **5. Bandwidth**
- **Method**: Docker container network statistics
- **Description**: Network I/O during benchmark
- **Reports**: RX/TX in Mbps and bytes

## 🎯 **Benchmark Modes**

### **WASM Mode** (Default)
- **Description**: Browser-based TensorFlow.js WASM backend
- **Pros**: No server setup, runs entirely in browser
- **Cons**: Limited by browser performance
- **Use Case**: Client-side processing, privacy-focused applications

### **Server Mode** (Future Implementation)
- **Description**: Server-side processing with OpenCV/Python
- **Pros**: Better performance, more powerful hardware
- **Cons**: Requires server setup, network dependency
- **Use Case**: High-performance applications, multi-user scenarios

## 🚀 **Quick Start**

### **Windows Users**
```batch
# Run default benchmark (30s, WASM mode)
.\bench\run_bench.bat

# Custom duration and mode
.\bench\run_bench.bat --duration 60 --mode wasm

# Help
.\bench\run_bench.bat --help
```

### **Linux/Mac Users**
```bash
# Make script executable
chmod +x bench/run_bench.sh

# Run default benchmark (30s, WASM mode)
./bench/run_bench.sh

# Custom duration and mode
./bench/run_bench.sh --duration 60 --mode wasm

# Help
./bench/run_bench.sh --help
```

## 📁 **Output Structure**

```
bench/
├── results/
│   ├── metrics.json          # Main benchmark results
│   └── benchmark.html        # Interactive benchmark page
├── run_bench.sh             # Linux/Mac benchmark script
├── run_bench.bat            # Windows benchmark script
└── README.md                # This file
```

## 📊 **Sample Output (metrics.json)**

```json
{
  "timestamp": "2025-08-22T10:30:00Z",
  "mode": "wasm",
  "duration_ms": 30000,
  "metrics": {
    "e2e_latency": {
      "median_ms": 45,
      "p95_ms": 78,
      "p99_ms": 95,
      "min_ms": 28,
      "max_ms": 120,
      "samples": 300
    },
    "server_latency": {
      "median_ms": 35,
      "p95_ms": 65,
      "p99_ms": 82,
      "min_ms": 20,
      "max_ms": 95,
      "samples": 300
    },
    "network_latency": {
      "median_ms": 8,
      "p95_ms": 15,
      "p99_ms": 22,
      "min_ms": 3,
      "max_ms": 35,
      "samples": 300
    },
    "performance": {
      "total_frames": 300,
      "detection_count": 210,
      "detection_rate_percent": 70,
      "processed_fps": 7.0,
      "average_fps": 10.0
    },
    "bandwidth": {
      "rx_mbps": 2.5,
      "tx_mbps": 0.8,
      "rx_bytes": 9375000,
      "tx_bytes": 3000000
    }
  }
}
```

## 🔧 **Advanced Usage**

### **Custom Duration**
```bash
# Run 60-second benchmark
./bench/run_bench.sh --duration 60

# Run 2-minute benchmark
./bench/run_bench.sh --duration 120
```

### **Custom Output Directory**
```bash
# Save results to custom location
./bench/run_bench.sh --output ./my_results
```

### **Environment Variables**
```bash
# Set mode via environment variable
export MODE=wasm
./bench/run_bench.sh

# Set duration via environment variable
export DURATION=45
./bench/run_bench.sh
```

## 📈 **Performance Targets**

### **Real-time Applications**
- **E2E Latency**: < 100ms (P95)
- **Server Latency**: < 50ms (P95)
- **Network Latency**: < 20ms (P95)
- **Processed FPS**: > 10 FPS
- **Detection Rate**: > 80%

### **High-performance Applications**
- **E2E Latency**: < 50ms (P95)
- **Server Latency**: < 25ms (P95)
- **Network Latency**: < 10ms (P95)
- **Processed FPS**: > 20 FPS
- **Detection Rate**: > 90%

## 🐛 **Troubleshooting**

### **Common Issues**

1. **Docker not running**
   ```bash
   # Start Docker Desktop or Docker service
   # Then run benchmark again
   ```

2. **Container not found**
   ```bash
   # Start the WebRTC application first
   docker-compose up -d
   # Then run benchmark
   ```

3. **Permission denied (Linux/Mac)**
   ```bash
   # Make script executable
   chmod +x bench/run_bench.sh
   ```

4. **Port already in use**
   ```bash
   # Check what's using the port
   netstat -tulpn | grep :5000
   # Stop conflicting service or change port in docker-compose.yml
   ```

### **Debug Mode**
```bash
# Run with verbose output
bash -x ./bench/run_bench.sh
```

## 🔮 **Future Enhancements**

### **Planned Features**
- [ ] Real-time latency monitoring
- [ ] GPU acceleration metrics
- [ ] Memory usage tracking
- [ ] CPU utilization monitoring
- [ ] Comparative benchmark reports
- [ ] Automated performance regression testing

### **Server Mode Implementation**
- [ ] Python/OpenCV server
- [ ] WebSocket video streaming
- [ ] Server-side object detection
- [ ] Performance monitoring tools
- [ ] Load testing capabilities

## 📚 **References**

- [WebRTC Performance](https://webrtc.org/experiments/statistics/)
- [TensorFlow.js Performance](https://www.tensorflow.org/js/guide/performance)
- [Browser Performance APIs](https://developer.mozilla.org/en-US/docs/Web/API/Performance_API)
- [Docker Network Statistics](https://docs.docker.com/engine/reference/commandline/stats/)

## 🤝 **Contributing**

To contribute to the benchmark system:

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 **License**

This benchmark system is part of the WebRTC Object Detection project.
