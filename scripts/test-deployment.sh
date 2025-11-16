#!/bin/bash
set -euo pipefail

# Test application deployment
# Usage: ./scripts/test-deployment.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"
TIMEOUT=300
INTERVAL=10

echo "Testing deployment in namespace: ${NAMESPACE}"

# Check if namespace exists
if ! kubectl get namespace "${NAMESPACE}" &>/dev/null; then
    echo "Error: Namespace ${NAMESPACE} does not exist"
    exit 1
fi

# Wait for pods to be ready
echo "Waiting for pods to be ready..."
if ! kubectl wait --for=condition=ready pod \
    -l app.kubernetes.io/name="${APP_NAME}" \
    -n "${NAMESPACE}" \
    --timeout="${TIMEOUT}s"; then
    echo "Error: Pods did not become ready within ${TIMEOUT} seconds"
    kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}"
    exit 1
fi

# Get pod names
PODS=$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[*].metadata.name}')

if [ -z "${PODS}" ]; then
    echo "Error: No pods found for ${APP_NAME}"
    exit 1
fi

echo "Found pods: ${PODS}"

# Test health endpoint
echo "Testing health endpoint..."
for POD in ${PODS}; do
    echo "Testing pod: ${POD}"
    if kubectl exec -n "${NAMESPACE}" "${POD}" -- curl -f http://localhost:8080/health &>/dev/null; then
        echo "✓ Health check passed for ${POD}"
    else
        echo "✗ Health check failed for ${POD}"
        exit 1
    fi
done

# Test readiness endpoint
echo "Testing readiness endpoint..."
for POD in ${PODS}; do
    if kubectl exec -n "${NAMESPACE}" "${POD}" -- curl -f http://localhost:8080/ready &>/dev/null; then
        echo "✓ Readiness check passed for ${POD}"
    else
        echo "✗ Readiness check failed for ${POD}"
        exit 1
    fi
done

# Test service
echo "Testing service..."
SVC_NAME=$(kubectl get svc -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}')
if [ -z "${SVC_NAME}" ]; then
    echo "Error: Service not found"
    exit 1
fi

# Port forward and test
echo "Testing service via port-forward..."
kubectl port-forward -n "${NAMESPACE}" "svc/${SVC_NAME}" 8080:80 &
PF_PID=$!
sleep 5

if curl -f http://localhost:8080/health &>/dev/null; then
    echo "✓ Service is accessible"
else
    echo "✗ Service is not accessible"
    kill ${PF_PID} 2>/dev/null || true
    exit 1
fi

kill ${PF_PID} 2>/dev/null || true

echo "All deployment tests passed!"

