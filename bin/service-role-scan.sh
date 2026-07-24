#!/usr/bin/env bash
# Blocks a committed Supabase service_role JWT (decoded payload has "role":"service_role").
# gitleaks cannot decode a JWT's role claim inline, so this covers that specific case.
# Scans TRACKED files only (no .git, no filename prefix); deep-history coverage is
# delegated to `gitleaks detect`. Requires: git, base64, grep, tr.
set -uo pipefail
bad=0
while IFS= read -r t; do
  [ -z "$t" ] && continue
  payload=${t#*.}; payload=${payload%%.*}                 # middle segment of header.PAYLOAD.sig
  pad=$(( (4 - ${#payload} % 4) % 4 )); payload="$payload$(printf '=%.0s' $(seq 1 "$pad"))"
  if printf '%s' "$payload" | tr '_-' '/+' | base64 -d 2>/dev/null | grep -q '"role"[[:space:]]*:[[:space:]]*"service_role"'; then
    echo "BLOCK: service_role JWT found"; bad=1
  fi
done < <(git ls-files -z | xargs -0 grep -hoE 'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+' 2>/dev/null | sort -u)
[ "$bad" -eq 0 ] && echo "service-role-scan: OK"
exit "$bad"
