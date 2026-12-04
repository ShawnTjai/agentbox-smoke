#!/usr/bin/env bash
# Self-test for tests/run.sh: the runner must fail on an empty suite, fail when
# any test file fails, and pass only when every test file passes. Each case runs
# a copy of the runner in a scratch repo so the real suite is not touched.
set -euo pipefail

runner="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/run.sh"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

# make_repo <name> [test-body...] - a scratch repo with one test file per body.
make_repo() {
  local dir="$scratch/$1" i=0
  shift
  mkdir -p "$dir/tests"
  cp "$runner" "$dir/tests/run.sh"
  for body in "$@"; do
    i=$((i + 1))
    printf '#!/usr/bin/env bash\n%s\n' "$body" >"$dir/tests/case$i.test.sh"
  done
  echo "$dir"
}

# expect <want-exit: pass|fail> <label> <repo-dir>
expect() {
  local got=pass
  bash "$3/tests/run.sh" >/dev/null 2>&1 || got=fail
  if [ "$got" != "$1" ]; then
    echo "runner $2: expected $1, got $got" >&2
    exit 1
  fi
  echo "runner $2: $got as expected"
}

expect fail 'empty suite' "$(make_repo empty)"
expect fail 'one failing test' "$(make_repo failing 'exit 0' 'exit 1')"
expect pass 'all tests passing' "$(make_repo passing 'exit 0' 'exit 0')"
