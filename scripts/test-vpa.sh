#!/bin/bash
set -euo pipefail

# Test Vertical Pod Autoscaler
# Usage: ./scripts/test-vpa.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"

echo "Testing Vertical Pod Autoscaler in namespace: ${NAMESPACE}"

# Check if VPA CRD exists
if ! kubectl get crd verticalpodautoscalers.autoscaling.k8s.io &>/dev/null; then
    echo "Warning: VPA CRD not found. VPA may not be installed."
    exit 0
fi

# Check if VPA exists
VPA_NAME=$(kubectl get vpa -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -z "${VPA_NAME}" ]; then
    echo "Warning: VPA not found for ${APP_NAME}. VPA may not be configured."
    exit 0
fi

echo "Found VPA: ${VPA_NAME}"

# Get VPA details
echo "VPA details:"
kubectl get vpa "${VPA_NAME}" -n "${NAMESPACE}" -o yaml

# Check VPA recommendations
echo ""
echo "=== VPA Recommendations ==="
RECOMMENDATIONS=$(kubectl get vpa "${VPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.recommendation}' 2>/dev/null)
if [ -n "${RECOMMENDATIONS}" ]; then
    echo "VPA Recommendations:"
    kubectl get vpa "${VPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.recommendation}' | jq '.' 2>/dev/null || echo "${RECOMMENDATIONS}"
else
    echo "No recommendations available yet. VPA needs time to collect metrics."
fi

# Check VPA conditions
echo ""
echo "=== VPA Conditions ==="
kubectl get vpa "${VPA_NAME}" -n "${NAMESPACE}" -o jsonpath='{.status.conditions[*].type}' | tr ' ' '\n' | while read condition; do
    if [ -n "${condition}" ]; then
        echo "Condition: ${condition}"
    fi
done

echo ""
echo "VPA test completed!"

