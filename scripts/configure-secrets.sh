#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 || ! -r $2 ]]; then
    echo "Usage: $0 DEDICATED_KUBECONFIG GITOPS_PRIVATE_KEY" >&2
    exit 2
fi

export KUBECONFIG="$1"
if [[ "$(kubectl config current-context)" != final-devops ]]; then
    echo "Use the final-devops context in the dedicated kubeconfig." >&2
    exit 2
fi

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
secret_arn=$(terraform -chdir="$repo" output -raw master_secret_arn)
kubectl -n jenkins create secret generic gitops-deploy-key \
    --from-file="private-key=$2" --dry-run=client -o yaml |
    kubectl apply --server-side -f -

if ! kubectl -n django get secret django-secrets --ignore-not-found -o name | grep -q .; then
    aws secretsmanager get-secret-value --region us-west-2 --secret-id "$secret_arn" \
        --query SecretString --output text |
        python3 -c '
import json
import secrets
import sys

credentials = json.load(sys.stdin)
json.dump({
    "apiVersion": "v1",
    "kind": "Secret",
    "metadata": {"name": "django-secrets", "namespace": "django"},
    "stringData": {
        "DJANGO_SECRET_KEY": secrets.token_urlsafe(48),
        "POSTGRES_USER": credentials["username"],
        "POSTGRES_PASSWORD": credentials["password"],
    },
}, sys.stdout)
' | kubectl create -f -
fi
