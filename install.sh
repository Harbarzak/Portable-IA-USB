#!/bin/bash
################################################################################
# Portable AI USB - Installation Script (Linux/macOS)
# Downloads llama.cpp binaries and helps set up models
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
LLAMACPP_DIR="$SCRIPT_DIR/llamacpp"
BIN_DIR="$LLAMACPP_DIR/bin"
MODELS_DIR="$LLAMACPP_DIR/models"

# Detect platform
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}  Portable AI USB - Installation${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""
echo -e "${BLUE}Platform:${NC} $PLATFORM"
echo -e "${BLUE}Architecture:${NC} $ARCH"
echo ""

# Create directories
mkdir -p "$BIN_DIR/linux" "$BIN_DIR/macos" "$MODELS_DIR" "$LLAMACPP_DIR/logs"

# Determine which binaries to download
if [ "$PLATFORM" = "darwin" ]; then
    TARGET_PLATFORM="macos"
    if [ "$ARCH" = "arm64" ]; then
        BINARY_URL="https://github.com/ggerganov/llama.cpp/releases/download/b3556/llama-b3556-bin-llama-b3556-mac-arm64-metal.zip"
    else
        BINARY_URL="https://github.com/ggerganov/llama.cpp/releases/download/b3556/llama-b3556-bin-llama-b3556-mac-x86_64-metal.zip"
    fi
else
    TARGET_PLATFORM="linux"
    if [ "$ARCH" = "x86_64" ]; then
        BINARY_URL="https://github.com/ggerganov/llama.cpp/releases/download/b3556/llama-b3556-bin-llama-b3556-linux-x86_64-cuda.zip"
    elif [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
        BINARY_URL="https://github.com/ggerganov/llama.cpp/releases/download/b3556/llama-b3556-bin-llama-b3556-linux-arm64-neon.zip"
    else
        echo -e "${RED}Unsupported architecture: $ARCH${NC}"
        exit 1
    fi
fi

echo -e "${BLUE}Target platform:${NC} $TARGET_PLATFORM"
echo -e "${BLUE}Binary URL:${NC} $BINARY_URL"
echo ""

# Function to download llama.cpp binaries
download_llamacpp() {
    echo -e "${YELLOW}Downloading llama.cpp binaries...${NC}"
    echo -e "${YELLOW}This may take a few minutes...${NC}"

    TEMP_DIR=$(mktemp -d)
    cd "$TEMP_DIR"

    # Download
    if command -v wget &> /dev/null; then
        wget -q --show-progress "$BINARY_URL" -O llamacpp.zip
    elif command -v curl &> /dev/null; then
        curl -L -o llamacpp.zip "$BINARY_URL"
    else
        echo -e "${RED}Error: Neither wget nor curl found${NC}"
        exit 1
    fi

    # Extract
    echo -e "${YELLOW}Extracting...${NC}"
    unzip -q llamacpp.zip

    # Find and copy llama-server
    if [ -f "llama-server" ]; then
        chmod +x llama-server
        cp llama-server "$BIN_DIR/$TARGET_PLATFORM/"
    elif [ -f "bin/llama-server" ]; then
        chmod +x bin/llama-server
        cp bin/llama-server "$BIN_DIR/$TARGET_PLATFORM/"
    else
        echo -e "${RED}Error: llama-server binary not found in archive${NC}"
        exit 1
    fi

    # Cleanup
    cd "$SCRIPT_DIR"
    rm -rf "$TEMP_DIR"

    echo -e "${GREEN}llama.cpp binaries installed successfully${NC}"
    echo ""
}

# Check if binaries already exist
if [ -f "$BIN_DIR/$TARGET_PLATFORM/llama-server" ]; then
    echo -e "${YELLOW}llama.cpp binaries already installed${NC}"
    read -p "Re-download? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        download_llamacpp
    fi
else
    download_llamacpp
fi

# Model selection menu
echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}  Model Selection${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""
echo "Select models to download:"
echo ""

declare -A MODELS=(
    ["1"]="Llama-3.2-3B-Instruct-Q5_K_M.gguf|2.1 GB|Lightweight - Fast on most computers"
    ["2"]="Llama-3.2-3B-Instruct-Q8_0.gguf|3.3 GB|Lightweight - Best quality small model"
    ["3"]="Phi-3.5-mini-3.8B-instruct-Q5_K_M.gguf|2.9 GB|Good reasoning - Lightweight"
    ["4"]="Qwen2.5-7B-Instruct-Q4_K_M.gguf|4.7 GB|Great multilingual support"
    ["5"]="Mistral-7B-Instruct-v0.3-Q4_K_M.gguf|4.4 GB|Strong reasoning & coding"
    ["6"]="Llama-3.1-8B-Instruct-Q4_K_M.gguf|4.9 GB|High quality general purpose"
)

for key in "${!MODELS[@]}"; do
    IFS='|' read -r name size desc <<< "${MODELS[$key]}"
    echo -e "${GREEN}$key)${NC} $name ${YELLOW}($size)${NC}"
    echo "   $desc"
    echo ""
done

echo "Enter model numbers (space-separated, e.g., '1 3'), or 'skip' to skip model download:"
read -p "> " MODEL_CHOICES

if [ "$MODEL_CHOICES" != "skip" ]; then
    for choice in $MODEL_CHOICES; do
        if [ -n "${MODELS[$choice]}" ]; then
            IFS='|' read -r name size desc <<< "${MODELS[$choice]}"

            MODEL_URL=""
            case "$choice" in
                "1") MODEL_URL="https://huggingface.co/QuantFactory/Llama-3.2-3B-Instruct-GGUF/resolve/main/Llama-3.2-3B-Instruct.Q5_K_M.gguf" ;;
                "2") MODEL_URL="https://huggingface.co/QuantFactory/Llama-3.2-3B-Instruct-GGUF/resolve/main/Llama-3.2-3B-Instruct.Q8_0.gguf" ;;
                "3") MODEL_URL="https://huggingface.co/QuantFactory/Phi-3.5-mini-instruct-GGUF/resolve/main/Phi-3.5-mini-instruct.Q5_K_M.gguf" ;;
                "4") MODEL_URL="https://huggingface.co/QuantFactory/Qwen2.5-7B-Instruct-GGUF/resolve/main/Qwen2.5-7B-Instruct.Q4_K_M.gguf" ;;
                "5") MODEL_URL="https://huggingface.co/QuantFactory/Mistral-7B-Instruct-v0.3-GGUF/resolve/main/Mistral-7B-Instruct-v0.3.Q4_K_M.gguf" ;;
                "6") MODEL_URL="https://huggingface.co/QuantFactory/Llama-3.1-8B-Instruct-GGUF/resolve/main/Llama-3.1-8B-Instruct.Q4_K_M.gguf" ;;
            esac

            if [ -f "$MODELS_DIR/$name" ]; then
                echo -e "${YELLOW}Model already exists, skipping: $name${NC}"
            else
                echo ""
                echo -e "${CYAN}Downloading: $name${NC}"
                echo -e "${CYAN}Size: $size${NC}"
                echo -e "${YELLOW}This may take a while...${NC}"

                if command -v wget &> /dev/null; then
                    wget --show-progress -O "$MODELS_DIR/$name" "$MODEL_URL"
                elif command -v curl &> /dev/null; then
                    curl -L -o "$MODELS_DIR/$name" --progress-bar "$MODEL_URL"
                fi

                echo -e "${GREEN}Downloaded: $name${NC}"
            fi
        fi
    done
fi

# Check for Node.js
echo ""
echo -e "${CYAN}Checking for Node.js...${NC}"
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}Node.js found: $NODE_VERSION${NC}"
else
    echo -e "${YELLOW}Node.js not found${NC}"
    echo -e "${YELLOW}The web interface requires Node.js${NC}"
    echo ""
    echo "Install Node.js from: https://nodejs.org/"
    echo "Or use your system package manager:"
    echo "  Ubuntu/Debian: sudo apt install nodejs npm"
    echo "  macOS: brew install node"
fi

# Make scripts executable
chmod +x "$SCRIPT_DIR/start.sh" 2>/dev/null || true

# Summary
echo ""
echo -e "${CYAN}============================================${NC}"
echo -e "${GREEN}  Installation Complete!${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""
echo -e "${GREEN}Installed components:${NC}"
echo "  - llama.cpp binaries: $BIN_DIR/$TARGET_PLATFORM/"
echo "  - Models: $MODELS_DIR/"
echo "  - Interface: $SCRIPT_DIR/interface/"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. ${GREEN}./start.sh${NC} - Start Portable AI USB"
echo "  2. Open ${CYAN}http://localhost:7777${NC} in your browser"
echo ""
echo -e "${YELLOW}Note:${NC} Make sure you have at least one GGUF model in $MODELS_DIR"
echo ""
