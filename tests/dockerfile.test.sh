#!/usr/bin/env bash
# Checks that the Dockerfile still matches what `deploy-preview` expects: it
# listens and exposes port 3000 and bakes an identifying page with the repo and
# branch build args.
set -euo pipefail

f=Dockerfile
[ -f "$f" ] || {
  echo "$f missing"
  exit 1
}

check() {
  grep -Eq "$1" "$f" || {
    echo "$f: $2"
    exit 1
  }
}

check '^FROM ' 'no FROM line'
check '^EXPOSE 3000$' 'does not EXPOSE 3000'
check 'listen 3000;' 'nginx does not listen on 3000'
check '^ARG REPO=' 'missing ARG REPO'
check '^ARG BRANCH=' 'missing ARG BRANCH'
check '/usr/share/nginx/html/index.html' 'does not write the identifying page'
echo 'Dockerfile preview contract present'
