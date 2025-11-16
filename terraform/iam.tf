# Service Account for GKE nodes
resource "google_service_account" "gke_node" {
  account_id   = "gke-node-sa"
  display_name = "GKE Node Service Account"
  description  = "Service account for GKE nodes"
}

# IAM roles for GKE node service account
resource "google_project_iam_member" "gke_node" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/stackdriver.resourceMetadata.writer",
    "roles/artifactregistry.reader"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

# Service Account for Workload Identity (if specified)
resource "google_service_account" "workload_identity" {
  count        = var.enable_workload_identity && var.service_account_email != "" ? 0 : (var.enable_workload_identity ? 1 : 0)
  account_id   = "gke-workload-identity"
  display_name = "GKE Workload Identity Service Account"
  description  = "Service account for Workload Identity"
}

# IAM binding for Workload Identity
resource "google_service_account_iam_member" "workload_identity" {
  count              = var.enable_workload_identity ? 1 : 0
  service_account_id = var.service_account_email != "" ? data.google_service_account.existing[0].id : google_service_account.workload_identity[0].id
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[default/gke-demo-app]"
}

data "google_service_account" "existing" {
  count      = var.service_account_email != "" ? 1 : 0
  account_id = var.service_account_email
}

