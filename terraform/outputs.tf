output "cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.primary.name
}

output "cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = google_container_cluster.primary.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "GKE cluster CA certificate"
  value       = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "cluster_location" {
  description = "GKE cluster location"
  value       = google_container_cluster.primary.location
}

output "network_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "node_pool_name" {
  description = "Node pool name"
  value       = google_container_node_pool.primary.name
}

output "service_account_email" {
  description = "GKE node service account email"
  value       = google_service_account.gke_node.email
}

output "workload_identity_service_account" {
  description = "Workload Identity service account email"
  value       = var.enable_workload_identity ? (var.service_account_email != "" ? var.service_account_email : google_service_account.workload_identity[0].email) : null
}

output "get_credentials_command" {
  description = "Command to get GKE credentials"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --region ${var.region} --project ${var.project_id}"
}

