@echo off
setlocal enabledelayedexpansion

echo =======================================================
echo   Smart EV Charging - Universal Windows Setup
echo =======================================================
echo.

:: 1. Detect Stable Python Version
set "PYTHON_CMD="
echo Investigating installed Python versions...

py -3.12 --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PYTHON_CMD=py -3.12"
    echo [+] Found Python 3.12 - Highly Recommended
) else (
    py -3.13 --version >nul 2>&1
    if !errorlevel! equ 0 (
        set "PYTHON_CMD=py -3.13"
        echo [+] Found Python 3.13 - Stable
    ) else (
        py -3.11 --version >nul 2>&1
        if !errorlevel! equ 0 (
            set "PYTHON_CMD=py -3.11"
            echo [+] Found Python 3.11 - Classic
        ) else (
            python --version >nul 2>&1
            if !errorlevel! equ 0 (
                set "PYTHON_CMD=python"
                echo [!] Using default 'python' command. 
                echo [!] WARNING: Version compatibility check will occur next.
            )
        )
    )
)

if "%PYTHON_CMD%" == "" (
    echo [X] ERROR: No Python interpreter found.
    echo Please install Python 3.12 or 3.13 from: https://www.python.org/downloads/windows/
    echo or ensure it is added to your PATH.
    pause
    exit /b 1
)

:: 2. Detect Version and Set Dependencies
for /f "tokens=*" %%v in ('%PYTHON_CMD% -c "import sys; print(sys.version_info.minor)"') do set "PY_MINOR=%%v"

set "TORCH_SPEC=torch<2.4.0"
set "VISION_SPEC=torchvision<0.19.0"
set "NUMPY_SPEC=numpy<2.0.0"

if "%PY_MINOR%" == "13" (
    echo [!] Detected Python 3.13 - Adjusting constraints for compatibility...
    set "TORCH_SPEC=torch>=2.6.0"
    set "VISION_SPEC=torchvision>=0.21.0"
    set "NUMPY_SPEC=numpy>=2.1.0"
)

:: 3. Create Virtual Environment
echo.
echo Creating Virtual Environment (venv) using %PYTHON_CMD%...
if exist venv (
    echo [!] Removing existing venv folder...
    rmdir /s /q venv 2>nul
)

if exist venv (
    echo [!] Warning: Could not remove existing venv folder. 
    echo [!] It may be in use by another program - like VS Code.
    echo [!] Skipping venv creation and attempting updating existing one...
) else (
    %PYTHON_CMD% -m venv venv
)

if !errorlevel! neq 0 (
    echo [X] ERROR: Failed to create virtual environment.
    pause
    exit /b 1
)

:: Verify venv version
echo.
echo Verifying venv Python version...
if exist venv\Scripts\python.exe (
    .\venv\Scripts\python --version
) else (
    echo [X] ERROR: venv is broken - Python executable missing.
    echo Please delete the 'venv' folder manually and restart.
    pause
    exit /b 1
)

if !errorlevel! neq 0 (
    echo [X] ERROR: venv is broken or inaccessible.
    pause
    exit /b 1
)

:: 4. Install Dependencies
echo.
echo Installing Stable Dependency Stack...
echo This may take several minutes (downloading ~500MB)...
echo.

.\venv\Scripts\python -m pip install --upgrade pip
.\venv\Scripts\python -m pip install "%NUMPY_SPEC%" "opencv-python==4.9.0.80" "supervision" --no-cache-dir
.\venv\Scripts\python -m pip install "%TORCH_SPEC%" "%VISION_SPEC%" "ultralytics<8.3.0" --extra-index-url https://download.pytorch.org/whl/cpu --no-cache-dir

if !errorlevel! equ 0 (
    echo.
    echo Verifying installation...
    .\venv\Scripts\python -c "import cv2, torch, ultralytics; print('[+] All core libraries loaded successfully.')"
    if !errorlevel! neq 0 (
        echo [X] ERROR: Verification failed. Some dependencies may be broken.
    )

    echo.
    echo =======================================================
    echo   SUCCESS: Environment Setup Complete!
    echo =======================================================
    echo To run the application, use: .\run.bat
    echo.
) else (
    echo.
    echo [X] ERROR: Installation failed. Please check your internet connection.
)

pause
