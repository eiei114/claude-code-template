# Branch Strategy

## Branch Structure

| Branch | Purpose | Merges to | Protected |
|--------|---------|-----------|-----------|
| `main` | Production-ready code | — | Yes |
| `develop` | Integration branch for next release | `main` | Yes |
| `feature/*` | New functionality (e.g., `feature/add-auth`) | `develop` | No |
| `fix/*` | Bug fixes (e.g., `fix/login-validation`) | `develop` | No |

## Flow

```
feature/* ──→ develop ──→ main (via PR) ──→ tag v1.x.x
fix/*     ──→ develop
```

## Branch Rules

### Creating branches

- Always branch from `develop` for `feature/*` and `fix/*`

### Naming conventions

- Use lowercase with hyphens: `feature/add-user-auth` (not `feature/addUserAuth`)
- Keep names short but descriptive
- Prefix must match the branch type exactly: `feature/`, `fix/`

### Merging

- Use Pull Requests for all merges into `main` and `develop`
- `feature/*` and `fix/*` target `develop`
- `develop` targets `main` when ready to release
- Delete the source branch after merge

### Commit discipline

- One logical change per commit — never bundle unrelated changes
- Run linter before committing
- Follow conventional commits: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`

## Releasing

1. Create a PR from `develop` to `main`
2. Review and merge the PR
3. Tag the merge commit on `main` with semver:
   ```bash
   git tag -a v1.0.0 -m "Release v1.0.0"
   git push origin v1.0.0
   ```
4. Only `main` is deployed to production
