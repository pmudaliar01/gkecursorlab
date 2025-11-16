# Setup Guide

This guide will walk you through setting up the GKE Advanced Demo project from scratch.

## Prerequisites Checklist

- [ ] Google Cloud Platform account with billing enabled
- [ ] `gcloud` CLI installed and authenticated
- [ ] `kubectl` installed
- [ ] `terraform` >= 1.0 installed
- [ ] `helm` >= 3.0 installed
- [ ] `docker` installed and running
- [ ] `make` installed (optional, for convenience)

## Step 1: GCP Project Setup

1. **Create or select a GCP project**
   ```bash
   gcloud projects create gke-demo-project --name="GKE Demo Project"
   gcloud config set project gke-demo-project
   ```

2. **Enable billing** (via GCP Console)

3. **Enable required APIs**
   ```bash
   gcloud services enable \
     container.googleapis.com \
     compute.googleapis.com \
     iam.googleapis.com \
     cloudresourcemanager.googleapis.com \
     artifactregistry.googleapis.com \
     logging.googleapis.com \
     monitoring.googleapis.com
   ```

4. **Set up authentication**
   ```bash
   gcloud auth application-default login
   gcloud auth configure-docker
   ```

## Step 2: Create Service Accounts

1. **Create service account for Terraform**
   ```bash
   gcloud iam service-accounts create terraform-sa \
     --display-name="Terraform Service Account"

   gcloud projects add-iam-policy-binding $(gcloud config get-value project) \
     --member="serviceAccount:terraform-sa@$(gcloud config get-value project).iam.gserviceaccount.com" \
     --role="roles/owner"

   gcloud iam service-accounts keys create terraform-key.json \
     --iam-account=terraform-sa@$(gcloud config get-value project).iam.gserviceaccount.com
   ```

2. **Create service account for Workload Identity**
   ```bash
   gcloud iam service-accounts create gke-workload-identity \
     --display-name="GKE Workload Identity SA"

   # Grant necessary permissions
   gcloud projects add-iam-policy-binding $(gcloud config get-value project) \
     --member="serviceAccount:gke-workload-identity@$(gcloud config get-value project).iam.gserviceaccount.com" \
     --role="roles/storage.objectViewer"
   ```

## Step 3: Configure Terraform

1. **Create Terraform variables file**
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   ```

2. **Edit terraform.tfvars**
   ```hcl
   project_id = "your-gcp-project-id"
   region     = "us-central1"
   zone       = "us-central1-a"
   
   # Update other values as needed
   ```

3. **Create GCS bucket for Terraform state**
   ```bash
   gsutil mb -p $(gcloud config get-value project) gs://gke-demo-terraform-state
   gsutil versioning set on gs://gke-demo-terraform-state
   ```

## Step 4: Deploy Infrastructure

1. **Initialize Terraform**
   ```bash
   cd terraform
   terraform init \
     -backend-config="bucket=gke-demo-terraform-state" \
     -backend-config="prefix=terraform/state"
   ```

2. **Review the plan**
   ```bash
   terraform plan \
     -var="project_id=$(gcloud config get-value project)" \
     -var="region=us-central1"
   ```

3. **Apply the configuration**
   ```bash
   terraform apply \
     -var="project_id=$(gcloud config get-value project)" \
     -var="region=us-central1" \
     -auto-approve
   ```

4. **Get cluster credentials**
   ```bash
   CLUSTER_NAME=$(terraform output -raw cluster_name)
   REGION=$(terraform output -raw cluster_location)
   gcloud container clusters get-credentials $CLUSTER_NAME \
     --region $REGION \
     --project $(gcloud config get-value project)
   ```

## Step 5: Build and Push Docker Image

1. **Build the image**
   ```bash
   export GCP_PROJECT_ID=$(gcloud config get-value project)
   ./scripts/build-and-push-image.sh latest
   ```

   Or using Make:
   ```bash
   make push IMAGE_TAG=latest
   ```

## Step 6: Deploy Application

1. **Update Helm values**
   Edit `helm/gke-demo-app/values.yaml`:
   - Update `image.repository` with your GCP project ID
   - Update `serviceAccount.annotations` with your Workload Identity SA

2. **Deploy with Helm**
   ```bash
   export GCP_PROJECT_ID=$(gcloud config get-value project)
   export WORKLOAD_IDENTITY_SA="gke-workload-identity@$(gcloud config get-value project).iam.gserviceaccount.com"
   ./scripts/deploy-application.sh default latest
   ```

   Or using Make:
   ```bash
   make deploy NAMESPACE=default IMAGE_TAG=latest
   ```

## Step 7: Configure Workload Identity Binding

1. **Bind Kubernetes Service Account to GCP Service Account**
   ```bash
   gcloud iam service-accounts add-iam-policy-binding \
     gke-workload-identity@$(gcloud config get-value project).iam.gserviceaccount.com \
     --role roles/iam.workloadIdentityUser \
     --member "serviceAccount:$(gcloud config get-value project).svc.id.goog[default/gke-demo-app]"
   ```

## Step 8: Verify Deployment

1. **Check pods**
   ```bash
   kubectl get pods -n default
   ```

2. **Check services**
   ```bash
   kubectl get svc -n default
   ```

3. **Check ingress**
   ```bash
   kubectl get ingress -n default
   ```

4. **Run tests**
   ```bash
   make test
   ```

## Step 9: Configure GitHub Actions (Optional)

1. **Add GitHub Secrets**
   - Go to your repository Settings > Secrets
   - Add the following secrets:
     - `GCP_PROJECT_ID`: Your GCP project ID
     - `GCP_SA_KEY`: Contents of terraform-key.json
     - `GCS_BUCKET_NAME`: gke-demo-terraform-state
     - `GKE_CLUSTER_NAME`: Your cluster name (from terraform output)
     - `WORKLOAD_IDENTITY_SA`: gke-workload-identity@PROJECT.iam.gserviceaccount.com

2. **Push to GitHub**
   ```bash
   git add .
   git commit -m "Initial commit"
   git push origin main
   ```

## Troubleshooting

### Issue: Terraform authentication error
**Solution**: Ensure you're authenticated:
```bash
gcloud auth application-default login
export GOOGLE_APPLICATION_CREDENTIALS=./terraform-key.json
```

### Issue: Image pull errors
**Solution**: Configure Docker for GCR:
```bash
gcloud auth configure-docker
```

### Issue: Workload Identity not working
**Solution**: Verify the IAM binding:
```bash
gcloud iam service-accounts get-iam-policy \
  gke-workload-identity@$(gcloud config get-value project).iam.gserviceaccount.com
```

### Issue: Network policies not enforced
**Solution**: Verify Calico is running:
```bash
kubectl get pods -n kube-system -l k8s-app=calico-node
```

## Next Steps

- Explore the test scripts in `scripts/`
- Review the Terraform configuration
- Experiment with Helm values
- Read the main README.md for detailed feature explanations

## Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy \
  -var="project_id=$(gcloud config get-value project)" \
  -var="region=us-central1" \
  -auto-approve
```

Or using the script:
```bash
./scripts/deploy-infrastructure.sh destroy
```

**Note**: This will delete the GKE cluster and all associated resources. Make sure you have backups if needed.

