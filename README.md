# GKE Advanced Features Demo

A comprehensive demonstration project showcasing advanced Google Kubernetes Engine (GKE) features including networking, security, autoscaling, and workload identity. This project includes infrastructure as code (Terraform), application deployment (Helm), CI/CD pipelines (GitHub Actions), and comprehensive test suites.

## 🎯 Project Overview

This project demonstrates:

- **Advanced GKE Networking**: Private clusters, VPC-native networking, Network Policies, Cloud NAT
- **Security Features**: Workload Identity, Pod Security Policies, Shielded Nodes, Binary Authorization
- **Autoscaling**: Horizontal Pod Autoscaler (HPA), Vertical Pod Autoscaler (VPA), Cluster Autoscaling
- **Infrastructure as Code**: Terraform for GKE cluster provisioning
- **Application Deployment**: Helm charts with production-ready configurations
- **CI/CD**: GitHub Actions workflows for automated deployment and testing
- **Testing**: Comprehensive test scripts for validating GKE features

## 📁 Project Structure

```
gke-advanced-demo/
├── app/                    # Sample Python Flask application
│   ├── main.py            # Application code
│   └── requirements.txt   # Python dependencies
├── helm/                  # Helm charts
│   └── gke-demo-app/     # Application Helm chart
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/    # Kubernetes manifests
├── terraform/            # Infrastructure as Code
│   ├── main.tf           # Main Terraform configuration
│   ├── variables.tf      # Variable definitions
│   ├── network.tf        # VPC and networking
│   ├── gke.tf            # GKE cluster configuration
│   ├── iam.tf            # IAM and service accounts
│   └── outputs.tf        # Terraform outputs
├── scripts/              # Deployment and test scripts
│   ├── deploy-infrastructure.sh
│   ├── deploy-application.sh
│   ├── build-and-push-image.sh
│   └── test-*.sh         # Various test scripts
├── .github/
│   └── workflows/        # GitHub Actions workflows
│       ├── infrastructure.yml
│       ├── application.yml
│       └── tests.yml
├── Dockerfile            # Container image definition
└── README.md            # This file
```

## 🚀 Quick Start

### Prerequisites

1. **Google Cloud Platform Account**
   - Active GCP project with billing enabled
   - Required APIs enabled (see below)

2. **Local Tools**
   - `gcloud` CLI installed and authenticated
   - `kubectl` installed
   - `terraform` >= 1.0
   - `helm` >= 3.0
   - `docker` for building images

3. **GCP APIs**
   ```bash
   gcloud services enable \
     container.googleapis.com \
     compute.googleapis.com \
     iam.googleapis.com \
     cloudresourcemanager.googleapis.com \
     artifactregistry.googleapis.com
   ```

### Setup

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd gke-advanced-demo
   ```

2. **Configure Terraform**
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your GCP project details
   ```

3. **Create GCS bucket for Terraform state** (if using remote state)
   ```bash
   gsutil mb gs://gke-demo-terraform-state
   gsutil versioning set on gs://gke-demo-terraform-state
   ```

4. **Deploy Infrastructure**
   ```bash
   export GCP_PROJECT_ID="your-project-id"
   export GCP_REGION="us-central1"
   ./scripts/deploy-infrastructure.sh plan
   ./scripts/deploy-infrastructure.sh apply
   ```

5. **Build and Push Docker Image**
   ```bash
   export GCP_PROJECT_ID="your-project-id"
   ./scripts/build-and-push-image.sh latest
   ```

6. **Deploy Application**
   ```bash
   export GCP_PROJECT_ID="your-project-id"
   export WORKLOAD_IDENTITY_SA="your-sa@gcp-project.iam.gserviceaccount.com"
   ./scripts/deploy-application.sh default latest
   ```

## 🔧 Advanced Features Explained

### 1. Private GKE Cluster

The cluster is configured as a private cluster with:
- Private nodes (no external IPs)
- Private endpoint (optional, for enhanced security)
- Cloud NAT for outbound internet access
- Master authorized networks for secure API access

**Key Files:**
- `terraform/gke.tf` - Cluster configuration
- `terraform/network.tf` - NAT and networking setup

### 2. Network Policies

Kubernetes Network Policies are enabled using Calico to control pod-to-pod communication.

**Key Files:**
- `helm/gke-demo-app/templates/networkpolicy.yaml` - Network policy definition
- `scripts/test-network-policy.sh` - Network policy testing

### 3. Workload Identity

Workload Identity allows pods to authenticate to GCP services without service account keys.

**Setup:**
1. Create a GCP service account
2. Bind it to Kubernetes service account
3. Annotate the KSA with the GSA email

**Key Files:**
- `terraform/iam.tf` - IAM bindings
- `helm/gke-demo-app/templates/serviceaccount.yaml` - KSA with annotation
- `scripts/test-workload-identity.sh` - Workload Identity testing

### 4. Pod Security

The application runs with security best practices:
- Non-root user
- Read-only root filesystem
- Dropped capabilities
- Security contexts

**Key Files:**
- `Dockerfile` - Container security settings
- `helm/gke-demo-app/values.yaml` - Pod security context
- `scripts/test-pod-security.sh` - Security validation

### 5. Autoscaling

Multiple autoscaling mechanisms:
- **HPA**: Scales pods based on CPU/memory
- **VPA**: Recommends resource requests/limits
- **Cluster Autoscaling**: Scales node pool

**Key Files:**
- `helm/gke-demo-app/templates/hpa.yaml` - HPA configuration
- `terraform/gke.tf` - Node pool autoscaling
- `scripts/test-hpa.sh`, `scripts/test-vpa.sh` - Autoscaling tests

## 🧪 Testing

### Run All Tests

```bash
# Test deployment
./scripts/test-deployment.sh default

# Test network policies
./scripts/test-network-policy.sh default

# Test workload identity
./scripts/test-workload-identity.sh default

# Test HPA
./scripts/test-hpa.sh default

# Test pod security
./scripts/test-pod-security.sh default

# Test control plane
./scripts/test-control-plane.sh
```

### Test via GitHub Actions

The project includes GitHub Actions workflows that run tests automatically:
- `infrastructure.yml` - Terraform validation and deployment
- `application.yml` - Application build, deploy, and test
- `tests.yml` - Comprehensive feature tests

## 🔐 Security Best Practices

This project implements several security best practices:

1. **Private Cluster**: Nodes have no external IPs
2. **Network Policies**: Restrict pod-to-pod communication
3. **Workload Identity**: No service account keys in pods
4. **Pod Security**: Non-root, read-only filesystem, dropped capabilities
5. **Shielded Nodes**: Secure boot and integrity monitoring
6. **Binary Authorization**: Container image verification (optional)
7. **RBAC**: Role-based access control
8. **Secrets Management**: Use GCP Secret Manager or Kubernetes secrets

## 📊 Monitoring and Observability

The cluster includes:
- **Cloud Logging**: Enabled for system and workload logs
- **Cloud Monitoring**: Metrics collection
- **Managed Prometheus**: For advanced metrics
- **Health Checks**: Liveness and readiness probes

## 🔄 CI/CD Pipeline

### GitHub Actions Secrets

Configure these secrets in your GitHub repository:

- `GCP_PROJECT_ID`: Your GCP project ID
- `GCP_SA_KEY`: Service account key JSON (for authentication)
- `GCS_BUCKET_NAME`: GCS bucket for Terraform state
- `GKE_CLUSTER_NAME`: Name of your GKE cluster
- `WORKLOAD_IDENTITY_SA`: Workload Identity service account email

### Workflow Triggers

- **Infrastructure**: Triggers on changes to `terraform/` directory
- **Application**: Triggers on changes to `app/` or `helm/` directories
- **Tests**: Can be run manually or on PRs

## 🛠️ Troubleshooting

### Common Issues

1. **Terraform state lock**
   ```bash
   terraform force-unlock <LOCK_ID>
   ```

2. **Image pull errors**
   - Ensure GCR authentication: `gcloud auth configure-docker`
   - Check IAM permissions for Artifact Registry

3. **Workload Identity not working**
   - Verify service account annotation
   - Check IAM binding: `gcloud iam service-accounts get-iam-policy`

4. **Network policies not enforced**
   - Verify Calico is installed: `kubectl get pods -n kube-system -l k8s-app=calico-node`
   - Check network policy: `kubectl get networkpolicy`

5. **HPA not scaling**
   - Check metrics server: `kubectl get deployment metrics-server -n kube-system`
   - Verify resource requests/limits are set

## 📚 Learning Resources

### GKE Documentation
- [GKE Overview](https://cloud.google.com/kubernetes-engine/docs)
- [Private Clusters](https://cloud.google.com/kubernetes-engine/docs/how-to/private-clusters)
- [Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity)
- [Network Policies](https://cloud.google.com/kubernetes-engine/docs/how-to/network-policy)

### Kubernetes Documentation
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Pod Security](https://kubernetes.io/docs/concepts/security/pod-security-standards/)
- [Horizontal Pod Autoscaler](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📝 License

This project is provided as-is for educational purposes.

## 🎓 Learning Path

To get the most out of this project:

1. **Start with Infrastructure**: Understand the Terraform configuration
2. **Explore Networking**: Study VPC, subnets, and network policies
3. **Security Deep Dive**: Learn about Workload Identity and pod security
4. **Autoscaling**: Experiment with HPA and VPA
5. **CI/CD**: Understand the GitHub Actions workflows
6. **Testing**: Run and modify the test scripts

## 🔗 Additional Resources

- [GKE Best Practices](https://cloud.google.com/kubernetes-engine/docs/best-practices)
- [Kubernetes Security](https://kubernetes.io/docs/concepts/security/)
- [Terraform GCP Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)

## 📧 Support

For issues and questions:
- Open an issue in the repository
- Check GKE documentation
- Review Kubernetes community resources

---

**Happy Learning! 🚀**

