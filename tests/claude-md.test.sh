#!/usr/bin/env bash
# Checks that CLAUDE.md exists and names the test, lint and format commands
# (point (b) of the repository onboarding audit), so removing or gutting it
# fails the required `tests` check instead of going unnoticed.
set -euo pipefail
if [ ! -f CLAUDE.md ]; then
  echo 'CLAUDE.md missing'
  exit 1
fi
status=0
for cmd in 'bash tests/run.sh' 'bash tests/lint.sh' 'bash tests/format.sh'; do
  if ! grep -qF "$cmd" CLAUDE.md; then
    echo "CLAUDE.md does not name: $cmd"
    status=1
  fi
done
for label in 'Test:' 'Lint:' 'Format:'; do
  if ! grep -qF "**$label**" CLAUDE.md; then
    echo "CLAUDE.md has no $label entry"
    status=1
  fi
done
if [ "$status" -eq 0 ]; then
  echo 'CLAUDE.md names the test, lint and format commands'
fi
exit "$status"
