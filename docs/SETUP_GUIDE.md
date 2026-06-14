# FixWheel DevOps Lab — Setup Guide

Complete setup for the Secure Cloud-Native CI/CD Platform lab.

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Git | 2.x | [git-scm.com](https://git-scm.com) |
| Node.js | 20.x | [nodejs.org](https://nodejs.org) |
| Docker | 24+ | [docker.com](https://docker.com) |
| kubectl | 1.29+ | [kubernetes.io](https://kubernetes.io/docs/tasks/tools/) |
| Minikube | latest | [minikube.sigs.k8s.io](https://minikube.sigs.k8s.io) |
| Terraform | 1.5+ | [terraform.io](https://terraform.io) |
| Ansible | 2.15+ | [ansible.com](https://ansible.com) |

## Option A: Local Lab (VirtualBox / Ubuntu VM)

### 1. Clone repository

```bash
git clone https://github.com/Lazy-Arslan/Fix-Wheel.git
cd Fix-Wheel
```

### 2. Application setup

```bash
cd web
npm install
# Create .env.local with Supabase credentials (see DATABASE_SETUP.md)
npm run db:push
npm run dev
```

### 3. Docker

```bash
cd ..
docker build -f docker/Dockerfile -t fixwheel-web:local .
docker run -p 3000:3000 -e DATABASE_URL="..." -e DIRECT_URL="..." fixwheel-web:local
```

### 4. Minikube + Kubernetes

```bash
minikube start --cpus=4 --memory=8192
minikube addons enable ingress
minikube addons enable metrics-server

eval $(minikube docker-env)
docker build -f docker/Dockerfile -t fixwheel-web:local .

# Update kubernetes/secret.yaml with real DB URLs, then:
export IMAGE=fixwheel-web:local
cd kubernetes && bash deploy.sh
kubectl get all -n fixwheel
```

### 5. Monitoring

```bash
cd monitoring && bash deploy-monitoring.sh
kubectl port-forward -n monitoring svc/grafana 3001:3000 &
kubectl port-forward -n monitoring svc/prometheus 9090:9090 &
```

### 6. Ansible (on Ubuntu VM)

```bash
cd ansible
# Edit inventory.ini with your VM IP
ansible-playbook -i inventory.ini site.yml
```

## Option B: AWS Cloud

### 1. Terraform provision

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Set key_pair_name and allowed_ssh_cidr
terraform init
terraform plan
terraform apply
```

Note the `devops_server_public_ip` output.

### 2. SSH and verify

```bash
ssh -i your-key.pem ubuntu@<PUBLIC_IP>
docker --version
kubectl version --client
minikube version
```

### 3. Ansible configuration

```bash
cd ansible
# Set ansible_host in inventory.ini
ansible-playbook -i inventory.ini site.yml
```

### 4. Deploy app to K8s on EC2

```bash
ssh ubuntu@<PUBLIC_IP>
cd /opt/fixwheel/kubernetes
export IMAGE=ghcr.io/lazy-arslan/fix-wheel:latest
bash deploy.sh
```

## GitHub Actions Setup

1. Push repo to GitHub
2. Enable **Packages** write permission for `GITHUB_TOKEN` (Settings → Actions → General)
3. Add secrets:
   - `KUBE_CONFIG` — base64-encoded kubeconfig for deploy job
4. Optional:
   - `SONAR_TOKEN` + variable `SONAR_HOST_URL`

```bash
# Encode kubeconfig
cat ~/.kube/config | base64 -w 0
```

## Jenkins Setup (alternative)

1. Install Jenkins on Ubuntu VM
2. Install plugins: Pipeline, Docker, Kubernetes, SonarQube
3. Add credentials: `ghcr-credentials`, `kubeconfig`
4. Create pipeline job pointing to `jenkins/Jenkinsfile`

## Verification Checklist

- [ ] `npm run dev` serves app at localhost:3000
- [ ] `docker images` shows `fixwheel-web`
- [ ] `kubectl get pods -n fixwheel` shows Running pods
- [ ] `curl http://$(minikube ip)/api/health` returns `{"status":"ok"}`
- [ ] Grafana accessible on port 3001
- [ ] GitHub Actions pipeline passes on push
- [ ] `trivy fs .` runs without critical findings

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Build fails on Prisma | Set `DATABASE_URL` and `DIRECT_URL` env vars |
| Image pull error in K8s | Use `minikube docker-env` and build locally |
| Ingress not reachable | Run `minikube tunnel` or enable ingress addon |
| HPA shows unknown metrics | Enable metrics-server addon |
