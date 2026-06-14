# Security Report — FixWheel DevSecOps

> Fill in scan results after running the pipeline. Re-run after each release.

## Executive Summary

| Area | Tool | Status | Notes |
|------|------|--------|-------|
| Static Code Analysis | SonarQube | ⬜ Pending | Requires `SONAR_TOKEN` |
| Dependency Scan | OWASP Dependency Check | ⬜ Pending | Artifact in GitHub Actions |
| Filesystem Scan | Trivy | ⬜ Pending | Runs on every push |
| Container Image Scan | Trivy | ⬜ Pending | After Docker build |
| K8s Manifest Scan | Trivy Config | ⬜ Pending | `kubernetes/` directory |

## Security Controls Implemented

### CI/CD Integration

- [x] Automated security scans on every push/PR
- [x] Docker image scanned before registry push
- [x] Kubernetes manifests scanned for misconfigurations
- [x] SARIF upload to GitHub Security tab (image scan)

### Runtime Security

- [x] Containers run as non-root user (UID 1001)
- [x] `allowPrivilegeEscalation: false`
- [x] All capabilities dropped
- [x] Resource limits defined
- [x] Liveness and readiness probes

### Secrets Management

- [x] Database credentials in Kubernetes Secrets
- [x] `.env.local` gitignored
- [x] No hardcoded passwords in source code
- [x] GitHub Actions secrets for kubeconfig

### Network Security

- [x] Terraform security groups (SSH, HTTP, HTTPS only)
- [x] Ingress TLS configuration
- [x] ClusterIP service (internal only)

### Access Control

- [x] Kubernetes RBAC for application service account
- [x] Least-privilege Role (ConfigMap read only)

## Scan Results Template

### Trivy Filesystem Scan

```
Date: ___________
Critical: ___
High: ___
Medium: ___
Action taken: ___________
```

### Trivy Image Scan

```
Image: ghcr.io/lazy-arslan/fix-wheel:<tag>
Date: ___________
Critical: ___
High: ___
Action taken: ___________
```

### OWASP Dependency Check

```
Date: ___________
Vulnerabilities found: ___
Highest CVSS: ___
Suppressed (with justification): ___
```

## Recommendations

1. Enable branch protection on `main` with required status checks
2. Rotate Supabase database password quarterly
3. Use Sealed Secrets or External Secrets Operator for K8s secrets
4. Enable GitHub MFA for all collaborators
5. Replace Grafana default password before demo

## Security Workflow

```
Code Commit → Static Analysis (SonarQube)
           → Dependency Check (OWASP)
           → Filesystem Scan (Trivy)
           → Docker Build
           → Image Scan (Trivy)
           → K8s Config Scan (Trivy)
           → Secure Deploy (Secrets + RBAC)
```
