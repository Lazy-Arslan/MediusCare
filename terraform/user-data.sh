#!/bin/bash
set -euo pipefail

PROJECT="${project_name}"

apt-get update -y
apt-get upgrade -y
apt-get install -y curl git unzip apt-transport-https ca-certificates gnupg lsb-release

# Docker
curl -fsSL https://get.docker.com | sh
usermod -aG docker ubuntu

# kubectl
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.29/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.29/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-get update -y
apt-get install -y kubectl

# Minikube (local K8s for lab)
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
install minikube-linux-amd64 /usr/local/bin/minikube
rm minikube-linux-amd64

# Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

echo "FixWheel DevOps server bootstrap complete for ${PROJECT}" > /var/log/fixwheel-bootstrap.log
