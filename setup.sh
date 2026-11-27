#!/bin/bash
set -e -o pipefail

# Go to the folder containing this script (project1)
cd "$(dirname "$0")"

# Create .env only if it doesn't already exist
if [ ! -e ../.env ]; then (umask 077; cat > ../.env <<EOF
JWT_SECRET=$(openssl rand -hex 32)
HASH_SALT=$(openssl rand -hex 16)
MYSQL_PASSWORD=$(openssl rand -hex 16)
MONGO_INITDB_ROOT_PASSWORD=$(openssl rand -hex 16)
EOF
); fi

# Show the key names only
cut -d= -f1 ../.env

# Create the Secret only if it doesn't already exist
kubectl get secret app-secrets >/dev/null 2>&1 ||
  kubectl create secret generic app-secrets --from-env-file=../.env

# Replace the placeholder with this folder's path and deploy
# (/host_mnt is how Docker Desktop's Kubernetes sees your files on Linux)
sed "s|__PROJECT_DIR__|/host_mnt$(pwd)|g" k8s.yaml | kubectl apply -f -

kubectl get pods