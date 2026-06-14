# FixWheel Lab — Demo & Screenshot Guide

> **New to Kubernetes on Windows?** Follow the full beginner guide first:  
> **[docs/WINDOWS_K8S_COMPLETE_GUIDE.md](WINDOWS_K8S_COMPLETE_GUIDE.md)**

Use this checklist when presenting to your instructor.

## Live Links to Show

| What | URL | When to show |
|------|-----|--------------|
| **GitHub Repository** | https://github.com/Lazy-Arslan/Fix-Wheel | Module 1 — VCS, folder structure |
| **Production App (Vercel)** | https://fixwheel-black.vercel.app | Show the 3-tier web app works |
| **GitHub Actions** | https://github.com/Lazy-Arslan/Fix-Wheel/actions | Module 2 — CI/CD pipeline runs |
| **Container Packages (GHCR)** | https://github.com/Lazy-Arslan/Fix-Wheel/pkgs/container/fix-wheel | Module 3 — appears after **Docker Build & Push** job passes |
| **Grafana (local only)** | http://localhost:3001 | Module 7 — NOT a public URL; run `kubectl port-forward` on your PC |
| **Prometheus (local only)** | http://localhost:9090 | Module 7 — NOT a public URL; run `kubectl port-forward` on your PC |
| **Minikube app (local only)** | http://\<minikube-ip\> | Module 4 — after `minikube start` + `kubectl apply` |

---

## Why Grafana / Prometheus / GHCR links may not work

| Link | Reason | What to do |
|------|--------|------------|
| **GHCR package** | Image is only pushed after **Build & Test** + **Docker Build** pass | Fix lint (done), wait for green pipeline, then open Packages tab |
| **Grafana / Prometheus** | These run inside **your local Minikube**, not on the internet | Install Minikube, deploy monitoring stack, use `kubectl port-forward` |
| **Deploy job** | Needs `KUBE_CONFIG` GitHub secret | Skips automatically if not set — OK for lab demo |

---

### Module 1 — Version Control (10% docs weight)

**Where:** https://github.com/Lazy-Arslan/Fix-Wheel

| # | Screenshot | How to get it |
|---|------------|---------------|
| 1 | Repository file tree | GitHub → Code tab — show `docker/`, `kubernetes/`, `terraform/`, etc. |
| 2 | Branches | GitHub → branch dropdown — show `main`, `dev`, `feature/security` |
| 3 | Pull Request | GitHub → Pull requests → open or create a sample PR |

---

### Module 2 — CI/CD (20%)

**Where:** https://github.com/Lazy-Arslan/Fix-Wheel/actions

| # | Screenshot | How to get it |
|---|------------|---------------|
| 4 | Pipeline overview | Actions → click latest workflow run — all jobs green |
| 5 | Build & Test job | Expand job — show lint + build steps |
| 6 | Security Scans job | Expand — Trivy + OWASP steps |
| 7 | Docker Build & Push | Expand — image pushed to GHCR |
| 8 | OWASP report artifact | Workflow run → Artifacts → download `owasp-report` |

**Trigger a fresh run:** push any small change to `dev` branch.

---

### Module 3 — Docker (20%)

**Where:** Your terminal + GitHub Packages

| # | Screenshot | How to get it |
|---|------------|---------------|
| 9 | Docker build | `docker build -f docker/Dockerfile -t fixwheel-web:local .` |
| 10 | Docker images | `docker images` — show `fixwheel-web` image |
| 11 | Running container | `docker run -p 3000:3000 -e DATABASE_URL=... fixwheel-web:local` then browser at http://localhost:3000 |
| 12 | GHCR package | https://github.com/Lazy-Arslan/Fix-Wheel/pkgs/container/fix-wheel |

---

### Module 4 — Kubernetes (20%)

**Where:** Terminal with Minikube

```bash
minikube start
minikube addons enable ingress metrics-server
eval $(minikube docker-env)          # Linux/Mac
# Windows: minikube docker-env | Invoke-Expression
docker build -f docker/Dockerfile -t fixwheel-web:local .
# Edit kubernetes/secret.yaml with your Supabase URLs first
export IMAGE=fixwheel-web:local      # Linux/Mac
# Windows PowerShell: $env:IMAGE="fixwheel-web:local"
cd kubernetes
bash deploy.sh                       # or apply YAML files manually on Windows
```

| # | Screenshot | Command |
|---|------------|---------|
| 13 | All pods running | `kubectl get pods -n fixwheel` |
| 14 | Services | `kubectl get svc -n fixwheel` |
| 15 | Ingress | `kubectl get ingress -n fixwheel` |
| 16 | Deployment details | `kubectl describe deployment fixwheel-web -n fixwheel` |
| 17 | HPA scaling | `kubectl get hpa -n fixwheel` then `kubectl scale deployment fixwheel-web -n fixwheel --replicas=4` |
| 18 | Health endpoint | `curl http://$(minikube ip)/api/health` or browser |

---

### Module 5 — Terraform (15%)

**Where:** `terraform/` folder + AWS Console (if using cloud)

| # | Screenshot | How to get it |
|---|------------|---------------|
| 19 | Terraform plan | `cd terraform && terraform init && terraform plan` |
| 20 | Terraform apply | `terraform apply` — show EC2 created |
| 21 | AWS EC2 instance | AWS Console → EC2 → Instances |
| 22 | Security group rules | AWS Console → EC2 → Security Groups |

*For local-only demo without AWS cost, show `terraform plan` output and explain the `.tf` files.*

---

### Module 6 — Ansible (15%)

**Where:** Terminal after Terraform (or local Ubuntu VM)

```bash
cd ansible
# Edit inventory.ini with your server IP
ansible-playbook -i inventory.ini site.yml
```

| # | Screenshot | How to get it |
|---|------------|---------------|
| 23 | Playbook execution | Terminal showing Ansible TASK ok/changed |
| 24 | Docker installed | SSH to server → `docker --version` |
| 25 | kubectl / minikube | SSH → `kubectl version` and `minikube status` |

---

### Module 7 — Monitoring & Logging (15%)

**Where:** `monitoring/` + Grafana

```bash
cd monitoring
bash deploy-monitoring.sh
kubectl port-forward -n monitoring svc/grafana 3001:3000
kubectl port-forward -n monitoring svc/prometheus 9090:9090
```

| # | Screenshot | How to get it |
|---|------------|---------------|
| 26 | Monitoring pods | `kubectl get pods -n monitoring` |
| 27 | Grafana login | http://localhost:3001 (admin / changeme-in-production) |
| 28 | Grafana dashboard | Add Prometheus datasource → browse metrics |
| 29 | Prometheus targets | http://localhost:9090/targets — show UP targets |
| 30 | Alert rules | http://localhost:9090/alerts |

---

### Module 8 — DevSecOps Security (20%)

**Where:** GitHub Actions + terminal

| # | Screenshot | How to get it |
|---|------------|---------------|
| 31 | Trivy FS scan | Actions → Security Scans job log |
| 32 | Trivy image scan | Actions → Docker Build job log |
| 33 | K8s manifest scan | Actions → Kubernetes manifest scan job |
| 34 | Local Trivy scan | `trivy fs --severity HIGH,CRITICAL .` |
| 35 | RBAC / Secrets | `kubectl get secrets,configmap,sa -n fixwheel` |

---

## 5-Minute Live Demo Script (for instructor)

1. **Open** https://fixwheel-black.vercel.app — "This is our 3-tier vehicle maintenance app."
2. **Open** https://github.com/Lazy-Arslan/Fix-Wheel — show repo structure and branches.
3. **Open** https://github.com/Lazy-Arslan/Fix-Wheel/actions — show pipeline running/passing.
4. **Terminal:** `kubectl get pods,svc,hpa -n fixwheel` — show K8s deployment.
5. **Terminal:** `curl http://$(minikube ip)/api/health` — show `{"status":"ok"}`.
6. **Browser:** Grafana dashboard — show monitoring.
7. **Terminal:** `kubectl scale deployment fixwheel-web -n fixwheel --replicas=4` — show HPA/scaling.

---

## Presentation Slide Suggestions

1. Title + team name
2. Architecture diagram (from `docs/ARCHITECTURE.md`)
3. CI/CD flow (from `docs/CI_CD_WORKFLOW.md`)
4. Screenshots collage (Modules 1–8)
5. Live demo (links above)
6. Security summary (`docs/SECURITY_REPORT.md`)
7. Monitoring summary (`docs/MONITORING_REPORT.md`)
8. Q&A

---

## Before the Presentation

- [ ] Push all branches: `main`, `dev`, `feature/security`
- [ ] Run pipeline once so Actions shows green
- [ ] Start Minikube and deploy app + monitoring
- [ ] Update `kubernetes/secret.yaml` with real Supabase URLs (do not commit secrets)
- [ ] Take all screenshots from checklist above
- [ ] Fill in `docs/SECURITY_REPORT.md` and `docs/MONITORING_REPORT.md`
