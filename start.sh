#!/bin/bash
################################################################################
# Portable AI USB - Linux/macOS Launcher
# llama.cpp + Local Web Interface
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Portable AI USB - Launcher${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Detect platform
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

echo -e "${GREEN}Platform detected:${NC} $PLATFORM"
echo -e "${GREEN}Architecture:${NC} $ARCH"
echo ""

# Detect GPU
GPU_TYPE="cpu"
GPU_LAYERS=0
HAS_GPU=false

if command -v nvidia-smi &> /dev/null; then
    GPU_TYPE="cuda"
    HAS_GPU=true
    # Get VRAM from nvidia-smi
    VRAM_MB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -1 2>/dev/null || echo "0")
    if [ "$VRAM_MB" -gt 8000 ]; then
        GPU_LAYERS=35
    elif [ "$VRAM_MB" -gt 4000 ]; then
        GPU_LAYERS=25
    else
        GPU_LAYERS=15
    fi
    echo -e "${GREEN}GPU detected:${NC} NVIDIA CUDA (${VRAM_MB}MB VRAM, using ${GPU_LAYERS} layers)"
elif [ "$PLATFORM" = "darwin" ]; then
    GPU_TYPE="metal"
    HAS_GPU=true
    # Check for Apple Silicon
    if [ "$ARCH" = "arm64" ]; then
        GPU_LAYERS=35
        echo -e "${GREEN}GPU detected:${NC} Apple Metal (ARM64)"
    else
        GPU_LAYERS=0
        echo -e "${YELLOW}GPU detected:${NC} Apple Metal (x86_64, limited support)"
    fi
elif command -v rocm-smi &> /dev/null; then
    GPU_TYPE="rocm"
    HAS_GPU=true
    GPU_LAYERS=25
    echo -e "${GREEN}GPU detected:${NC} AMD ROCm"
else
    echo -e "${YELLOW}No GPU detected, using CPU only${NC}"
fi
echo ""

# Check for models
MODELS_DIR="$SCRIPT_DIR/llamacpp/models"
if [ ! -d "$MODELS_DIR" ]; then
    echo -e "${RED}Error: Models directory not found at $MODELS_DIR${NC}"
    echo -e "${YELLOW}Please run install.sh first to download models${NC}"
    exit 1
fi

# Find GGUF models
MODELS=($(find "$MODELS_DIR" -name "*.gguf" 2>/dev/null || true))

if [ ${#MODELS[@]} -eq 0 ]; then
    echo -e "${RED}Error: No GGUF models found in $MODELS_DIR${NC}"
    echo -e "${YELLOW}Please run install.sh first to download models${NC}"
    exit 1
fi

# Select first available model
DEFAULT_MODEL="${MODELS[0]}"
echo -e "${GREEN}Found ${#MODELS[@]} model(s)${NC}"
echo -e "${GREEN}Using model:${NC} $(basename "$DEFAULT_MODEL")"
echo ""

# Calculate threads
if [ "$PLATFORM" = "darwin" ]; then
    THREADS=$(sysctl -n hw.ncpu)
else
    THREADS=$(nproc)
fi

echo -e "${GREEN}Using threads:${NC} $THREADS"
echo ""

# Configuration
PORT=${PORT:-7777}
CTX_SIZE=${CTX_SIZE:-4096}
BATCH_SIZE=${BATCH_SIZE:-512}

# Create logs directory
mkdir -p "$SCRIPT_DIR/llamacpp/logs"
mkdir -p "$SCRIPT_DIR/interface/data"

# Clean up function
cleanup() {
    echo ""
    echo -e "${YELLOW}Shutting down Portable AI USB...${NC}"

    # Kill llama-server
    if [ ! -z "$LLAMA_PID" ]; then
        kill $LLAMA_PID 2>/dev/null || true
        echo -e "${GREEN}llama-server stopped${NC}"
    fi

    # Kill web interface
    if [ ! -z "$WEB_PID" ]; then
        kill $WEB_PID 2>/dev/null || true
        echo -e "${GREEN}Web interface stopped${NC}"
    fi

    echo -e "${GREEN}Goodbye!${NC}"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Determine binary path
LLAMA_BIN=""
if [ "$PLATFORM" = "darwin" ]; then
    LLAMA_BIN="$SCRIPT_DIR/llamacpp/bin/macos/llama-server"
else
    LLAMA_BIN="$SCRIPT_DIR/llamacpp/bin/linux/llama-server"
fi

# Check if binary exists
if [ ! -f "$LLAMA_BIN" ]; then
    echo -e "${RED}Error: llama-server binary not found at $LLAMA_BIN${NC}"
    echo -e "${YELLOW}Please run install.sh to download the required binaries${NC}"
    exit 1
fi

# Make binary executable
chmod +x "$LLAMA_BIN" 2>/dev/null || true

# Build llama-server command
LLAMA_CMD="$LLAMA_BIN"
LLAMA_CMD="$LLAMA_CMD --model \"$DEFAULT_MODEL\""
LLAMA_CMD="$LLAMA_CMD --ctx-size $CTX_SIZE"
LLAMA_CMD="$LLAMA_CMD --threads $THREADS"
LLAMA_CMD="$LLAMA_CMD --batch-size $BATCH_SIZE"
LLAMA_CMD="$LLAMA_CMD --port 8081"
LLAMA_CMD="$LLAMA_CMD --host 127.0.0.1"
LLAMA_CMD="$LLAMA_CMD --log-format text"

if [ "$HAS_GPU" = true ]; then
    LLAMA_CMD="$LLAMA_CMD --n-gpu-layers $GPU_LAYERS"
fi

# Start llama-server
echo -e "${BLUE}Starting llama-server...${NC}"
eval $LLAMA_CMD > "$SCRIPT_DIR/llamacpp/logs/llamacpp.log" 2>&1 &
LLAMA_PID=$!

# Wait for llama-server to be ready
echo -e "${YELLOW}Waiting for llama-server to start...${NC}"
sleep 5

# Check if llama-server is running
if ! kill -0 $LLAMA_PID 2>/dev/null; then
    echo -e "${RED}Error: llama-server failed to start${NC}"
    echo -e "${YELLOW}Check log file: $SCRIPT_DIR/llamacpp/logs/llamacpp.log${NC}"
    cat "$SCRIPT_DIR/llamacpp/logs/llamacpp.log"
    exit 1
fi

echo -e "${GREEN}llama-server started (PID: $LLAMA_PID)${NC}"
echo ""

# Check for Node.js
if ! command -v node &> /dev/null; then
    echo -e "${RED}Error: Node.js not found${NC}"
    echo -e "${YELLOW}Please install Node.js or use the portable version${NC}"
    cleanup
    exit 1
fi

# Start web interface
echo -e "${BLUE}Starting web interface...${NC}"
cd "$SCRIPT_DIR/interface"

# Check if backend server exists
if [ -f "backend/server.js" ]; then
    node backend/server.js > "$SCRIPT_DIR/llamacpp/logs/web-interface.log" 2>&1 &
    WEB_PID=$!
elif [ -f "server.js" ]; then
    node server.js > "$SCRIPT_DIR/llamacpp/logs/web-interface.log" 2>&1 &
    WEB_PID=$!
else
    echo -e "${RED}Error: Web interface server not found${NC}"
    cleanup
    exit 1
fi

sleep 2

# Check if web interface is running
if ! kill -0 $WEB_PID 2>/dev/null; then
    echo -e "${RED}Error: Web interface failed to start${NC}"
    echo -e "${YELLOW}Check log file: $SCRIPT_DIR/llamacpp/logs/web-interface.log${NC}"
    cleanup
    exit 1
fi

echo -e "${GREEN}Web interface started (PID: $WEB_PID)${NC}"
echo ""

# Success message
echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}  Portable AI USB is now running!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "${BLUE}Open your browser:${NC} ${YELLOW}http://localhost:$PORT${NC}"
echo ""
echo -e "${BLUE}Model:${NC} $(basename "$DEFAULT_MODEL")"
echo -e "${BLUE}Context size:${NC} $CTX_SIZE tokens"
echo -e "${BLUE}GPU acceleration:${NC} $([ "$HAS_GPU" = true ] && echo "Yes ($GPU_TYPE, $GPU_LAYERS layers)" || echo "No (CPU only)")"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
echo ""

# Keep script running
wait $LLAMA_PID $WEB_PID
