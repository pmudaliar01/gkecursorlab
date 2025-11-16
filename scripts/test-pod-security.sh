#!/bin/bash
set -euo pipefail

# Test Pod Security features
# Usage: ./scripts/test-pod-security.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"

echo "Testing Pod Security in namespace: ${NAMESPACE}"

# Get deployment
DEPLOYMENT=$(kubectl get deployment -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "${DEPLOYMENT}" ]; then
    echo "Error: Deployment not found"
    exit 1
fi

echo "Found Deployment: ${DEPLOYMENT}"

# Check security context
echo ""
echo "=== Pod Security Context ==="
kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.securityContext}' | jq '.' 2>/dev/null || \
kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o yaml | grep -A 10 "securityContext"

# Check container security context
echo ""
echo "=== Container Security Context ==="
kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.containers[0].securityContext}' | jq '.' 2>/dev/null || \
kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o yaml | grep -A 10 "securityContext" | head -20

# Check if running as non-root
echo ""
echo "=== Running as Non-Root ==="
RUN_AS_USER=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.securityContext.runAsUser}' 2>/dev/null)
if [ -n "${RUN_AS_USER}" ] && [ "${RUN_AS_USER}" != "0" ]; then
    echo "✓ Running as non-root user (UID: ${RUN_AS_USER})"
else
    echo "✗ Running as root or user not specified"
fi

# Check read-only root filesystem
echo ""
echo "=== Read-Only Root Filesystem ==="
READ_ONLY=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}' 2>/dev/null)
if [ "${READ_ONLY}" == "true" ]; then
    echo "✓ Read-only root filesystem is enabled"
else
    echo "✗ Read-only root filesystem is not enabled"
fi

# Check capabilities
echo ""
echo "=== Capabilities ==="
CAPABILITIES=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.containers[0].securityContext.capabilities.drop[*]}' 2>/dev/null)
if echo "${CAPABILITIES}" | grep -q "ALL"; then
    echo "✓ All capabilities are dropped"
else
    echo "Capabilities: ${CAPABILITIES}"
fi

# Check service account
echo ""
echo "=== Service Account ==="
SERVICE_ACCOUNT=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.serviceAccountName}' 2>/dev/null)
echo "Service Account: ${SERVICE_ACCOUNT}"

# Check image pull policy
echo ""
echo "=== Image Pull Policy ==="
IMAGE_PULL_POLICY=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o jsonpath='{.spec.template.spec.containers[0].imagePullPolicy}' 2>/dev/null)
echo "Image Pull Policy: ${IMAGE_PULL_POLICY}"

# Check if pods are actually running with these settings
echo ""
echo "=== Running Pod Security Check ==="
POD=$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "${POD}" ]; then
    echo "Checking pod: ${POD}"
    kubectl get pod "${POD}" -n "${NAMESPACE}" -o jsonpath='{.spec.securityContext}' | jq '.' 2>/dev/null || echo "Pod security context retrieved"
fi

echo ""
echo "Pod Security test completed!"

