#!/bin/bash
set -euo pipefail

# Test GKE Control Plane features
# Usage: ./scripts/test-control-plane.sh

echo "Testing GKE Control Plane features..."

# Check cluster info
echo "=== Cluster Information ==="
kubectl cluster-info

# Check nodes
echo ""
echo "=== Node Information ==="
kubectl get nodes -o wide

# Check node labels
echo ""
echo "=== Node Labels ==="
kubectl get nodes --show-labels

# Check API server version
echo ""
echo "=== Kubernetes Version ==="
kubectl version --short

# Check cluster addons
echo ""
echo "=== Checking Cluster Addons ==="
if kubectl get deployment -n kube-system metrics-server &>/dev/null; then
    echo "✓ Metrics Server is installed"
else
    echo "✗ Metrics Server is not installed"
fi

if kubectl get deployment -n kube-system kube-dns &>/dev/null || kubectl get deployment -n kube-system coredns &>/dev/null; then
    echo "✓ DNS is installed"
else
    echo "✗ DNS is not installed"
fi

# Check network policy provider
echo ""
echo "=== Network Policy Provider ==="
if kubectl get daemonset -n kube-system calico-node &>/dev/null; then
    echo "✓ Calico is installed"
elif kubectl get daemonset -n kube-system cilium &>/dev/null; then
    echo "✓ Cilium is installed"
else
    echo "✗ Network policy provider not detected"
fi

# Check Workload Identity
echo ""
echo "=== Workload Identity ==="
if kubectl get configmap -n kube-system workload-identity-config &>/dev/null; then
    echo "✓ Workload Identity is configured"
else
    echo "Checking for Workload Identity in cluster config..."
    gcloud container clusters describe $(kubectl config current-context | cut -d'_' -f4) \
        --region $(kubectl config current-context | cut -d'_' -f3) \
        --format="value(workloadIdentityConfig.workloadPool)" 2>/dev/null && echo "✓ Workload Identity is enabled" || echo "✗ Workload Identity may not be enabled"
fi

# Check VPA (if enabled)
echo ""
echo "=== Vertical Pod Autoscaling ==="
if kubectl get deployment -n kube-system vpa-recommender &>/dev/null; then
    echo "✓ VPA is installed"
else
    echo "✗ VPA is not installed"
fi

# Check resource quotas
echo ""
echo "=== Resource Quotas ==="
kubectl get resourcequota --all-namespaces

# Check limit ranges
echo ""
echo "=== Limit Ranges ==="
kubectl get limitrange --all-namespaces

# Check RBAC
echo ""
echo "=== RBAC ==="
kubectl get clusterroles | head -5
echo "..."
kubectl get clusterrolebindings | head -5
echo "..."

# Check storage classes
echo ""
echo "=== Storage Classes ==="
kubectl get storageclass

echo ""
echo "Control Plane test completed!"

