#!/usr/bin/env bash
# One-time setup for Google Cloud Shell (Debian/Ubuntu). Installs missing tools.
set -e
sudo apt-get update -y
sudo apt-get install -y build-essential clang binutils util-linux python3 python3-pip
pip install --break-system-packages capstone 2>/dev/null || pip install capstone
nproc; echo "Setup done."
