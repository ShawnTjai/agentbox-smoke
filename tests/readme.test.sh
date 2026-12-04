#!/usr/bin/env bash
# Checks that README.md has the expected title.
set -euo pipefail
if ! grep -q '^# agentbox-smoke' README.md; then
  echo 'README title missing'
  exit 1
fi
echo 'README title present'
