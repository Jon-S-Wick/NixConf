#!/usr/bin/env bash
set -euo pipefail

# Rebuild this host using the flake in this directory.
# Usage: ./rebuild.sh [host]
# Use --upgrade only when you intentionally want to refresh flake.lock inputs.
HOST="${1:-jonwick}"
sudo nixos-rebuild switch --flake ".#${HOST}" --option cores 3 --option max-jobs 6
