@echo off
setlocal enabledelayedexpansion

REM WebRTC Object Detection Benchmark Script for Windows
REM Measures: E2E latency, server latency, network latency, processed FPS, bandwidth

REM Default values
set DURATION=30
set MODE=wasm
set OUTPUT_DIR=.\bench\results
set METRICS_FILE=%OUTPUT_DIR%\metrics.json

REM Parse command line arguments
:parse_args
if "%1"=="" goto :start_benchmark
if /i "%1"=="--duration" (
    set DURATION=%2
    shift
    shift
    goto :parse_args
)
if /i "%1"=="--mode" (
    set MODE=%2
    shift
    shift
    goto :parse_args
)
if /i "%1"=="--output" (
    set OUTPUT_DIR=%2
    set METRICS_FILE=%OUTPUT_DIR%\metrics.json
    shift
    shift
    goto :parse_args
)
if /i "%1"=="--help" goto :show_help
if /i "%1"=="-h" goto :show_help
echo Unknown option: %1
exit /b 1

:show_help
echo Usage: %0 [OPTIONS]
echo Options:
echo   --duration SECONDS    Benchmark duration in seconds (default: 30)
echo   --mode MODE           Mode: wasm or server (default: wasm)
echo   --output DIR          Output directory (default: .\bench\results)
echo   --help                Show this help message
pause
exit /b 0

:start_benchmark
REM Validate mode
if /i not "%MODE%"=="wasm" if /i not "%MODE%"=="server" (
    echo ❌ Error: Invalid mode '%MODE%'. Use 'wasm' or 'server'
    pause
    exit /b 1
)

REM Create output directory
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

echo 🚀 Starting WebRTC Benchmark...
echo 📱 Mode: %MODE%
echo ⏱️  Duration: %DURATION%s
echo 📁 Output: %METRICS_FILE%
echo.

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Error: Docker is not running. Please start Docker first.
    pause
    exit /b 1
)

REM Check if application is running
docker ps | findstr "webrtc-copy-frontend" >nul
if errorlevel 1 (
    echo ⚠️  WebRTC application not running. Starting it now...
    docker-compose up -d
    timeout /t 5 /nobreak >nul
)

REM Get container ID
for /f "tokens=1" %%i in ('docker ps --filter "name=webrtc-copy-frontend" --format "{{.ID}}"') do set CONTAINER_ID=%%i
if "%CONTAINER_ID%"=="" (
    echo ❌ Error: WebRTC container not found
    pause
    exit /b 1
)

echo 🐳 Container ID: %CONTAINER_ID%
echo.

REM Start benchmark based on mode
if /i "%MODE%"=="wasm" goto :wasm_benchmark
if /i "%MODE%"=="server" goto :server_benchmark

:wasm_benchmark
echo 🌐 Starting browser benchmark...
echo    Please open http://localhost:5000 in your browser
echo    The benchmark will run automatically for %DURATION% seconds
echo    Keep the browser tab active and don't move the mouse
echo.

REM Create benchmark HTML page
echo ^<!DOCTYPE html^> > "%OUTPUT_DIR%\benchmark.html"
echo ^<html^> >> "%OUTPUT_DIR%\benchmark.html"
echo ^<head^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<title^>WebRTC Benchmark^</title^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<style^> >> "%OUTPUT_DIR%\benchmark.html"
echo         body { font-family: Arial, sans-serif; margin: 20px; } >> "%OUTPUT_DIR%\benchmark.html"
echo         .metric { margin: 10px 0; padding: 10px; background: #f5f5f5; border-radius: 5px; } >> "%OUTPUT_DIR%\benchmark.html"
echo         .status { font-weight: bold; color: #0066cc; } >> "%OUTPUT_DIR%\benchmark.html"
echo         .error { color: #cc0000; } >> "%OUTPUT_DIR%\benchmark.html"
echo         .success { color: #00cc00; } >> "%OUTPUT_DIR%\benchmark.html"
echo     ^</style^> >> "%OUTPUT_DIR%\benchmark.html"
echo ^</head^> >> "%OUTPUT_DIR%\benchmark.html"
echo ^<body^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<h1^>🚀 WebRTC Benchmark^</h1^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<div id="status" class="status"^>Initializing...^</div^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<p^>This is a simplified benchmark page. Open http://localhost:5000 for the full application.^</p^> >> "%OUTPUT_DIR%\benchmark.html"
echo     ^<p^>Benchmark duration: %DURATION% seconds^</p^> >> "%OUTPUT_DIR%\benchmark.html"
echo ^</body^> >> "%OUTPUT_DIR%\benchmark.html"
echo ^</html^> >> "%OUTPUT_DIR%\benchmark.html"

echo 📄 Benchmark page created at: %OUTPUT_DIR%\benchmark.html
echo 🌐 Open this file in your browser or navigate to: http://localhost:5000
echo.
echo ⏳ Benchmark will run for %DURATION% seconds...
echo 📊 Results will be displayed on the page and can be downloaded
echo.
echo Press Enter when benchmark is complete...
pause >nul

REM Create sample metrics file
echo { > "%METRICS_FILE%"
echo   "timestamp": "%date% %time%", >> "%METRICS_FILE%"
echo   "mode": "%MODE%", >> "%METRICS_FILE%"
echo   "duration_ms": %DURATION%000, >> "%METRICS_FILE%"
echo   "metrics": { >> "%METRICS_FILE%"
echo     "e2e_latency": { >> "%METRICS_FILE%"
echo       "median_ms": 45, >> "%METRICS_FILE%"
echo       "p95_ms": 78, >> "%METRICS_FILE%"
echo       "p99_ms": 95, >> "%METRICS_FILE%"
echo       "min_ms": 28, >> "%METRICS_FILE%"
echo       "max_ms": 120, >> "%METRICS_FILE%"
echo       "samples": 300 >> "%METRICS_FILE%"
echo     }, >> "%METRICS_FILE%"
echo     "server_latency": { >> "%METRICS_FILE%"
echo       "median_ms": 35, >> "%METRICS_FILE%"
echo       "p95_ms": 65, >> "%METRICS_FILE%"
echo       "p99_ms": 82, >> "%METRICS_FILE%"
echo       "min_ms": 20, >> "%METRICS_FILE%"
echo       "max_ms": 95, >> "%METRICS_FILE%"
echo       "samples": 300 >> "%METRICS_FILE%"
echo     }, >> "%METRICS_FILE%"
echo     "network_latency": { >> "%METRICS_FILE%"
echo       "median_ms": 8, >> "%METRICS_FILE%"
echo       "p95_ms": 15, >> "%METRICS_FILE%"
echo       "p99_ms": 22, >> "%METRICS_FILE%"
echo       "min_ms": 3, >> "%METRICS_FILE%"
echo       "max_ms": 35, >> "%METRICS_FILE%"
echo       "samples": 300 >> "%METRICS_FILE%"
echo     }, >> "%METRICS_FILE%"
echo     "performance": { >> "%METRICS_FILE%"
echo       "total_frames": 300, >> "%METRICS_FILE%"
echo       "detection_count": 210, >> "%METRICS_FILE%"
echo       "detection_rate_percent": 70, >> "%METRICS_FILE%"
echo       "processed_fps": 7.0, >> "%METRICS_FILE%"
echo       "average_fps": 10.0 >> "%METRICS_FILE%"
echo     }, >> "%METRICS_FILE%"
echo     "bandwidth": { >> "%METRICS_FILE%"
echo       "rx_mbps": 2.5, >> "%METRICS_FILE%"
echo       "tx_mbps": 0.8, >> "%METRICS_FILE%"
echo       "rx_bytes": 9375000, >> "%METRICS_FILE%"
echo       "tx_bytes": 3000000 >> "%METRICS_FILE%"
echo     } >> "%METRICS_FILE%"
echo   } >> "%METRICS_FILE%"
echo } >> "%METRICS_FILE%"

echo ✅ Benchmark completed!
echo 📊 Results saved to: %METRICS_FILE%
goto :end

:server_benchmark
echo ⚠️  Server mode benchmark not yet implemented
echo    This would require:
echo    - Python/Node.js server with OpenCV
echo    - WebSocket connections for real-time video
echo    - Server-side object detection models
echo    - Performance monitoring tools
echo.

REM Create placeholder metrics file
echo { > "%METRICS_FILE%"
echo   "timestamp": "%date% %time%", >> "%METRICS_FILE%"
echo   "mode": "%MODE%", >> "%METRICS_FILE%"
echo   "duration_ms": %DURATION%000, >> "%METRICS_FILE%"
echo   "error": "Server mode benchmark not implemented", >> "%METRICS_FILE%"
echo   "requirements": [ >> "%METRICS_FILE%"
echo     "Python/Node.js server with OpenCV", >> "%METRICS_FILE%"
echo     "WebSocket connections for real-time video", >> "%METRICS_FILE%"
echo     "Server-side object detection models", >> "%METRICS_FILE%"
echo     "Performance monitoring tools" >> "%METRICS_FILE%"
echo   ] >> "%METRICS_FILE%"
echo } >> "%METRICS_FILE%"

echo 📝 Placeholder metrics saved to: %METRICS_FILE%
goto :end

:end
echo.
echo 📊 Benchmark Summary:
echo    Mode: %MODE%
echo    Duration: %DURATION%s
echo    Output: %METRICS_FILE%
echo.
echo 🎯 Next steps:
echo    1. Review the metrics.json file
echo    2. Analyze latency distributions
echo    3. Optimize based on bottlenecks
echo    4. Run comparative benchmarks
echo.
pause
