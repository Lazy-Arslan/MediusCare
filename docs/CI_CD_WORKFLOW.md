# CI/CD Workflow

## Pipeline Overview

FixWheel uses **GitHub Actions** as the primary CI/CD tool, with an equivalent **Jenkins** pipeline in `jenkins/Jenkinsfile`.

## Triggers

| Event | Branches | Jobs Run |
|-------|----------|----------|
| Push | `main`, `dev`, `feature/security` | All jobs |
| Pull Request | `main`, `dev` | Build, security (no deploy) |

## Stages

### 1. Build & Test

- Checkout source
- `npm ci` in `web/`
- ESLint (`npm run lint`)
- Production build (`npm run build`)
- Uses placeholder DB URLs for CI build

### 2. Security Scans

| Tool | Scope | Artifact |
|------|-------|----------|
| OWASP Dependency Check | `web/` npm dependencies | HTML report uploaded |
| Trivy | Full repository filesystem | Console + SARIF |
| SonarQube | Static analysis (optional) | SonarQube server |

### 3. Docker Build & Push

- Multi-stage Dockerfile (`docker/Dockerfile`)
- Push to `ghcr.io/<owner>/fix-wheel`
- Tags: branch name, commit SHA, `latest` on main
- Trivy image scan after build

### 4. Kubernetes Security Scan

- Trivy config scan on `kubernetes/` manifests
- Checks for misconfigurations (privileged containers, etc.)

### 5. Deploy (main only)

- Applies all K8s manifests
- Substitutes `${IMAGE}` with commit SHA tag
- Waits for rollout completion

## Workflow File

`.github/workflows/ci-cd.yml`

## Jenkins Equivalent

`jenkins/Jenkinsfile` mirrors the same stages for lab environments using Jenkins instead of GitHub Actions.

## Demo Script for Presentation

1. Make a small change on `dev` branch
2. Push and show GitHub Actions running
3. Open security scan artifacts (OWASP HTML)
4. Show GHCR package with new image tag
5. On merge to `main`, show `kubectl get pods -n fixwheel` updating
6. Open Grafana dashboard showing pod metrics

## Failure Alerts

- GitHub Actions sends email on workflow failure
- Prometheus alert rules in `monitoring/prometheus/alerts.yaml`
- Jenkins `post { failure { ... } }` block logs failure
