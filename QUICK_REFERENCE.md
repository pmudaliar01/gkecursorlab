# Quick Reference Guide

## Common Commands

### Infrastructure

```bash
# Deploy infrastructure
./scripts/deploy-infrastructure.sh apply

# Plan infrastructure changes
./scripts/deploy-infrastructure.sh plan

# Destroy infrastructure
./scripts/deploy-infrastructure.sh destroy

# Using Make
make terraform-apply
make terraform-plan
make terraform-destroy
```

### Application

```bash
# Build and push image
./scripts/build-and-push-image.sh latest
# or
make push IMAGE_TAG=latest

# Deploy application
./scripts/deploy-application.sh default latest
# or
make deploy NAMESPACE=default IMAGE_TAG=latest
```

### Testing

```bash
# Run all tests
make test

# Individual tests
./scripts/test-deployment.sh default
./scripts/test-network-policy.sh default
./scripts/test-workload-identity.sh default
./scripts/test-hpa.sh default
./scripts/test-pod-security.sh default
./scripts/test-control-plane.sh
```

### Kubernetes

```bash
# Get cluster credentials
gcloud container clusters get-credentials CLUSTER_NAME --region REGION

# Check pods
kubectl get pods -n default

# Check services
kubectl get svc -n default

# Check ingress
kubectl get ingress -n default

# Check HPA
kubectl get hpa -n default

# Check network policies
kubectl get networkpolicy -n default

# Port forward to service
kubectl port-forward svc/gke-demo-app 8080:80 -n default
```

## Environment Variables

```bash
export GCP_PROJECT_ID="your-project-id"
export GCP_REGION="us-central1"
export WORKLOAD_IDENTITY_SA="sa@project.iam.gserviceaccount.com"
export GCS_BUCKET_NAME="gke-demo-terraform-state"
```

## Key Files

- **Terraform Config**: `terraform/main.tf`, `terraform/gke.tf`
- **Helm Chart**: `helm/gke-demo-app/values.yaml`
- **Application**: `app/main.py`
- **Dockerfile**: `Dockerfile`
- **CI/CD**: `.github/workflows/*.yml`

## GKE Features Demonstrated

| Feature | Location | Test Script |
|---------|----------|-------------|
| Private Cluster | `terraform/gke.tf` | N/A |
| Network Policies | `helm/.../networkpolicy.yaml` | `test-network-policy.sh` |
| Workload Identity | `terraform/iam.tf` | `test-workload-identity.sh` |
| HPA | `helm/.../hpa.yaml` | `test-hpa.sh` |
| VPA | Terraform config | `test-vpa.sh` |
| Pod Security | `helm/.../deployment.yaml` | `test-pod-security.sh` |
| Pod Disruption Budget | `helm/.../pdb.yaml` | N/A |
| Ingress | `helm/.../ingress.yaml` | N/A |

## Troubleshooting Quick Fixes

```bash
# Reset kubectl context
kubectl config get-contexts
kubectl config use-context CONTEXT_NAME

# Check cluster status
gcloud container clusters describe CLUSTER_NAME --region REGION

# View pod logs
kubectl logs -n default -l app.kubernetes.io/name=gke-demo-app

# Describe pod
kubectl describe pod POD_NAME -n default

# Check events
kubectl get events -n default --sort-by='.lastTimestamp'
```

## GitHub Actions

- **Infrastructure**: `.github/workflows/infrastructure.yml`
- **Application**: `.github/workflows/application.yml`
- **Tests**: `.github/workflows/tests.yml`

## Useful Links

- [GKE Documentation](https://cloud.google.com/kubernetes-engine/docs)
- [Kubernetes Docs](https://kubernetes.io/docs/)
- [Terraform GCP Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Helm Documentation](https://helm.sh/docs/)

