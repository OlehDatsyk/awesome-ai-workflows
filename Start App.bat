@echo off
setlocal EnableDelayedExpansion
title Awesome AI Workflows - Launcher
cd /d "%~dp0"

echo =====================================================================
echo   Awesome AI Workflows - Windows Launcher (Was made by Oleh Datsyk)
echo =====================================================================
echo.

REM --- 1. Verify Python is installed ---------------------------------------
echo [1/5] Checking for Python...
where python >nul 2>nul
if errorlevel 1 (
    echo.
    echo [ERROR] Python was not found on your system PATH.
    echo         Please install Python from https://www.python.org/downloads/
    echo         and make sure to check "Add python.exe to PATH" during setup.
    echo.
    pause
    exit /b 1
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PYVER=%%v
echo       Found Python %PYVER%
echo.

REM --- 2. Create virtual environment if necessary ---------------------------
echo [2/5] Checking for virtual environment (.venv)...
if not exist ".venv\Scripts\python.exe" (
    echo       No virtual environment found. Creating one now...
    python -m venv .venv
    if errorlevel 1 (
        echo.
        echo [ERROR] Failed to create the virtual environment.
        echo.
        pause
        exit /b 1
    )
    echo       Virtual environment created.
) else (
    echo       Virtual environment already exists.
)
echo.

REM --- 3. Activate it ---------------------------------------------------------
echo [3/5] Activating virtual environment...
call ".venv\Scripts\activate.bat"
if errorlevel 1 (
    echo.
    echo [ERROR] Failed to activate the virtual environment.
    echo.
    pause
    exit /b 1
)
echo       Activated.
echo.

REM --- 4. Install missing dependencies ----------------------------------------
echo [4/5] Checking dependencies (anthropic, numpy)...
python -c "import anthropic" >nul 2>nul
if errorlevel 1 (
    echo       Installing missing dependencies, this may take a minute...
    pip install --disable-pip-version-check -q anthropic numpy
    if errorlevel 1 (
        echo.
        echo [ERROR] Dependency installation failed. Check your internet connection.
        echo.
        pause
        exit /b 1
    )
    echo       Dependencies installed.
) else (
    echo       Dependencies already installed.
)
echo.

REM --- 5. Verify the .env file -------------------------------------------------
echo [5/5] Checking for .env file...
if not exist ".env" (
    echo.
    echo [WARNING] No .env file found in the project folder.
    echo           The example scripts need an ANTHROPIC_API_KEY to call the API.
    echo           Create a file named ".env" containing:
    echo               ANTHROPIC_API_KEY=your-api-key-here
    echo           See INSTRUCTION.md, section 9-10, for full details.
    echo.
) else (
    findstr /C:"ANTHROPIC_API_KEY" ".env" >nul 2>nul
    if errorlevel 1 (
        echo.
        echo [WARNING] .env file found, but no ANTHROPIC_API_KEY entry was detected inside it.
        echo.
    ) else (
        echo       .env file found with an ANTHROPIC_API_KEY entry.
    )
)
echo.

echo ============================================================
echo   Setup complete! This project has no single "app" -
echo   it is a documentation library with 3 example scripts.
echo ============================================================
echo.
echo   Which example would you like to run?
echo.
echo     [1] Streaming Chat  (examples\streaming_chat.py)
echo     [2] SQL Assistant   (examples\sql_agent.py)
echo     [3] RAG Query Demo  (examples\rag_query.py)
echo     [4] Exit
echo.
set /p CHOICE="  Enter your choice (1-4): "

if "%CHOICE%"=="1" (
    echo.
    echo Running streaming_chat.py ...
    echo.
    python examples\streaming_chat.py
) else if "%CHOICE%"=="2" (
    echo.
    echo Running sql_agent.py ...
    echo.
    python examples\sql_agent.py
) else if "%CHOICE%"=="3" (
    echo.
    echo Running rag_query.py ...
    echo.
    python examples\rag_query.py
) else (
    echo.
    echo Exiting. Run this script again anytime to try an example.
    echo.
    pause
    exit /b 0
)

echo.
echo ------------------------------------------------------------
if errorlevel 1 (
    echo [ERROR] The script exited with an error. See the output above.
    echo         Common causes: missing/invalid ANTHROPIC_API_KEY in .env,
    echo         or no internet connection. See INSTRUCTION.md, section 14.
) else (
    echo Done.
)
echo ------------------------------------------------------------
echo.
pause
