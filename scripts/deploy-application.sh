#!/bin/bash
set -euo pipefail

# Deploy application to GKE using Helm
# Usage: ./scripts/deploy-application.sh [namespace] [image-tag]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
HELM_DIR="${PROJECT_ROOT}/helm/gke-demo-app"

NAMESPACE="${1:-default}"
IMAGE_TAG="${2:-latest}"
PROJECT_ID="${GCP_PROJECT_ID:-}"
GCR_REGISTRY="gcr.io"
IMAGE_NAME="gke-demo-app"

if [ -z "${PROJECT_ID}" ]; then
    echo "Error: GCP_PROJECT_ID environment variable is not set"
    exit 1
fi

# Check if kubectl is configured
if ! kubectl cluster-info &>/dev/null; then
    echo "Error: kubectl is not configured. Please get cluster credentials first."
    echo "Run: gcloud container clusters get-credentials <cluster-name> --region <region>"
    exit 1
fi

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo "Error: Helm is not installed. Please install Helm first."
    exit 1
fi

# Create namespace if it doesn't exist
echo "Creating namespace ${NAMESPACE} if it doesn't exist..."
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

# Update Helm values
echo "Deploying application to namespace ${NAMESPACE}..."
cd "${HELM_DIR}"

helm upgrade --install gke-demo-app . \
    --namespace "${NAMESPACE}" \
    --set image.repository="${GCR_REGISTRY}/${PROJECT_ID}/${IMAGE_NAME}" \
    --set image.tag="${IMAGE_TAG}" \
    --set serviceAccount.annotations."iam\.gke\.io/gcp-service-account"="${WORKLOAD_IDENTITY_SA:-}" \
    --wait \
    --timeout 5m

echo "Application deployed successfully!"
echo ""
echo "To check the status:"
echo "  kubectl get pods -n ${NAMESPACE}"
echo "  kubectl get svc -n ${NAMESPACE}"
echo "  kubectl get ingress -n ${NAMESPACE}"

