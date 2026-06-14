# FixWheel — deploy to Kubernetes (Windows PowerShell)
# Run from repo root:  .\kubernetes\deploy.ps1

param(
    [string]$Image = "ghcr.io/lazy-arslan/fix-wheel:latest"
)

$ErrorActionPreference = "Stop"
$KubeDir = $PSScriptRoot

Write-Host "=== FixWheel Kubernetes Deploy ===" -ForegroundColor Cyan
Write-Host "Image: $Image"

kubectl apply -f "$KubeDir\namespace.yaml"
kubectl apply -f "$KubeDir\rbac.yaml"
kubectl apply -f "$KubeDir\configmap.yaml"
kubectl apply -f "$KubeDir\secret.yaml"
kubectl apply -f "$KubeDir\pvc.yaml"

$deployment = Get-Content "$KubeDir\deployment.yaml" -Raw
$deployment = $deployment -replace '\$\{IMAGE\}', $Image
$deployment | kubectl apply -f -

kubectl apply -f "$KubeDir\service.yaml"
kubectl apply -f "$KubeDir\ingress.yaml"
kubectl apply -f "$KubeDir\hpa.yaml"

Write-Host ""
Write-Host "Waiting for pods to start (up to 3 minutes)..." -ForegroundColor Yellow
kubectl rollout status deployment/fixwheel-web -n fixwheel --timeout=180s

Write-Host ""
Write-Host "=== Status ===" -ForegroundColor Green
kubectl get pods,svc,ingress,hpa -n fixwheel
