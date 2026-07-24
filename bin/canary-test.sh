#!/usr/bin/env bash
# Proves the scanner BLOCKS a real-shaped secret and ALLOWS the public anon key.
# NOTE: gitleaks 8.x has no -q/--quiet flag — use --no-banner + output redirect and
# rely on the exit code (non-zero = leak found, 0 = clean).
set -uo pipefail
tmp=$(mktemp -d)
printf 'sbp_%040d\n' 0 > "$tmp/bad.txt"
gitleaks detect --no-git --source "$tmp/bad.txt" --config config/.gitleaks.toml --no-banner >/dev/null 2>&1; block=$?
echo 'sb_publishable_abcDEF123456' > "$tmp/ok.txt"
gitleaks detect --no-git --source "$tmp/ok.txt" --config config/.gitleaks.toml --no-banner >/dev/null 2>&1; allow=$?
rm -rf "$tmp"
if [ "$block" -ne 0 ] && [ "$allow" -eq 0 ]; then echo "canary OK"; exit 0; fi
echo "canary FAILED (block=$block expected!=0, allow=$allow expected 0)"; exit 1
