# Git Branching Strategy

## Branches

| Branch | Purpose | Protection |
|--------|---------|------------|
| `main` | Production-ready code; triggers deploy | Protected, requires PR |
| `dev` | Integration branch for features | CI runs on push |
| `feature/security` | Security tooling and DevSecOps changes | CI runs on push |

## Workflow

```
feature/* ──PR──► dev ──PR──► main ──► Deploy to K8s + GHCR
```

### Creating branches

```bash
git checkout main
git pull origin main
git checkout -b dev
git push -u origin dev

git checkout -b feature/security
git push -u origin feature/security
```

### Feature development

1. Create `feature/<name>` from `dev`
2. Implement changes, push, open PR to `dev`
3. CI must pass (build, lint, security scans)
4. Merge to `dev` after review
5. Open PR from `dev` to `main` for release
6. Merge to `main` triggers production deployment

### Pull request checklist

- [ ] CI pipeline green
- [ ] No secrets in code
- [ ] Security scan artifacts reviewed
- [ ] Kubernetes manifests updated if needed
- [ ] Documentation updated

## GitHub branch protection (recommended)

Configure in **Settings → Branches → Add rule** for `main`:

- Require pull request before merging
- Require status checks: `Build & Test`, `Security Scans`
- Require branches to be up to date
- Do not allow force pushes

## Tags and releases

```bash
git tag -a v1.0.0 -m "FixWheel DevOps lab release"
git push origin v1.0.0
```

Docker images are tagged with branch name, commit SHA, and `latest` on `main`.
