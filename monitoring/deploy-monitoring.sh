#!/usr/bin/env bash
set -euo pipefail

kubectl apply -f prometheus/prometheus.yaml
kubectl apply -f prometheus/alerts.yaml
kubectl apply -f grafana/grafana.yaml
kubectl apply -f loki/loki.yaml

echo "Monitoring stack deployed in 'monitoring' namespace"
kubectl get pods -n monitoring
