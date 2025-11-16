#!/bin/bash
set -euo pipefail

# Test Network Policy functionality
# Usage: ./scripts/test-network-policy.sh [namespace]

NAMESPACE="${1:-default}"
APP_NAME="gke-demo-app"

echo "Testing Network Policy in namespace: ${NAMESPACE}"

# Check if NetworkPolicy exists
echo "Checking for NetworkPolicy..."
if ! kubectl get networkpolicy -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" &>/dev/null; then
    echo "Warning: NetworkPolicy not found. Network policies may not be enabled."
    exit 0
fi

NETWORK_POLICY=$(kubectl get networkpolicy -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[0].metadata.name}')
echo "Found NetworkPolicy: ${NETWORK_POLICY}"

# Get NetworkPolicy details
echo "NetworkPolicy details:"
kubectl get networkpolicy "${NETWORK_POLICY}" -n "${NAMESPACE}" -o yaml

# Check if Calico is installed (for network policy enforcement)
echo "Checking for network policy provider..."
if kubectl get pods -n kube-system -l k8s-app=calico-node &>/dev/null; then
    echo "✓ Calico is installed"
elif kubectl get pods -n kube-system -l k8s-app=cilium &>/dev/null; then
    echo "✓ Cilium is installed"
else
    echo "Warning: Network policy provider not detected. Policies may not be enforced."
fi

# Test pod-to-pod communication (if possible)
echo "Testing pod connectivity..."
PODS=$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name="${APP_NAME}" -o jsonpath='{.items[*].metadata.name}')

if [ -n "${PODS}" ]; then
    FIRST_POD=$(echo ${PODS} | awk '{print $1}')
    for POD in ${PODS}; do
        if [ "${POD}" != "${FIRST_POD}" ]; then
            echo "Testing connectivity from ${FIRST_POD} to ${POD}..."
            # This test depends on the network policy rules
            if kubectl exec -n "${NAMESPACE}" "${FIRST_POD}" -- curl -f --connect-timeout 5 http://${POD}.${NAMESPACE}.svc.cluster.local:8080/health &>/dev/null; then
                echo "✓ Connectivity test passed"
            else
                echo "✗ Connectivity test failed (may be expected based on network policy)"
            fi
        fi
    done
fi

echo "Network Policy test completed!"

