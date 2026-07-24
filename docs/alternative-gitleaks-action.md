# Alternative (deferred): use `gitleaks-action` instead of the pinned binary

**Chosen for v1:** the pinned gitleaks **binary** (MIT, free). This doc preserves the
`gitleaks-action` path in case we later want its extra feature.

## What the action adds

- Uploads findings as **SARIF** to the GitHub **Security → Code scanning** tab (a UI/history
  of alerts). The binary just fails the job — enough to *block*, but no Security-tab entry.

## Why it's NOT the default

`gitleaks-action@v2` **requires a paid `GITLEAKS_LICENSE` for organization-owned repos**
(free "Starter" = 1 repo/org; more repos need a paid license). In a reusable workflow the
license check keys off the **caller** repo's owner, so a public `ars-gates` doesn't help —
every org-owned hotel repo would go red without the license. The binary sidesteps this.

## How to switch (if we buy a license later)

1. Buy a `GITLEAKS_LICENSE` for the `axovia-mkt` org; add it as an org/repo Actions secret.
2. In `.github/workflows/gates.yml`, let `workflow_call` receive the secret:
   ```yaml
   on:
     workflow_call:
       secrets:
         GITLEAKS_LICENSE:
           required: false
   ```
3. Replace the "Install gitleaks" + "Secret scan" steps with:
   ```yaml
   - name: Secret scan (gitleaks-action, SARIF)
     uses: gitleaks/gitleaks-action@v2
     env:
       GITLEAKS_CONFIG: .gitleaks.toml
       GITLEAKS_LICENSE: ${{ secrets.GITLEAKS_LICENSE }}
   ```
   (Keep `actions/checkout` with `fetch-depth: 0`.)
4. In each stamped repo's caller, pass the secret: `secrets: inherit` (or the named secret).
5. GitLab has no equivalent license gate — keep the binary path in `gates.gitlab-ci.yml` as-is.

Everything else (service_role check, hygiene, node steps) stays unchanged.
