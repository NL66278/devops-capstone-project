#!/bin/bash
# Setup script for running the DevOps Capstone lab locally on your laptop
# with Python 3.13 (or Python 3.9 as a fallback) and Docker.
#
# IMPORTANT: this script must be SOURCED (it activates the virtual environment):
#   source bin/setup.sh
#
echo "****************************************"
echo " Setting up Capstone Environment (local)"
echo "****************************************"

# Always run from the repository root, no matter where this was sourced from
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

# 1. Check for Python 3.13, fall back to Python 3.9 if it is not available
if command -v python3.13 >/dev/null 2>&1; then
    PYTHON=python3.13
elif command -v python3.9 >/dev/null 2>&1; then
    PYTHON=python3.9
else
    echo "ERROR: neither python3.13 nor python3.9 was found on this machine."
    echo "Install one of them first, e.g. on Debian/Ubuntu:"
    echo "  sudo apt-get install -y python3.13 python3.13-venv   # or"
    echo "  sudo apt-get install -y python3.9 python3.9-venv"
    return 1 2>/dev/null || exit 1
fi
echo "Checking the Python version..."
"$PYTHON" --version

# 2. Create the virtual environment if it does not exist yet
if [ ! -d ~/venv ]; then
    echo "Creating a virtual environment with $PYTHON at ~/venv"
    "$PYTHON" -m venv ~/venv
fi
source ~/venv/bin/activate

# 3. Install the Python dependencies
echo "Installing Python dependencies..."
python3 -m pip install --upgrade pip wheel
pip install -r requirements.txt

# 4. Local environment file with DATABASE_URI (loaded by the Makefile,
#    the Flask CLI and honcho)
if [ ! -f .env ]; then
    echo "Creating .env from .env.example"
    cp .env.example .env
fi

# 5. Activate the virtual environment automatically in future shells (idempotent)
# 2026-12-07 Actually do not mess with my environment.
# if ! grep -q "source ~/venv/bin/activate" ~/.bashrc 2>/dev/null; then
#     echo "" >> ~/.bashrc
#     echo "# DevOps Capstone Project additions" >> ~/.bashrc
#     echo "source ~/venv/bin/activate" >> ~/.bashrc
# fi

echo "****************************************"
echo " Capstone Environment Setup Complete"
echo "****************************************"
echo ""
echo "Start the database with:  make db      (Postgres in Docker on port 5433)"
echo "Run the tests with:       make tests"
echo "Run the service with:     make run     (then browse to http://localhost:8000)"
echo ""
