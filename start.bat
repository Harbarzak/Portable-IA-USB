@echo off
REM ==============================================================================
REM Portable AI USB - Windows Launcher
REM llama.cpp + Local Web Interface
REM ==============================================================================

setlocal enabledelayedexpansion

echo ======================================
echo   Portable AI USB - Launcher
echo ======================================
echo.

REM Get script directory
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

REM Detect GPU
set "GPU_TYPE=cpu"
set "GPU_LAYERS=0"
set "HAS_GPU=0"

REM Check for NVIDIA GPU
nvidia-smi >nul 2>&1
if %errorlevel% equ 0 (
    set "GPU_TYPE=cuda"
    set "HAS_GPU=1"

    REM Try to get VRAM from nvidia-smi
    for /f "tokens=2 delims=:" %%a in ('nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2^>nul') do (
        set "VRAM=%%a"
        set "VRAM=!VRAM: =!"
    )

    REM Set GPU layers based on VRAM
    if defined VRAM (
        if !VRAM! gtr 8000 (
            set "GPU_LAYERS=35"
        ) else if !VRAM! gtr 4000 (
            set "GPU_LAYERS=25"
        ) else (
            set "GPU_LAYERS=15"
        )
        echo GPU detected: NVIDIA CUDA (!VRAM!MB VRAM, using !GPU_LAYERS! layers)
    ) else (
        set "GPU_LAYERS=25"
        echo GPU detected: NVIDIA CUDA
    )
) else (
    echo No GPU detected, using CPU only
)
echo.

REM Check for models
set "MODELS_DIR=%SCRIPT_DIR%llamacpp\models"
if not exist "%MODELS_DIR%" (
    echo Error: Models directory not found at %MODELS_DIR%
    echo Please run install.bat first to download models
    pause
    exit /b 1
)

REM Find GGUF models
set "DEFAULT_MODEL="
for %%f in ("%MODELS_DIR%\*.gguf") do (
    set "DEFAULT_MODEL=%%f"
    goto :model_found
)

:model_found
if not defined DEFAULT_MODEL (
    echo Error: No GGUF models found in %MODELS_DIR%
    echo Please run install.bat first to download models
    pause
    exit /b 1
)

echo Found model: %~n1%~x1
echo.

REM Configuration
set "PORT=7777"
if not defined PORT set "PORT=7777"
set "CTX_SIZE=4096"
if not defined CTX_SIZE set "CTX_SIZE=4096"
set "BATCH_SIZE=512"
if not defined BATCH_SIZE set "BATCH_SIZE=512"

REM Create logs directory
if not exist "%SCRIPT_DIR%llamacpp\logs" mkdir "%SCRIPT_DIR%llamacpp\logs"
if not exist "%SCRIPT_DIR%interface\data" mkdir "%SCRIPT_DIR%interface\data"

REM Check for llama-server binary
set "LLAMA_BIN=%SCRIPT_DIR%llamacpp\bin\windows\llama-server.exe"
if not exist "%LLAMA_BIN%" (
    echo Error: llama-server binary not found at %LLAMA_BIN%
    echo Please run install.bat to download the required binaries
    pause
    exit /b 1
)

REM Build llama-server command
set "LLAMA_CMD=%LLAMA_BIN%"
set "LLAMA_CMD=!LLAMA_CMD! --model "%DEFAULT_MODEL%""
set "LLAMA_CMD=!LLAMA_CMD! --ctx-size %CTX_SIZE%"
set "LLAMA_CMD=!LLAMA_CMD! --threads %NUMBER_OF_PROCESSORS%"
set "LLAMA_CMD=!LLAMA_CMD! --batch-size %BATCH_SIZE%"
set "LLAMA_CMD=!LLAMA_CMD! --port 8081"
set "LLAMA_CMD=!LLAMA_CMD! --host 127.0.0.1"

if %HAS_GPU% equ 1 (
    set "LLAMA_CMD=!LLAMA_CMD! --n-gpu-layers %GPU_LAYERS%"
)

REM Start llama-server
echo Starting llama-server...
start /B "" %LLAMA_CMD% > "%SCRIPT_DIR%llamacpp\logs\llamacpp.log" 2>&1
set "LLAMA_PID=%errorlevel%"

REM Wait for llama-server to start
echo Waiting for llama-server to start...
timeout /t 5 /nobreak >nul

echo llama-server started
echo.

REM Check for Node.js
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Node.js not found
    echo Please install Node.js or use the portable version
    taskkill /F /IM llama-server.exe >nul 2>&1
    pause
    exit /b 1
)

REM Start web interface
echo Starting web interface...
cd /d "%SCRIPT_DIR%interface"

if exist "backend\server.js" (
    start /B "" node backend\server.js > "%SCRIPT_DIR%llamacpp\logs\web-interface.log" 2>&1
) else if exist "server.js" (
    start /B "" node server.js > "%SCRIPT_DIR%llamacpp\logs\web-interface.log" 2>&1
) else (
    echo Error: Web interface server not found
    taskkill /F /IM llama-server.exe >nul 2>&1
    pause
    exit /b 1
)

timeout /t 2 /nobreak >nul

echo Web interface started
echo.

REM Success message
echo.
echo ======================================
echo   Portable AI USB is now running!
echo ======================================
echo.
echo Open your browser: http://localhost:%PORT%
echo.
echo Model: %~n1%~x1
echo Context size: %CTX_SIZE% tokens
echo GPU acceleration: %GPU_TYPE%
echo.
echo Press Ctrl+C to stop
echo.

REM Keep script running
pause

REM Cleanup
echo.
echo Shutting down Portable AI USB...
taskkill /F /IM llama-server.exe >nul 2>&1
for /f "tokens=2" %%a in ('tasklist ^| findstr "node.exe"') do taskkill /F /PID %%a >nul 2>&1
echo Stopped
pause
