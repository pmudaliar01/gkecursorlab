#!/bin/bash
set -euo pipefail

# Build and push Docker image to GCR
# Usage: ./scripts/build-and-push-image.sh [tag]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE_TAG="${1:-latest}"
PROJECT_ID="${GCP_PROJECT_ID:-}"
GCR_REGISTRY="gcr.io"
IMAGE_NAME="gke-demo-app"
FULL_IMAGE_NAME="${GCR_REGISTRY}/${PROJECT_ID}/${IMAGE_NAME}:${IMAGE_TAG}"

if [ -z "${PROJECT_ID}" ]; then
    echo "Error: GCP_PROJECT_ID environment variable is not set"
    exit 1
fi

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null; then
    echo "Error: gcloud is not installed. Please install Google Cloud SDK first."
    exit 1
fi

# Authenticate Docker to GCR
echo "Configuring Docker for GCR..."
gcloud auth configure-docker "${GCR_REGISTRY}"

# Build Docker image
echo "Building Docker image..."
cd "${PROJECT_ROOT}"
docker build -t "${FULL_IMAGE_NAME}" .

# Push to GCR
echo "Pushing image to GCR..."
docker push "${FULL_IMAGE_NAME}"

echo "Image pushed successfully: ${FULL_IMAGE_NAME}"

