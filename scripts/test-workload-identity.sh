#!/bin/bash
set -euo pipefail

# Test Workload Identity
# Usage: ./scripts/test-workload-identity.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"

echo "Testing Workload Identity in namespace: ${NAMESPACE}"

# Check if ServiceAccount exists
SERVICE_ACCOUNT=$(kubectl get sa -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "${SERVICE_ACCOUNT}" ]; then
    echo "Error: ServiceAccount not found"
    exit 1
fi

echo "Found ServiceAccount: ${SERVICE_ACCOUNT}"

# Check for Workload Identity annotation
echo "Checking Workload Identity annotation..."
ANNOTATION=$(kubectl get sa "${SERVICE_ACCOUNT}" -n "${NAMESPACE}" -o jsonpath='{.metadata.annotations.iam\.gke\.io/gcp-service-account}' 2>/dev/null)

if [ -n "${ANNOTATION}" ]; then
    echo "✓ Workload Identity annotation found: ${ANNOTATION}"
else
    echo "Warning: Workload Identity annotation not found"
fi

# Get a pod to test
POD=$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "${POD}" ]; then
    echo "Error: No pods found"
    exit 1
fi

echo "Testing Workload Identity from pod: ${POD}"

# Test if the pod can access GCP services using Workload Identity
echo "Attempting to access GCP metadata server..."
if kubectl exec -n "${NAMESPACE}" "${POD}" -- curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/email &>/dev/null; then
    GCP_SA_EMAIL=$(kubectl exec -n "${NAMESPACE}" "${POD}" -- curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/email)
    echo "✓ Pod can access GCP metadata server"
    echo "  Service Account Email: ${GCP_SA_EMAIL}"
    
    if [ "${GCP_SA_EMAIL}" == "${ANNOTATION}" ]; then
        echo "✓ Workload Identity is correctly configured"
    else
        echo "Warning: Service account email mismatch"
    fi
else
    echo "✗ Pod cannot access GCP metadata server"
    exit 1
fi

# Test token access
echo "Testing token access..."
if kubectl exec -n "${NAMESPACE}" "${POD}" -- curl -s -H "Metadata-Flavor: Google" "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token" &>/dev/null; then
    echo "✓ Pod can retrieve access tokens"
else
    echo "✗ Pod cannot retrieve access tokens"
    exit 1
fi

echo "Workload Identity test completed successfully!"

