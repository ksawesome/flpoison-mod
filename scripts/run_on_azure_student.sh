#!/usr/bin/env bash
set -euo pipefail

# Simple Azure VM runner for students
# Usage:
#   bash scripts/run_on_azure_student.sh
# Optional env vars:
#   REPO_URL (default: https://github.com/ksawesome/flpoison-mod)
#   REPO_DIR (default: $HOME/FLPoison)
#   CONFIG   (default: configs/FedSGD_MNIST_config.yaml)

REPO_URL="${REPO_URL:-https://github.com/ksawesome/flpoison-mod}"
REPO_DIR="${REPO_DIR:-$HOME/FLPoison}"
CONFIG="${CONFIG:-configs/FedSGD_MNIST_config.yaml}"

if [[ ! -d "$REPO_DIR" ]]; then
  git clone "$REPO_URL" "$REPO_DIR"
fi

cd "$REPO_DIR"

# Create venv if missing
if [[ ! -d ".venv" ]]; then
  python3 -m venv .venv
fi

# Activate venv
source .venv/bin/activate

# Upgrade pip and install deps
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

# Run training
python main.py -config="./$CONFIG"

echo "Done. Logs (if enabled) are under ./logs/"
