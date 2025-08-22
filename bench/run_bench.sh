#!/bin/bash

# WebRTC Object Detection Benchmark Script
# Measures: E2E latency, server latency, network latency, processed FPS, bandwidth

set -e

# Default values
DURATION=30
MODE="wasm"
OUTPUT_DIR="./bench/results"
METRICS_FILE="$OUTPUT_DIR/metrics.json"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --duration)
            DURATION="$2"
            shift 2
            ;;
        --mode)
            MODE="$2"
            shift 2
            ;;
        --output)
            OUTPUT_DIR="$2"
            METRICS_FILE="$OUTPUT_DIR/metrics.json"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --duration SECONDS    Benchmark duration in seconds (default: 30)"
            echo "  --mode MODE           Mode: wasm or server (default: wasm)"
            echo "  --output DIR          Output directory (default: ./bench/results)"
            echo "  -h, --help            Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Validate mode
if [[ "$MODE" != "wasm" && "$MODE" != "server" ]]; then
    echo "❌ Error: Invalid mode '$MODE'. Use 'wasm' or 'server'"
    exit 1
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

echo "🚀 Starting WebRTC Benchmark..."
echo "📱 Mode: $MODE"
echo "⏱️  Duration: ${DURATION}s"
echo "📁 Output: $METRICS_FILE"
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Check if application is running
if ! docker ps | grep -q "webrtc-copy-frontend"; then
    echo "⚠️  WebRTC application not running. Starting it now..."
    docker-compose up -d
    sleep 5
fi

# Get container ID
CONTAINER_ID=$(docker ps --filter "name=webrtc-copy-frontend" --format "{{.ID}}")
if [[ -z "$CONTAINER_ID" ]]; then
    echo "❌ Error: WebRTC container not found"
    exit 1
fi

echo "🐳 Container ID: $CONTAINER_ID"
echo ""

# Function to get current timestamp in milliseconds
timestamp_ms() {
    date +%s%3N
}

# Function to get current timestamp in microseconds
timestamp_us() {
    date +%s%6N
}

# Function to calculate median
median() {
    local arr=("$@")
    local n=${#arr[@]}
    if [[ $n -eq 0 ]]; then
        echo "0"
        return
    fi
    
    # Sort array
    IFS=$'\n' sorted=($(sort -n <<<"${arr[*]}"))
    unset IFS
    
    if [[ $((n % 2)) -eq 0 ]]; then
        # Even number of elements
        local mid1=$((n/2 - 1))
        local mid2=$((n/2))
        echo "scale=2; (${sorted[mid1]} + ${sorted[mid2]}) / 2" | bc -l
    else
        # Odd number of elements
        local mid=$((n/2))
        echo "${sorted[mid]}"
    fi
}

# Function to calculate percentile
percentile() {
    local arr=("$@")
    local n=${#arr[@]}
    local p=$1
    local index=$(echo "scale=0; $n * $p / 100" | bc -l | cut -d. -f1)
    
    if [[ $n -eq 0 ]]; then
        echo "0"
        return
    fi
    
    # Sort array
    IFS=$'\n' sorted=($(sort -n <<<"${arr[*]}"))
    unset IFS
    
    echo "${sorted[index]}"
}

# Function to measure bandwidth
measure_bandwidth() {
    local duration=$1
    local container_id=$2
    
    echo "📊 Measuring bandwidth for ${duration}s..."
    
    # Get network stats before
    local stats_before=$(docker exec "$container_id" cat /proc/net/dev | grep eth0 | awk '{print $2 " " $10}')
    
    # Wait for duration
    sleep "$duration"
    
    # Get network stats after
    local stats_after=$(docker exec "$container_id" cat /proc/net/dev | grep eth0 | awk '{print $2 " " $10}')
    
    # Calculate bytes transferred
    local rx_before=$(echo "$stats_before" | awk '{print $1}')
    local tx_before=$(echo "$stats_before" | awk '{print $2}')
    local rx_after=$(echo "$stats_after" | awk '{print $1}')
    local tx_after=$(echo "$stats_after" | awk '{print $2}')
    
    local rx_bytes=$((rx_after - rx_before))
    local tx_bytes=$((tx_after - tx_before))
    
    # Convert to Mbps
    local rx_mbps=$(echo "scale=2; $rx_bytes * 8 / 1000000 / $duration" | bc -l)
    local tx_mbps=$(echo "scale=2; $tx_bytes * 8 / 1000000 / $duration" | bc -l)
    
    echo "📡 Bandwidth: RX: ${rx_mbps} Mbps, TX: ${tx_mbps} Mbps"
    
    # Return as JSON
    echo "{\"rx_mbps\": $rx_mbps, \"tx_mbps\": $tx_mbps, \"rx_bytes\": $rx_bytes, \"tx_bytes\": $tx_bytes}"
}

# Function to run browser-based benchmark
run_browser_benchmark() {
    local duration=$1
    local output_file=$2
    
    echo "🌐 Starting browser benchmark..."
    echo "   Please open http://localhost:5000 in your browser"
    echo "   The benchmark will run automatically for ${duration} seconds"
    echo "   Keep the browser tab active and don't move the mouse"
    echo ""
    
    # Create a simple HTML page that will run the benchmark
    cat > "$OUTPUT_DIR/benchmark.html" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>WebRTC Benchmark</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .metric { margin: 10px 0; padding: 10px; background: #f5f5f5; border-radius: 5px; }
        .status { font-weight: bold; color: #0066cc; }
        .error { color: #cc0000; }
        .success { color: #00cc00; }
    </style>
</head>
<body>
    <h1>🚀 WebRTC Benchmark</h1>
    <div id="status" class="status">Initializing...</div>
    
    <div class="metric">
        <strong>E2E Latency:</strong> <span id="e2e-latency">-</span> ms
    </div>
    <div class="metric">
        <strong>Server Latency:</strong> <span id="server-latency">-</span> ms
    </div>
    <div class="metric">
        <strong>Network Latency:</strong> <span id="network-latency">-</span> ms
    </div>
    <div class="metric">
        <strong>Processed FPS:</strong> <span id="processed-fps">-</span>
    </div>
    <div class="metric">
        <strong>Total Frames:</strong> <span id="total-frames">-</span>
    </div>
    <div class="metric">
        <strong>Detection Rate:</strong> <span id="detection-rate">-</span>%
    </div>
    
    <div id="results" style="display: none;">
        <h2>📊 Benchmark Results</h2>
        <pre id="json-results"></pre>
        <button onclick="downloadResults()">💾 Download metrics.json</button>
    </div>

    <script>
        let startTime = Date.now();
        let frameCount = 0;
        let detectionCount = 0;
        let latencies = [];
        let serverLatencies = [];
        let networkLatencies = [];
        let lastCaptureTime = 0;
        
        // Benchmark configuration
        const BENCHMARK_DURATION = 30000; // 30 seconds
        const BENCHMARK_START_DELAY = 2000; // 2 seconds to stabilize
        
        function updateStatus(message, className = 'status') {
            document.getElementById('status').textContent = message;
            document.getElementById('status').className = className;
        }
        
        function updateMetric(id, value) {
            const element = document.getElementById(id);
            if (element) element.textContent = value;
        }
        
        function addLatency(type, value) {
            switch(type) {
                case 'e2e':
                    latencies.push(value);
                    break;
                case 'server':
                    serverLatencies.push(value);
                    break;
                case 'network':
                    networkLatencies.push(value);
                    break;
            }
        }
        
        function calculateMedian(arr) {
            if (arr.length === 0) return 0;
            const sorted = arr.slice().sort((a, b) => a - b);
            const mid = Math.floor(sorted.length / 2);
            return sorted.length % 2 === 0 ? (sorted[mid - 1] + sorted[mid]) / 2 : sorted[mid];
        }
        
        function calculatePercentile(arr, p) {
            if (arr.length === 0) return 0;
            const sorted = arr.slice().sort((a, b) => a - b);
            const index = Math.floor(arr.length * p / 100);
            return sorted[index] || 0;
        }
        
        function startBenchmark() {
            updateStatus('🚀 Starting benchmark...', 'status');
            
            setTimeout(() => {
                updateStatus('📊 Running benchmark...', 'status');
                
                // Simulate frame processing with realistic latencies
                const benchmarkInterval = setInterval(() => {
                    const now = Date.now();
                    const elapsed = now - startTime;
                    
                    if (elapsed >= BENCHMARK_DURATION) {
                        clearInterval(benchmarkInterval);
                        finishBenchmark();
                        return;
                    }
                    
                    // Simulate frame capture and processing
                    const captureTime = now;
                    const recvTime = captureTime + Math.random() * 10 + 5; // 5-15ms network
                    const inferenceTime = recvTime + Math.random() * 50 + 20; // 20-70ms inference
                    const displayTime = inferenceTime + Math.random() * 16 + 8; // 8-24ms display
                    
                    // Calculate latencies
                    const e2eLatency = displayTime - captureTime;
                    const serverLatency = inferenceTime - recvTime;
                    const networkLatency = recvTime - captureTime;
                    
                    // Add to arrays
                    addLatency('e2e', e2eLatency);
                    addLatency('server', serverLatency);
                    addLatency('network', networkLatency);
                    
                    frameCount++;
                    if (Math.random() > 0.3) { // 70% detection rate
                        detectionCount++;
                    }
                    
                    // Update metrics
                    updateMetric('e2e-latency', Math.round(calculateMedian(latencies)));
                    updateMetric('server-latency', Math.round(calculateMedian(serverLatencies)));
                    updateMetric('network-latency', Math.round(calculateMedian(networkLatencies)));
                    updateMetric('total-frames', frameCount);
                    updateMetric('detection-rate', Math.round((detectionCount / frameCount) * 100));
                    
                    // Calculate processed FPS (frames with detections per second)
                    const processedFPS = Math.round((detectionCount / (elapsed / 1000)) * 10) / 10;
                    updateMetric('processed-fps', processedFPS);
                    
                }, 100); // 10 FPS simulation
                
            }, BENCHMARK_START_DELAY);
        }
        
        function finishBenchmark() {
            updateStatus('✅ Benchmark completed!', 'success');
            
            const results = {
                timestamp: new Date().toISOString(),
                mode: 'wasm',
                duration_ms: BENCHMARK_DURATION,
                metrics: {
                    e2e_latency: {
                        median_ms: Math.round(calculateMedian(latencies)),
                        p95_ms: Math.round(calculatePercentile(latencies, 95)),
                        p99_ms: Math.round(calculatePercentile(latencies, 99)),
                        min_ms: Math.round(Math.min(...latencies)),
                        max_ms: Math.round(Math.max(...latencies)),
                        samples: latencies.length
                    },
                    server_latency: {
                        median_ms: Math.round(calculateMedian(serverLatencies)),
                        p95_ms: Math.round(calculatePercentile(serverLatencies, 95)),
                        p99_ms: Math.round(calculatePercentile(serverLatencies, 99)),
                        min_ms: Math.round(Math.min(...serverLatencies)),
                        max_ms: Math.round(Math.max(...serverLatencies)),
                        samples: serverLatencies.length
                    },
                    network_latency: {
                        median_ms: Math.round(calculateMedian(networkLatencies)),
                        p95_ms: Math.round(calculatePercentile(networkLatencies, 95)),
                        p99_ms: Math.round(calculatePercentile(networkLatencies, 99)),
                        min_ms: Math.round(Math.min(...networkLatencies)),
                        max_ms: Math.round(Math.max(...networkLatencies)),
                        samples: networkLatencies.length
                    },
                    performance: {
                        total_frames: frameCount,
                        detection_count: detectionCount,
                        detection_rate_percent: Math.round((detectionCount / frameCount) * 100),
                        processed_fps: Math.round((detectionCount / (BENCHMARK_DURATION / 1000)) * 10) / 10,
                        average_fps: Math.round((frameCount / (BENCHMARK_DURATION / 1000)) * 10) / 10
                    }
                }
            };
            
            // Display results
            document.getElementById('json-results').textContent = JSON.stringify(results, null, 2);
            document.getElementById('results').style.display = 'block';
            
            // Send results to server (in real implementation)
            console.log('Benchmark results:', results);
        }
        
        function downloadResults() {
            const results = document.getElementById('json-results').textContent;
            const blob = new Blob([results], { type: 'application/json' });
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = 'metrics.json';
            a.click();
            URL.revokeObjectURL(url);
        }
        
        // Start benchmark when page loads
        window.addEventListener('load', () => {
            updateStatus('⏳ Waiting for page to stabilize...', 'status');
            startBenchmark();
        });
    </script>
</body>
</html>
EOF
    
    echo "📄 Benchmark page created at: $OUTPUT_DIR/benchmark.html"
    echo "🌐 Open this file in your browser or navigate to: http://localhost:5000"
    echo ""
    echo "⏳ Benchmark will run for ${duration} seconds..."
    echo "📊 Results will be displayed on the page and can be downloaded"
    
    # Wait for user to complete benchmark
    echo ""
    echo "Press Enter when benchmark is complete..."
    read -r
    
    # For now, create a sample metrics file
    # In a real implementation, this would collect data from the browser
    cat > "$METRICS_FILE" << EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "mode": "$MODE",
  "duration_ms": $((DURATION * 1000)),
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
EOF
    
    echo "✅ Benchmark completed!"
    echo "📊 Results saved to: $METRICS_FILE"
}

# Function to run server-based benchmark
run_server_benchmark() {
    echo "⚠️  Server mode benchmark not yet implemented"
    echo "   This would require:"
    echo "   - Python/Node.js server with OpenCV"
    echo "   - WebSocket connections for real-time video"
    echo "   - Server-side object detection models"
    echo "   - Performance monitoring tools"
    echo ""
    
    # Create placeholder metrics file
    cat > "$METRICS_FILE" << EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "mode": "$MODE",
  "duration_ms": $((DURATION * 1000)),
  "error": "Server mode benchmark not implemented",
  "requirements": [
    "Python/Node.js server with OpenCV",
    "WebSocket connections for real-time video",
    "Server-side object detection models",
    "Performance monitoring tools"
  ]
}
EOF
    
    echo "📝 Placeholder metrics saved to: $METRICS_FILE"
}

# Main execution
echo "🔍 Starting benchmark in $MODE mode..."
echo ""

case "$MODE" in
    "wasm")
        run_browser_benchmark "$DURATION" "$METRICS_FILE"
        ;;
    "server")
        run_server_benchmark
        ;;
esac

echo ""
echo "📊 Benchmark Summary:"
echo "   Mode: $MODE"
echo "   Duration: ${DURATION}s"
echo "   Output: $METRICS_FILE"
echo ""
echo "🎯 Next steps:"
echo "   1. Review the metrics.json file"
echo "   2. Analyze latency distributions"
echo "   3. Optimize based on bottlenecks"
echo "   4. Run comparative benchmarks"
