# FixWheel — deploy Prometheus, Grafana, Loki (Windows PowerShell)
# Run from repo root:  .\monitoring\deploy-monitoring.ps1

$ErrorActionPreference = "Stop"
$MonDir = $PSScriptRoot

Write-Host "=== FixWheel Monitoring Stack ===" -ForegroundColor Cyan

kubectl apply -f "$MonDir\prometheus\prometheus.yaml"
kubectl apply -f "$MonDir\prometheus\alerts.yaml"
kubectl apply -f "$MonDir\grafana\grafana.yaml"
kubectl apply -f "$MonDir\loki\loki.yaml"

Write-Host ""
Write-Host "Waiting for monitoring pods..." -ForegroundColor Yellow
Start-Sleep -Seconds 15
kubectl get pods -n monitoring

Write-Host ""
Write-Host "Next steps (open TWO new PowerShell windows):" -ForegroundColor Green
Write-Host "  kubectl port-forward -n monitoring svc/grafana 3001:3000"
Write-Host "  kubectl port-forward -n monitoring svc/prometheus 9090:9090"
Write-Host ""
Write-Host "Grafana:    http://localhost:3001  (admin / changeme-in-production)"
Write-Host "Prometheus: http://localhost:9090"
