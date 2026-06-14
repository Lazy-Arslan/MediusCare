# FixWheel — Secure Cloud-Native CI/CD Platform

DevOps / DevSecOps final lab project for [Fix-Wheel](https://github.com/Lazy-Arslan/Fix-Wheel) — a digital vehicle maintenance service platform.

**Live app:** [fixwheel-black.vercel.app](https://fixwheel-black.vercel.app)

## Architecture

```
Developer
    ↓
GitHub Repository (main / dev / feature/security)
    ↓
GitHub Actions CI/CD (or Jenkins)
    ↓
Build → Lint → Security Scans (Trivy, OWASP, SonarQube)
    ↓
Docker Build → Push to GHCR
    ↓
Kubernetes Cluster (Minikube / EKS / local)
    ↓
Prometheus + Grafana + Loki (monitoring & logging)
```

## Repository Structure

```
Fix-Wheel/
├── app/              # Application tier documentation
├── web/              # Next.js 3-tier web application
├── docker/           # Dockerfile, docker-compose
├── kubernetes/       # K8s manifests (Deploy, Service, Ingress, HPA, RBAC)
├── terraform/        # AWS EC2 + security groups (IaC)
├── ansible/          # Server configuration automation
├── jenkins/          # Jenkins pipeline (alternative to GitHub Actions)
├── monitoring/       # Prometheus, Grafana, Loki
├── security/         # SonarQube, Trivy, OWASP configs
├── docs/             # Architecture, setup, reports
└── .github/workflows/  # GitHub Actions CI/CD
```

## Quick Start

### 1. Local development

```bash
cd web
npm install
cp .env.example .env.local   # add Supabase DATABASE_URL / DIRECT_URL
npm run db:push
npm run dev
```

### 2. Docker

```bash
docker build -f docker/Dockerfile -t fixwheel-web:latest .
docker run -p 3000:3000 \
  -e DATABASE_URL="..." \
  -e DIRECT_URL="..." \
  fixwheel-web:latest
```

### 3. Kubernetes (Minikube)

```bash
minikube start
eval $(minikube docker-env)
docker build -f docker/Dockerfile -t fixwheel-web:local .
export IMAGE=fixwheel-web:local
cd kubernetes && bash deploy.sh
```

### 4. Infrastructure (Terraform + Ansible)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # edit values
terraform init && terraform apply

cd ../ansible
# Update inventory.ini with EC2 IP
ansible-playbook -i inventory.ini site.yml
```

### 5. Monitoring

```bash
cd monitoring && bash deploy-monitoring.sh
kubectl port-forward -n monitoring svc/grafana 3001:3000
# Grafana: http://localhost:3001 (admin / changeme-in-production)
```

## CI/CD Pipeline

GitHub Actions workflow (`.github/workflows/ci-cd.yml`):

| Stage | Description |
|-------|-------------|
| Build & Test | `npm ci`, lint, production build |
| Security Scan | OWASP Dependency Check, Trivy FS, SonarQube (optional) |
| Docker Build & Push | Multi-stage image → GHCR |
| K8s Security Scan | Trivy config scan on manifests |
| Deploy | Auto-deploy to K8s on `main` push |

**Required GitHub secrets:** `KUBE_CONFIG` (base64 kubeconfig)  
**Optional:** `SONAR_TOKEN`, repository variable `SONAR_HOST_URL`

## Documentation

| Document | Description |
|----------|-------------|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | System architecture diagram |
| [docs/BRANCHING_STRATEGY.md](docs/BRANCHING_STRATEGY.md) | Git branching & PR workflow |
| [docs/WINDOWS_K8S_COMPLETE_GUIDE.md](docs/WINDOWS_K8S_COMPLETE_GUIDE.md) | **Start here (Windows)** — K8s + Grafana + Prometheus step-by-step |
| [docs/CI_CD_WORKFLOW.md](docs/CI_CD_WORKFLOW.md) | Pipeline stages & triggers |
| [docs/SECURITY_REPORT.md](docs/SECURITY_REPORT.md) | DevSecOps security report template |
| [docs/MONITORING_REPORT.md](docs/MONITORING_REPORT.md) | Monitoring & alerting report |

## Security Best Practices

- Database credentials in Kubernetes Secrets (never in source code)
- RBAC enabled for application service account
- Non-root container user (UID 1001)
- Trivy scans on filesystem, Docker image, and K8s manifests
- HTTPS/TLS via Ingress + cert-manager
- HPA for horizontal scaling under load

## Technologies

| Category | Tools |
|----------|-------|
| VCS | Git, GitHub |
| CI/CD | GitHub Actions, Jenkins |
| Build | npm, Next.js |
| Containerization | Docker |
| Registry | GitHub Container Registry |
| Orchestration | Kubernetes, Minikube |
| IaC | Terraform (AWS) |
| Config Management | Ansible |
| Monitoring | Prometheus, Grafana |
| Logging | Loki + Grafana |
| Security | Trivy, SonarQube, OWASP Dependency Check |

## License

Academic lab project — FixWheel application by Lazy-Arslan.
