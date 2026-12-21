#!/usr/bin/env bash
set -euo pipefail

# Reload config in all running Beer windows.
# https://git.notashelf.dev/notashelf/beer/blob/main/crates/beer/README.md
pkill -USR1 -x 'beer|\.beer-wrapped' || true
