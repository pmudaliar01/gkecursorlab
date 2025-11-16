.PHONY: help terraform-init terraform-plan terraform-apply terraform-destroy build push deploy test clean

# Variables
PROJECT_ID ?= $(shell gcloud config get-value project)
REGION ?= us-central1
NAMESPACE ?= default
IMAGE_TAG ?= latest
CLUSTER_NAME ?= gke-advanced-demo

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

terraform-init: ## Initialize Terraform
	cd terraform && terraform init \
		-backend-config="bucket=gke-demo-terraform-state" \
		-backend-config="prefix=terraform/state"

terraform-plan: ## Run Terraform plan
	cd terraform && terraform plan \
		-var="project_id=$(PROJECT_ID)" \
		-var="region=$(REGION)"

terraform-apply: ## Apply Terraform configuration
	cd terraform && terraform apply \
		-var="project_id=$(PROJECT_ID)" \
		-var="region=$(REGION)" \
		-auto-approve
	@echo "Getting cluster credentials..."
	@gcloud container clusters get-credentials $(CLUSTER_NAME) \
		--region $(REGION) \
		--project $(PROJECT_ID)

terraform-destroy: ## Destroy Terraform infrastructure
	cd terraform && terraform destroy \
		-var="project_id=$(PROJECT_ID)" \
		-var="region=$(REGION)" \
		-auto-approve

build: ## Build Docker image
	docker build -t gcr.io/$(PROJECT_ID)/gke-demo-app:$(IMAGE_TAG) .

push: build ## Build and push Docker image to GCR
	gcloud auth configure-docker
	docker push gcr.io/$(PROJECT_ID)/gke-demo-app:$(IMAGE_TAG)

deploy: ## Deploy application using Helm
	helm upgrade --install gke-demo-app ./helm/gke-demo-app \
		--namespace $(NAMESPACE) \
		--set image.repository=gcr.io/$(PROJECT_ID)/gke-demo-app \
		--set image.tag=$(IMAGE_TAG) \
		--wait \
		--timeout 5m

test: ## Run all tests
	@echo "Running deployment tests..."
	./scripts/test-deployment.sh $(NAMESPACE)
	@echo "Running network policy tests..."
	./scripts/test-network-policy.sh $(NAMESPACE)
	@echo "Running workload identity tests..."
	./scripts/test-workload-identity.sh $(NAMESPACE)
	@echo "Running HPA tests..."
	./scripts/test-hpa.sh $(NAMESPACE)
	@echo "Running pod security tests..."
	./scripts/test-pod-security.sh $(NAMESPACE)
	@echo "Running control plane tests..."
	./scripts/test-control-plane.sh

test-deployment: ## Test application deployment
	./scripts/test-deployment.sh $(NAMESPACE)

test-network: ## Test network policies
	./scripts/test-network-policy.sh $(NAMESPACE)

test-security: ## Test security features
	./scripts/test-pod-security.sh $(NAMESPACE)
	./scripts/test-workload-identity.sh $(NAMESPACE)

test-autoscaling: ## Test autoscaling features
	./scripts/test-hpa.sh $(NAMESPACE)
	./scripts/test-vpa.sh $(NAMESPACE)

clean: ## Clean up local resources
	rm -rf .terraform
	rm -f terraform/*.tfstate*
	docker rmi gcr.io/$(PROJECT_ID)/gke-demo-app:$(IMAGE_TAG) || true

setup: ## Initial setup
	@echo "Setting up project..."
	@echo "1. Enabling required GCP APIs..."
	gcloud services enable \
		container.googleapis.com \
		compute.googleapis.com \
		iam.googleapis.com \
		cloudresourcemanager.googleapis.com \
		artifactregistry.googleapis.com
	@echo "2. Creating GCS bucket for Terraform state..."
	@gsutil mb -p $(PROJECT_ID) gs://gke-demo-terraform-state || true
	@gsutil versioning set on gs://gke-demo-terraform-state || true
	@echo "Setup complete!"

all: terraform-apply push deploy test ## Run full deployment pipeline

