#!/usr/bin/env bash
# Fails if any sensitive path is tracked, or if .gitignore doesn't cover the sensitive set.
set -euo pipefail
fail=0
must_ignore=(".env" ".env.local" ".env.production" ".mcp.json" ".vercel")

# 1) nothing sensitive may be tracked
while IFS= read -r f; do
  case "$f" in
    *.example|*.sample|*.template|*.dist) : ;;   # committed env templates are safe (no real secrets)
    .env|.env.*|*/.env|*/.env.*|.mcp.json|*/.mcp.json)
      echo "BLOCK: sensitive file is tracked by git: $f"; fail=1 ;;
  esac
done < <(git ls-files)

# 2) .gitignore must exist and cover the set
if [ ! -f .gitignore ]; then
  echo "BLOCK: no .gitignore present"; fail=1
else
  for p in "${must_ignore[@]}"; do
    if ! git check-ignore -q "$p"; then
      echo "BLOCK: $p is not ignored by .gitignore"; fail=1
    fi
  done
fi

[ "$fail" -eq 0 ] && echo "gitignore-hygiene: OK"
exit "$fail"
