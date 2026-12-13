#!/bin/bash
# Setup script for running the DevOps Capstone lab locally on your laptop
# with Python 3.13, or with the system python3 (e.g. 3.9/3.10) as a fallback,
# e.g. in the course environment, plus Docker.
#
# IMPORTANT: this script must be SOURCED (it activates the virtual environment):
#   source bin/setup.sh
#
echo "****************************************"
echo " Setting up Capstone Environment (local)"
echo "****************************************"

# Always run from the repository root, no matter where this was sourced from
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

# Warn when executed with "bash bin/setup.sh" instead of being sourced:
# the virtual environment activation would be lost when the script exits
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    echo "WARNING: use 'source bin/setup.sh', not 'bash bin/setup.sh',"
    echo "         otherwise the virtual environment will not stay active."
fi

# 1. Use Python 3.13 when it is available; otherwise use the system python3
#    and just report its version (e.g. 3.10 in the course environment)
if command -v python3.13 >/dev/null 2>&1; then
    PYTHON=python3.13
elif command -v python3 >/dev/null 2>&1; then
    PYTHON=python3
else
    echo "ERROR: neither python3.13 nor python3 was found on this machine."
    echo "Install Python first, e.g. on Debian/Ubuntu:"
    echo "  sudo apt-get install -y python3.13 python3.13-venv"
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
