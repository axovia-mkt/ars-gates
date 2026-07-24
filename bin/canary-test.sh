#!/usr/bin/env bash
# Proves the gates actually work — the whole point is to catch a broken scanner.
#   (1) gitleaks config: BLOCKS a real-shaped secret (sbp_), ALLOWS the public anon key.
#   (2) service-role-scan: BLOCKS a service_role JWT, ALLOWS an anon JWT.
# gitleaks 8.x has no -q flag — use --no-banner + output redirect and rely on the exit code.
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)   # ars-gates root
fail=0

# (1) gitleaks rule config
tmp=$(mktemp -d)
printf 'sbp_%040d\n' 0 > "$tmp/bad.txt"
gitleaks detect --no-git --source "$tmp/bad.txt" --config "$here/config/.gitleaks.toml" --no-banner >/dev/null 2>&1; block=$?
echo 'sb_publishable_abcDEF123456' > "$tmp/ok.txt"
gitleaks detect --no-git --source "$tmp/ok.txt" --config "$here/config/.gitleaks.toml" --no-banner >/dev/null 2>&1; allow=$?
rm -rf "$tmp"
if [ "$block" -ne 0 ] && [ "$allow" -eq 0 ]; then echo "canary[gitleaks] OK"
else echo "canary[gitleaks] FAILED (block=$block expected!=0, allow=$allow expected 0)"; fail=1; fi

# (2) service_role JWT decoder — needs a git repo (scans tracked files)
mk_jwt() { printf 'eyJhbGciOiJIUzI1NiJ9.%s.sig' "$(printf '%s' "$1" | base64 | tr '+/' '-_' | tr -d '=')"; }
g=$(mktemp -d)
( cd "$g" && git init -q && git config user.email c@c.local && git config user.name c \
  && { echo "SR=$(mk_jwt '{"role":"service_role"}')" > danger.ts; echo "AN=$(mk_jwt '{"role":"anon"}')" > safe.ts; } \
  && git add -A && git commit -qm x && bash "$here/bin/service-role-scan.sh" >/dev/null 2>&1 ); srblock=$?
a=$(mktemp -d)
( cd "$a" && git init -q && git config user.email c@c.local && git config user.name c \
  && echo "AN=$(mk_jwt '{"role":"anon"}')" > safe.ts \
  && git add -A && git commit -qm x && bash "$here/bin/service-role-scan.sh" >/dev/null 2>&1 ); srallow=$?
rm -rf "$g" "$a"
if [ "$srblock" -ne 0 ] && [ "$srallow" -eq 0 ]; then echo "canary[service-role] OK"
else echo "canary[service-role] FAILED (block=$srblock expected!=0, allow=$srallow expected 0)"; fail=1; fi

[ "$fail" -eq 0 ] && echo "canary OK"
exit "$fail"
