# ars-gates

Shared gate logic for the Axovia Repo Standard (ARS). A hotel repo references the heavy CI
workflow by pinned tag, and **vendors a tiny `.ars/` logic bundle** (so local pre-commit
hooks work offline). Reference by `@v1`; never fork the logic.

## What a stamped repo carries

| File | Source in ars-gates | Why per-repo |
|------|---------------------|--------------|
| `.github/workflows/gates.yml` (4-line caller) OR `.gitlab-ci.yml` (1-line include) | referenced by `@v1` | pins the shared workflow |
| `.gitleaks.toml` (root) | `templates/repo-standard/.gitleaks.toml` | extends the baseline; repo-local allowlist |
| `.ars/gitleaks-base.toml` | `config/.gitleaks.toml` | the baseline extended above (needed by local hooks + CI) |
| `.ars/gitignore-hygiene.sh` | `bin/gitignore-hygiene.sh` | hygiene gate (local + CI) |
| `.ars/service-role-scan.sh` | `bin/service-role-scan.sh` | service_role JWT gate (CI) |
| `lefthook.yml` | `hooks/lefthook.yml` | pre-commit gate |
| `gates.config.json` | `templates/repo-standard/gates.config.json` | records the `ars_version` |

## Reference it

- **GitHub repos:** `uses: axovia-mkt/ars-gates/.github/workflows/gates.yml@v1`
- **GitLab repos:** `include: { remote: 'https://raw.githubusercontent.com/axovia-mkt/ars-gates/v1/gates.gitlab-ci.yml' }`
- **Local hooks:** `lefthook install` (runs the pinned pre-commit gate).

Both CI paths use the pinned gitleaks **binary** (MIT, free) — not `gitleaks-action`, which
requires a paid license for org-owned repos. To switch to `gitleaks-action` later (adds
SARIF upload to the Security tab, needs a paid license), see
[`docs/alternative-gitleaks-action.md`](docs/alternative-gitleaks-action.md).

## Stamp a repo

Follow `hospitality-playbook/templates/repo-standard/ARS-checklist.md`.

Design: `hospitality-playbook/governance/axovia-repo-standard.md`. Current version: see `VERSION`.
