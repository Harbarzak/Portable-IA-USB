@echo off
REM ==============================================================================
REM Portable AI USB - Installation Script (Windows)
REM Downloads llama.cpp binaries and helps set up models
REM ==============================================================================

setlocal enabledelayedexpansion

echo =============================================
echo   Portable AI USB - Installation
echo =============================================
echo.

REM Get script directory
set "SCRIPT_DIR=%~dp0"
set "LLAMACPP_DIR=%SCRIPT_DIR%llamacpp"
set "BIN_DIR=%LLAMACPP_DIR%\bin"
set "MODELS_DIR=%LLAMACPP_DIR%\models"
set "TARGET_PLATFORM=windows"

REM Create directories
if not exist "%BIN_DIR%\windows" mkdir "%BIN_DIR%\windows"
if not exist "%MODELS_DIR%" mkdir "%MODELS_DIR%"
if not exist "%LLAMACPP_DIR%\logs" mkdir "%LLAMACPP_DIR%\logs"

REM Download llama.cpp binaries
echo Downloading llama.cpp binaries for Windows...
echo This may take a few minutes...
echo.

set "BINARY_URL=https://github.com/ggerganov/llama.cpp/releases/download/b3556/llama-b3556-bin-llama-b3556-windows-x86_64-cuda.zip"
set "TEMP_DIR=%TEMP%\llamacpp_install"
set "TEMP_FILE=%TEMP_DIR%\llamacpp.zip"

if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"
mkdir "%TEMP_DIR%"

REM Download using PowerShell
echo Downloading from: %BINARY_URL%
powershell -Command "& {Invoke-WebRequest -Uri '%BINARY_URL%' -OutFile '%TEMP_FILE%' -UseBasicParsing}"

if not exist "%TEMP_FILE%" (
    echo Error: Download failed
    echo Please check your internet connection
    pause
    exit /b 1
)

REM Extract
echo Extracting...
powershell -Command "& {Expand-Archive -Path '%TEMP_FILE%' -DestinationPath '%TEMP_DIR%' -Force}"

REM Find and copy llama-server
if exist "%TEMP_DIR%\llama-server.exe" (
    copy /Y "%TEMP_DIR%\llama-server.exe" "%BIN_DIR%\windows\"
    echo llama.cpp binaries installed successfully
) else if exist "%TEMP_DIR%\bin\llama-server.exe" (
    copy /Y "%TEMP_DIR%\bin\llama-server.exe" "%BIN_DIR%\windows\"
    echo llama.cpp binaries installed successfully
) else (
    echo Error: llama-server.exe not found in archive
    pause
    exit /b 1
)

REM Cleanup
rd /s /q "%TEMP_DIR%"
echo.

REM Model selection
echo =============================================
echo   Model Selection
echo =============================================
echo.
echo Select models to download:
echo.
echo 1) Llama-3.2-3B-Instruct-Q5_K_M.gguf (2.1 GB) - Lightweight, fast
echo 2) Llama-3.2-3B-Instruct-Q8_0.gguf (3.3 GB) - Best quality small model
echo 3) Phi-3.5-mini-3.8B-instruct-Q5_K_M.gguf (2.9 GB) - Good reasoning
echo 4) Qwen2.5-7B-Instruct-Q4_K_M.gguf (4.7 GB) - Multilingual support
echo 5) Mistral-7B-Instruct-v0.3-Q4_K_M.gguf (4.4 GB) - Strong reasoning
echo 6) Llama-3.1-8B-Instruct-Q4_K_M.gguf (4.9 GB) - High quality general
echo.
echo Enter model numbers (space-separated, e.g., "1 3"), or "skip" to skip:
set /p MODEL_CHOICES="> "

if /i not "%MODEL_CHOICES%"=="skip" (
    for %%c in (%MODEL_CHOICES%) do (
        if "%%c"=="1" (
            set "NAME=Llama-3.2-3B-Instruct.Q5_K_M.gguf"
            set "URL=https://huggingface.co/QuantFactory/Llama-3.2-3B-Instruct-GGUF/resolve/main/Llama-3.2-3B-Instruct.Q5_K_M.gguf"
            call :DownloadModel
        )
        if "%%c"=="2" (
            set "NAME=Llama-3.2-3B-Instruct.Q8_0.gguf"
            set "URL=https://huggingface.co/QuantFactory/Llama-3.2-3B-Instruct-GGUF/resolve/main/Llama-3.2-3B-Instruct.Q8_0.gguf"
            call :DownloadModel
        )
        if "%%c"=="3" (
            set "NAME=Phi-3.5-mini-instruct.Q5_K_M.gguf"
            set "URL=https://huggingface.co/QuantFactory/Phi-3.5-mini-instruct-GGUF/resolve/main/Phi-3.5-mini-instruct.Q5_K_M.gguf"
            call :DownloadModel
        )
        if "%%c"=="4" (
            set "NAME=Qwen2.5-7B-Instruct.Q4_K_M.gguf"
            set "URL=https://huggingface.co/QuantFactory/Qwen2.5-7B-Instruct-GGUF/resolve/main/Qwen2.5-7B-Instruct.Q4_K_M.gguf"
            call :DownloadModel
        )
        if "%%c"=="5" (
            set "NAME=Mistral-7B-Instruct-v0.3.Q4_K_M.gguf"
            set "URL=https://huggingface.co/QuantFactory/Mistral-7B-Instruct-v0.3-GGUF/resolve/main/Mistral-7B-Instruct-v0.3.Q4_K_M.gguf"
            call :DownloadModel
        )
        if "%%c"=="6" (
            set "NAME=Llama-3.1-8B-Instruct.Q4_K_M.gguf"
            set "URL=https://huggingface.co/QuantFactory/Llama-3.1-8B-Instruct-GGUF/resolve/main/Llama-3.1-8B-Instruct.Q4_K_M.gguf"
            call :DownloadModel
        )
    )
)

REM Check for Node.js
echo.
echo Checking for Node.js...
where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('node --version') do set NODE_VERSION=%%v
    echo Node.js found: %NODE_VERSION%
) else (
    echo Node.js not found
    echo The web interface requires Node.js
    echo.
    echo Install Node.js from: https://nodejs.org/
)

REM Summary
echo.
echo =============================================
echo   Installation Complete!
echo =============================================
echo.
echo Installed components:
echo   - llama.cpp binaries: %BIN_DIR%\windows\
echo   - Models: %MODELS_DIR%\
echo   - Interface: %SCRIPT_DIR%interface\
echo.
echo Next steps:
echo   1. Double-click start.bat to start Portable AI USB
echo   2. Open http://localhost:7777 in your browser
echo.
echo Note: Make sure you have at least one GGUF model in %MODELS_DIR%
echo.
pause
exit /b

:DownloadModel
if exist "%MODELS_DIR%\!NAME!" (
    echo Model already exists, skipping: !NAME!
) else (
    echo.
    echo Downloading: !NAME!
    echo This may take a while...
    powershell -Command "& {Invoke-WebRequest -Uri '!URL!' -OutFile '%MODELS_DIR%\!NAME!' -UseBasicParsing}"
    echo Downloaded: !NAME!
)
exit /b
