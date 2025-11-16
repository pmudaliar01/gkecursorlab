#!/bin/bash
set -euo pipefail

# Test Horizontal Pod Autoscaler
# Usage: ./scripts/test-hpa.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"

echo "Testing Horizontal Pod Autoscaler in namespace: ${NAMESPACE}"

# Check if HPA exists
HPA_NAME=$(kubectl get hpa -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "${HPA_NAME}" ]; then
    echo "Warning: HPA not found. Autoscaling may not be enabled."
    exit 0
fi

echo "Found HPA: ${HPA_NAME}"

# Get HPA details
echo "HPA details:"
kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o yaml

# Check current replica count
CURRENT_REPLICAS=$(kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.currentReplicas}')
MIN_REPLICAS=$(kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.spec.minReplicas}')
MAX_REPLICAS=$(kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.spec.maxReplicas}')

echo "Current replicas: ${CURRENT_REPLICAS}"
echo "Min replicas: ${MIN_REPLICAS}"
echo "Max replicas: ${MAX_REPLICAS}"

# Check if metrics are being collected
echo "Checking HPA metrics..."
kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.conditions[*].type}' | grep -q "AbleToScale" && echo "✓ HPA is able to scale" || echo "✗ HPA scaling issue detected"

# Check current CPU/Memory utilization
CPU_UTILIZATION=$(kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.currentCPUUtilizationPercentage}' 2>/dev/null || echo "N/A")
MEMORY_UTILIZATION=$(kubectl get hpa "${HPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.currentMemoryUtilizationPercentage}' 2>/dev/null || echo "N/A")

echo "Current CPU utilization: ${CPU_UTILIZATION}%"
echo "Current Memory utilization: ${MEMORY_UTILIZATION}%"

echo "HPA test completed!"

