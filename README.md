# ars-gates

Shared gate logic for the Axovia Repo Standard (ARS). Hotel repos do NOT copy this logic — they reference a pinned tag.

- **GitHub repos:** `uses: axovia-mkt/ars-gates/.github/workflows/gates.yml@v1`
- **GitLab repos:** `include: { remote: 'https://raw.githubusercontent.com/axovia-mkt/ars-gates/v1/gates.gitlab-ci.yml' }`
- **Local hooks:** copy `hooks/lefthook.yml` + `config/.gitleaks.toml` into the repo (pinned tool versions inside).

Design: `hospitality-playbook/governance/axovia-repo-standard.md`. Current version: see `VERSION`.
