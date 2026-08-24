#!/bin/bash
# Awesome AI Workflows - macOS Launcher
# Double-click this file to run it (first time: right-click -> Open -> Open, to bypass Gatekeeper).

# Always run from the folder this script lives in
cd "$(dirname "$0")" || exit 1

echo "==================================================================="
echo "  Awesome AI Workflows - macOS Launcher (Was made by Oleh Datsyk)"
echo "==================================================================="
echo

pause_and_exit () {
    echo
    read -n 1 -s -r -p "Press any key to close this window..."
    echo
    exit "$1"
}

# --- 1. Verify Python is installed ------------------------------------------
echo "[1/5] Checking for Python..."
PYTHON_BIN=""
if command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="python3"
elif command -v python >/dev/null 2>&1; then
    PYTHON_BIN="python"
fi

if [ -z "$PYTHON_BIN" ]; then
    echo
    echo "[ERROR] Python was not found on your system."
    echo "        Please install it from https://www.python.org/downloads/"
    pause_and_exit 1
fi
PYVER=$("$PYTHON_BIN" --version 2>&1)
echo "      Found $PYVER"
echo

# --- 2. Create virtual environment if necessary -----------------------------
echo "[2/5] Checking for virtual environment (.venv)..."
if [ ! -f ".venv/bin/python3" ] && [ ! -f ".venv/bin/python" ]; then
    echo "      No virtual environment found. Creating one now..."
    "$PYTHON_BIN" -m venv .venv
    if [ $? -ne 0 ]; then
        echo
        echo "[ERROR] Failed to create the virtual environment."
        pause_and_exit 1
    fi
    echo "      Virtual environment created."
else
    echo "      Virtual environment already exists."
fi
echo

# --- 3. Activate it -----------------------------------------------------------
echo "[3/5] Activating virtual environment..."
# shellcheck disable=SC1091
source ".venv/bin/activate"
if [ $? -ne 0 ]; then
    echo
    echo "[ERROR] Failed to activate the virtual environment."
    pause_and_exit 1
fi
echo "      Activated."
echo

# --- 4. Install missing dependencies ------------------------------------------
echo "[4/5] Checking dependencies (anthropic, numpy)..."
python -c "import anthropic" >/dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "      Installing missing dependencies, this may take a minute..."
    pip install --disable-pip-version-check -q anthropic numpy
    if [ $? -ne 0 ]; then
        echo
        echo "[ERROR] Dependency installation failed. Check your internet connection."
        pause_and_exit 1
    fi
    echo "      Dependencies installed."
else
    echo "      Dependencies already installed."
fi
echo

# --- 5. Verify the .env file ---------------------------------------------------
echo "[5/5] Checking for .env file..."
if [ ! -f ".env" ]; then
    echo
    echo "[WARNING] No .env file found in the project folder."
    echo "          The example scripts need an ANTHROPIC_API_KEY to call the API."
    echo "          Create a file named \".env\" containing:"
    echo "              ANTHROPIC_API_KEY=your-api-key-here"
    echo "          See INSTRUCTION.md, section 9-10, for full details."
    echo
else
    if grep -q "ANTHROPIC_API_KEY" ".env"; then
        echo "      .env file found with an ANTHROPIC_API_KEY entry."
    else
        echo
        echo "[WARNING] .env file found, but no ANTHROPIC_API_KEY entry was detected inside it."
        echo
    fi
fi
echo

echo "============================================================"
echo "  Setup complete! This project has no single 'app' -"
echo "  it is a documentation library with 3 example scripts."
echo "============================================================"
echo
echo "  Which example would you like to run?"
echo
echo "    [1] Streaming Chat  (examples/streaming_chat.py)"
echo "    [2] SQL Assistant   (examples/sql_agent.py)"
echo "    [3] RAG Query Demo  (examples/rag_query.py)"
echo "    [4] Exit"
echo
read -r -p "  Enter your choice (1-4): " CHOICE

STATUS=0
case "$CHOICE" in
    1)
        echo
        echo "Running streaming_chat.py ..."
        echo
        python examples/streaming_chat.py
        STATUS=$?
        ;;
    2)
        echo
        echo "Running sql_agent.py ..."
        echo
        python examples/sql_agent.py
        STATUS=$?
        ;;
    3)
        echo
        echo "Running rag_query.py ..."
        echo
        python examples/rag_query.py
        STATUS=$?
        ;;
    *)
        echo
        echo "Exiting. Run this script again anytime to try an example."
        pause_and_exit 0
        ;;
esac

echo
echo "------------------------------------------------------------"
if [ "$STATUS" -ne 0 ]; then
    echo "[ERROR] The script exited with an error. See the output above."
    echo "        Common causes: missing/invalid ANTHROPIC_API_KEY in .env,"
    echo "        or no internet connection. See INSTRUCTION.md, section 14."
else
    echo "Done."
fi
echo "------------------------------------------------------------"

pause_and_exit "$STATUS"
