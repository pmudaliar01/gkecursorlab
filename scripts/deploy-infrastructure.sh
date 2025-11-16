#!/bin/bash
set -euo pipefail

# Deploy GKE Infrastructure using Terraform
# Usage: ./scripts/deploy-infrastructure.sh [plan|apply|destroy]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"

ACTION="${1:-plan}"
PROJECT_ID="${GCP_PROJECT_ID:-}"
REGION="${GCP_REGION:-us-central1}"

if [ -z "${PROJECT_ID}" ]; then
    echo "Error: GCP_PROJECT_ID environment variable is not set"
    exit 1
fi

cd "${TERRAFORM_DIR}"

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    echo "Warning: terraform.tfvars not found. Creating from example..."
    if [ -f "terraform.tfvars.example" ]; then
        cp terraform.tfvars.example terraform.tfvars
        echo "Please update terraform.tfvars with your values before proceeding."
        exit 1
    else
        echo "Error: terraform.tfvars.example not found"
        exit 1
    fi
fi

# Initialize Terraform
echo "Initializing Terraform..."
terraform init \
    -backend-config="bucket=${GCS_BUCKET_NAME:-gke-demo-terraform-state}" \
    -backend-config="prefix=terraform/state"

# Validate Terraform configuration
echo "Validating Terraform configuration..."
terraform validate

# Format check
echo "Checking Terraform formatting..."
terraform fmt -check || {
    echo "Warning: Terraform files are not formatted. Run 'terraform fmt' to fix."
}

case "${ACTION}" in
    plan)
        echo "Running Terraform plan..."
        terraform plan \
            -var="project_id=${PROJECT_ID}" \
            -var="region=${REGION}"
        ;;
    apply)
        echo "Running Terraform apply..."
        terraform apply \
            -var="project_id=${PROJECT_ID}" \
            -var="region=${REGION}" \
            -auto-approve
        
        echo "Getting cluster credentials..."
        CLUSTER_NAME=$(terraform output -raw cluster_name)
        gcloud container clusters get-credentials "${CLUSTER_NAME}" \
            --region "${REGION}" \
            --project "${PROJECT_ID}"
        
        echo "Infrastructure deployed successfully!"
        echo "Cluster name: ${CLUSTER_NAME}"
        ;;
    destroy)
        echo "WARNING: This will destroy all infrastructure!"
        read -p "Are you sure? (yes/no): " confirm
        if [ "${confirm}" != "yes" ]; then
            echo "Aborted."
            exit 0
        fi
        
        echo "Running Terraform destroy..."
        terraform destroy \
            -var="project_id=${PROJECT_ID}" \
            -var="region=${REGION}" \
            -auto-approve
        ;;
    *)
        echo "Usage: $0 [plan|apply|destroy]"
        exit 1
        ;;
esac

