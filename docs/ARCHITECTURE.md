# FixWheel Architecture

## High-Level Diagram

```mermaid
flowchart TB
    subgraph Dev["Development"]
        DEV[Developer]
    end

    subgraph VCS["Version Control"]
        GH[GitHub Repository]
        MAIN[main branch]
        DEVB[dev branch]
        SEC[feature/security branch]
    end

    subgraph CICD["CI/CD Pipeline"]
        GHA[GitHub Actions]
        BUILD[Build & Lint]
        TEST[Unit / Build Tests]
        SECSCAN[Security Scans]
        DOCKER[Docker Build]
        REGISTRY[GHCR Registry]
    end

    subgraph SEC["DevSecOps"]
        TRIVY[Trivy]
        OWASP[OWASP Dep Check]
        SONAR[SonarQube]
    end

    subgraph INFRA["Infrastructure"]
        TF[Terraform - AWS EC2]
        ANS[Ansible - Config Mgmt]
        K8S[Kubernetes Cluster]
    end

    subgraph APP["Application Tier"]
        FE[Next.js Frontend]
        API[Next.js API Routes]
        DB[(Supabase PostgreSQL)]
    end

    subgraph OBS["Observability"]
        PROM[Prometheus]
        GRAF[Grafana]
        LOKI[Loki]
    end

    DEV --> GH
    GH --> MAIN & DEVB & SEC
    MAIN --> GHA
    GHA --> BUILD --> TEST --> SECSCAN
    SECSCAN --> TRIVY & OWASP & SONAR
    SECSCAN --> DOCKER --> REGISTRY
    REGISTRY --> K8S
    TF --> ANS --> K8S
    K8S --> FE & API
    API --> DB
    K8S --> PROM & LOKI
    PROM --> GRAF
    LOKI --> GRAF
```

## Component Overview

### 1. Application (3-Tier)

| Layer | Component | Technology |
|-------|-----------|------------|
| Presentation | Web UI | Next.js, React, Tailwind |
| Application | REST API | Next.js Route Handlers |
| Data | Database | PostgreSQL (Supabase cloud) |

### 2. CI/CD Flow

1. Developer pushes to `dev` or opens PR to `main`
2. GitHub Actions triggers on push/PR
3. Dependencies installed, lint and build run
4. Security tools scan code and dependencies
5. On merge to `main`: Docker image built and pushed to GHCR
6. Kubernetes deployment updated with new image tag
7. Rollout verified via `kubectl rollout status`

### 3. Kubernetes Resources

| Resource | Purpose |
|----------|---------|
| Namespace | Isolate FixWheel workloads |
| Deployment | Run 2+ replicas of web app |
| Service | ClusterIP load balancing |
| Ingress | External HTTPS access |
| ConfigMap | Non-secret environment config |
| Secret | Database connection strings |
| PVC | Persistent storage (lab) |
| HPA | Auto-scale 2–6 pods on CPU/memory |
| RBAC | Least-privilege service account |

### 4. Monitoring Metrics

- Pod health and restart count
- CPU and memory utilization
- HTTP response availability (`/api/health`)
- Container resource limits vs usage

### 5. Deployment Options

| Option | Use Case |
|--------|----------|
| **Local (Minikube)** | Lab demonstration, no cloud cost |
| **AWS EC2 + Minikube** | Terraform-provisioned VM |
| **AWS EKS / AKS / GKE** | Production-style cloud K8s |
| **Vercel** | Current production frontend (existing) |
