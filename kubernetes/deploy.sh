#!/usr/bin/env bash
# Apply all FixWheel Kubernetes manifests locally (Minikube / K3s)
set -euo pipefail

IMAGE="${IMAGE:-ghcr.io/lazy-arslan/fix-wheel:latest}"

kubectl apply -f namespace.yaml
kubectl apply -f rbac.yaml
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml
kubectl apply -f pvc.yaml
export IMAGE
envsubst < deployment.yaml | kubectl apply -f -
kubectl apply -f service.yaml
kubectl apply -f ingress.yaml
kubectl apply -f hpa.yaml

echo "Deployed FixWheel with image: ${IMAGE}"
kubectl get pods,svc,ingress -n fixwheel
