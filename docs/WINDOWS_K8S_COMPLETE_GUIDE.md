# Complete Windows Guide — Kubernetes + Prometheus + Grafana

**For beginners.** Follow every step in order. Total time: about **1.5–2 hours** first time.

This guide deploys:
1. FixWheel app on **Kubernetes (Minikube)**
2. **Prometheus** (metrics)
3. **Grafana** (dashboards)
4. **Loki** (logs)

---

## What you will show your instructor

| Demo | URL / Command |
|------|----------------|
| App on Kubernetes | http://localhost:8080 |
| Health check | http://localhost:8080/api/health |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3001 |
| Running pods | `kubectl get pods -n fixwheel` |
| Scaling (HPA) | `kubectl get hpa -n fixwheel` |

---

## PART 0 — Before you start

### You need

| Item | Why |
|------|-----|
| Windows 10/11 | Your PC |
| Internet | Download tools + pull Docker image |
| 8 GB+ RAM free | Minikube needs memory |
| Supabase database URLs | Same as `web/.env.local` (see `DATABASE_SETUP.md`) |
| GitHub account | Image is on GHCR |

### Get your Supabase URLs

1. Open [https://supabase.com](https://supabase.com) → your project
2. **Project Settings → Database → Connection string**
3. Copy **Transaction pooler** (port 6543) → this is `DATABASE_URL`
4. Copy **Direct connection** (port 5432) → this is `DIRECT_URL`
5. Keep these private — **never commit them to GitHub**

---

## PART 1 — Install tools (one time only)

Open **PowerShell as Administrator** (right-click → Run as administrator).

### Step 1.1 — Install Chocolatey (package manager)

Paste this entire block and press Enter:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

Close and reopen PowerShell as Administrator.

### Step 1.2 — Install kubectl, Minikube, and Docker Desktop

```powershell
choco install kubernetes-cli minikube docker-desktop -y
```

**Restart your computer** after Docker Desktop installs.

### Step 1.3 — Start Docker Desktop

1. Open **Docker Desktop** from Start menu
2. Wait until it says **"Docker Desktop is running"** (whale icon in system tray)
3. If asked, enable WSL 2 backend (recommended)

### Step 1.4 — Verify installations

Open a **normal** PowerShell (not admin):

```powershell
kubectl version --client
minikube version
docker --version
```

You should see version numbers for all three. If `docker` fails, Docker Desktop is not running.

---

## PART 2 — Start Minikube (your local Kubernetes cluster)

### Step 2.1 — Start the cluster

```powershell
minikube start --driver=docker --cpus=4 --memory=6144
```

This takes 5–10 minutes the first time. Wait until you see **"Done! kubectl is now configured"**.

### Step 2.2 — Enable required addons

```powershell
minikube addons enable ingress
minikube addons enable metrics-server
```

`metrics-server` is required for **HPA scaling demo**.

### Step 2.3 — Verify cluster works

```powershell
kubectl get nodes
```

Expected output: one node named `minikube` with status **Ready**.

---

## PART 3 — Make GitHub Container image pullable

Your CI pushes the Docker image to **GitHub Container Registry (GHCR)**.

### Step 3.1 — Make the package public (easiest)

1. Open: https://github.com/Lazy-Arslan/Fix-Wheel/pkgs/container/fix-wheel
2. Click **Package settings** (right side)
3. Scroll to **Danger Zone** → **Change visibility** → **Public**
4. Confirm

> If you cannot make it public, see **Appendix A** (private image login).

### Step 3.2 — Confirm image exists

After your GitHub Actions **Docker Build & Push** job is green, the image tag `latest` exists at:

`ghcr.io/lazy-arslan/fix-wheel:latest`

---

## PART 4 — Configure database secret for Kubernetes

The app needs your Supabase database. We create a secret **on your PC only** (not in Git).

### Step 4.1 — Open project folder

```powershell
cd D:\FixWheelApp
```

(Use your actual path if different.)

### Step 4.2 — Create the secret

Replace the two URL strings with **your real Supabase values**:

```powershell
.\kubernetes\create-db-secret.ps1 `
  -DatabaseUrl "postgresql://postgres.xxxx:YOUR_PASSWORD@aws-0-ap-southeast-1.pooler.supabase.com:6543/postgres?pgbouncer=true" `
  -DirectUrl "postgresql://postgres.xxxx:YOUR_PASSWORD@aws-0-ap-southeast-1.pooler.supabase.com:5432/postgres"
```

If you get an execution policy error:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Then run the command again.

---

## PART 5 — Deploy FixWheel to Kubernetes

### Step 5.1 — Deploy

```powershell
cd D:\FixWheelApp
.\kubernetes\deploy.ps1 -Image "ghcr.io/lazy-arslan/fix-wheel:latest"
```

Wait until you see **"deployment fixwheel-web successfully rolled out"**.

### Step 5.2 — Check pods are running

```powershell
kubectl get pods -n fixwheel
```

**Screenshot this for your lab report.**

Expected: 2 pods, both **Running**, READY **1/1**.

If pods show **ImagePullBackOff**:
- Make GHCR package public (Part 3), OR
- See Appendix A

If pods show **CrashLoopBackOff**:
- Database secret is wrong — redo Part 4 with correct Supabase URLs

```powershell
kubectl logs -n fixwheel -l app=fixwheel-web --tail=50
```

### Step 5.3 — Open the app in browser

Open a **new PowerShell window** and keep it running:

```powershell
kubectl port-forward -n fixwheel svc/fixwheel-web 8080:80
```

You should see: `Forwarding from 127.0.0.1:8080 -> 3000`

Open in browser:
- **App:** http://localhost:8080
- **Health:** http://localhost:8080/api/health → should show `{"status":"ok","service":"fixwheel-web"}`

**Screenshot both for your lab report.**

### Step 5.4 — Show all Kubernetes resources

```powershell
kubectl get all -n fixwheel
kubectl get ingress -n fixwheel
kubectl get hpa -n fixwheel
```

**Screenshot each command.**

### Step 5.5 — Scaling demo (important for sir)

```powershell
kubectl scale deployment fixwheel-web -n fixwheel --replicas=4
kubectl get pods -n fixwheel -w
```

Watch pods increase to 4. Press `Ctrl+C` to stop watching.

```powershell
kubectl get hpa -n fixwheel
```

**Screenshot HPA and 4 running pods.**

Scale back down:

```powershell
kubectl scale deployment fixwheel-web -n fixwheel --replicas=2
```

---

## PART 6 — Deploy Prometheus + Grafana + Loki

### Step 6.1 — Deploy monitoring stack

In PowerShell (project root):

```powershell
cd D:\FixWheelApp
.\monitoring\deploy-monitoring.ps1
```

Wait ~30 seconds, then check:

```powershell
kubectl get pods -n monitoring
```

**Screenshot this.** You should see pods for `prometheus`, `grafana`, and `loki` in **Running** state.

If any pod is not Running:

```powershell
kubectl describe pod -n monitoring <pod-name>
```

---

## PART 7 — Open Grafana (dashboards)

Grafana runs **inside** Kubernetes. You access it via port-forward on your PC.

### Step 7.1 — Start Grafana port-forward

Open a **new PowerShell window** (keep it open):

```powershell
kubectl port-forward -n monitoring svc/grafana 3001:3000
```

### Step 7.2 — Login to Grafana

1. Open browser: **http://localhost:3001**
2. Username: `admin`
3. Password: `changeme-in-production`

**Screenshot the Grafana home page.**

### Step 7.3 — Confirm Prometheus datasource

1. Click **☰ menu** (top left) → **Connections** → **Data sources**
2. You should see **Prometheus** (already configured)
3. Click **Prometheus** → **Save & test** → should say "Successfully queried"

**Screenshot the successful test.**

### Step 7.4 — View metrics (simple dashboard)

1. **☰** → **Explore**
2. Top dropdown: select **Prometheus**
3. In the query box type: `up`
4. Click **Run query**

You should see a graph. **Screenshot this.**

### Step 7.5 — Import Kubernetes dashboard (optional but impressive)

1. **☰** → **Dashboards** → **New** → **Import**
2. Enter dashboard ID: **315** (Kubernetes cluster monitoring)
3. Click **Load** → select **Prometheus** datasource → **Import**

**Screenshot the dashboard.**

---

## PART 8 — Open Prometheus (metrics & alerts)

### Step 8.1 — Start Prometheus port-forward

Open another **new PowerShell window**:

```powershell
kubectl port-forward -n monitoring svc/prometheus 9090:9090
```

### Step 8.2 — Open Prometheus UI

Browser: **http://localhost:9090**

### Step 8.3 — Check targets

1. Click **Status** → **Targets**
2. Screenshot any targets listed

### Step 8.4 — Check alerts

1. Click **Alerts**
2. You should see rules like `FixWheelPodDown`, `HighCPUUsage`

**Screenshot the Alerts page.**

### Step 8.5 — Run a sample query

1. Go to **Graph** tab
2. Query: `up`
3. Click **Execute**

**Screenshot the result.**

---

## PART 9 — How many PowerShell windows to keep open

During the live demo for your instructor, you need **3 windows** running:

| Window | Command | Opens |
|--------|---------|-------|
| 1 | `kubectl port-forward -n fixwheel svc/fixwheel-web 8080:80` | App http://localhost:8080 |
| 2 | `kubectl port-forward -n monitoring svc/grafana 3001:3000` | Grafana http://localhost:3001 |
| 3 | `kubectl port-forward -n monitoring svc/prometheus 9090:9090` | Prometheus http://localhost:9090 |

Minimize them — do not close while demoing.

---

## PART 10 — 10-minute live demo script for sir

Read this while showing your screen:

1. **GitHub Actions** — https://github.com/Lazy-Arslan/Fix-Wheel/actions  
   *"Pipeline runs automatically on every push: build, security scan, Docker push."*

2. **GHCR image** — https://github.com/Lazy-Arslan/Fix-Wheel/pkgs/container/fix-wheel  
   *"Container image stored in GitHub Container Registry."*

3. **Terminal** — `kubectl get pods -n fixwheel`  
   *"Application deployed on Kubernetes with 2 replicas."*

4. **Browser** — http://localhost:8080  
   *"3-tier web app running inside Kubernetes pods."*

5. **Browser** — http://localhost:8080/api/health  
   *"Health endpoint for monitoring probes."*

6. **Terminal** — `kubectl get hpa -n fixwheel` then scale to 4 replicas  
   *"Horizontal Pod Autoscaler and manual scaling demo."*

7. **Browser** — http://localhost:3001 (Grafana)  
   *"Grafana visualizes metrics from Prometheus."*

8. **Browser** — http://localhost:9090/alerts  
   *"Prometheus alert rules for pod health and resource usage."*

9. **Repo structure** — show `kubernetes/`, `monitoring/`, `docker/`, `.github/workflows/`  
   *"Complete DevOps folder structure as per lab requirements."*

---

## PART 11 — Screenshots checklist (save these for submission)

- [ ] `kubectl get nodes`
- [ ] `kubectl get pods -n fixwheel`
- [ ] `kubectl get svc,ingress,hpa -n fixwheel`
- [ ] Browser: http://localhost:8080 (app home)
- [ ] Browser: http://localhost:8080/api/health
- [ ] `kubectl get pods -n fixwheel` with 4 replicas (scaling)
- [ ] `kubectl get pods -n monitoring`
- [ ] Grafana login page / home
- [ ] Grafana → Prometheus datasource test OK
- [ ] Grafana Explore with `up` query
- [ ] Prometheus → Targets page
- [ ] Prometheus → Alerts page
- [ ] GitHub Actions all green
- [ ] GHCR package page

---

## PART 12 — Fill in lab reports

Open these files and fill in dates + screenshot references:

- `docs/SECURITY_REPORT.md` — write "Trivy + OWASP passed in GitHub Actions on [date]"
- `docs/MONITORING_REPORT.md` — write "Prometheus + Grafana deployed on Minikube on [date]"

---

## Troubleshooting

### `minikube start` fails

```powershell
minikube delete
minikube start --driver=docker --cpus=2 --memory=4096
```

Ensure Docker Desktop is running.

### `ImagePullBackOff`

Image cannot be downloaded. Fix:
1. Make GHCR package **public** (Part 3), wait 2 minutes
2. Restart pods:

```powershell
kubectl rollout restart deployment/fixwheel-web -n fixwheel
```

### `CrashLoopBackOff`

App starts but crashes (usually database). Check logs:

```powershell
kubectl logs -n fixwheel -l app=fixwheel-web --tail=100
```

Recreate secret with correct Supabase URLs (Part 4).

### Port-forward says "address already in use"

Another program uses that port. Use a different port:

```powershell
kubectl port-forward -n fixwheel svc/fixwheel-web 8888:80
```

Then open http://localhost:8888

### Grafana password does not work

Default is in `monitoring/grafana/grafana.yaml`: `changeme-in-production`

### HPA shows `<unknown>`

Metrics server not ready. Wait 2 minutes or run:

```powershell
minikube addons enable metrics-server
kubectl get apiservices | findstr metrics
```

### `execution policy` blocks `.ps1` scripts

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

---

## Appendix A — Private GHCR image (if you cannot make package public)

1. GitHub → **Settings** → **Developer settings** → **Personal access tokens** → **Generate token**
2. Scopes: `read:packages`
3. Run:

```powershell
kubectl create secret docker-registry ghcr-login `
  --namespace fixwheel `
  --docker-server=ghcr.io `
  --docker-username=Lazy-Arslan `
  --docker-password=YOUR_TOKEN_HERE
```

4. Edit `kubernetes/deployment.yaml` — add under `spec.template.spec`:

```yaml
      imagePullSecrets:
        - name: ghcr-login
```

5. Redeploy: `.\kubernetes\deploy.ps1`

---

## Appendix B — Optional: GitHub Actions auto-deploy to your cluster

Only if you want the **Deploy** job in CI to work (not required for lab demo).

1. After Minikube is running:

```powershell
kubectl config view --raw | Out-File -Encoding utf8 kubeconfig-raw.txt
```

2. Base64 encode (PowerShell):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\kubeconfig-raw.txt"))
```

3. GitHub repo → **Settings** → **Secrets and variables** → **Actions** → **New secret**
   - Name: `KUBE_CONFIG`
   - Value: paste the base64 string

4. Delete `kubeconfig-raw.txt` from your PC (contains cluster credentials)

> Note: This only works while Minikube is running on your PC. For a real lab, local demo + screenshots is enough.

---

## Appendix C — Stop everything when done

```powershell
# Stop port-forwards: close those PowerShell windows (or Ctrl+C)

# Stop Minikube (frees RAM)
minikube stop

# Delete entire cluster (clean slate)
minikube delete
```

---

## Quick reference — copy/paste commands

```powershell
# Start cluster
minikube start --driver=docker --cpus=4 --memory=6144
minikube addons enable ingress metrics-server

# Deploy app
cd D:\FixWheelApp
.\kubernetes\create-db-secret.ps1 -DatabaseUrl "YOUR_URL" -DirectUrl "YOUR_DIRECT_URL"
.\kubernetes\deploy.ps1 -Image "ghcr.io/lazy-arslan/fix-wheel:latest"

# Deploy monitoring
.\monitoring\deploy-monitoring.ps1

# Port forwards (3 separate windows)
kubectl port-forward -n fixwheel svc/fixwheel-web 8080:80
kubectl port-forward -n monitoring svc/grafana 3001:3000
kubectl port-forward -n monitoring svc/prometheus 9090:9090

# Status checks
kubectl get pods -n fixwheel
kubectl get pods -n monitoring
kubectl get hpa -n fixwheel
```

---

**You are done when:** app opens at localhost:8080, Grafana at localhost:3001, Prometheus at localhost:9090, and you have all screenshots saved.
