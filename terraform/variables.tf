variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "The name of the GKE cluster"
  type        = string
  default     = "gke-advanced-demo"
}

variable "cluster_version" {
  description = "The Kubernetes version for the GKE cluster"
  type        = string
  default     = "1.28"
}

variable "node_pool_name" {
  description = "The name of the node pool"
  type        = string
  default     = "default-pool"
}

variable "node_count" {
  description = "The number of nodes in the node pool"
  type        = number
  default     = 3
}

variable "machine_type" {
  description = "The machine type for the nodes"
  type        = string
  default     = "e2-medium"
}

variable "min_node_count" {
  description = "Minimum number of nodes in the node pool"
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of nodes in the node pool"
  type        = number
  default     = 10
}

variable "network_name" {
  description = "The name of the VPC network"
  type        = string
  default     = "gke-demo-network"
}

variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
  default     = "gke-demo-subnet"
}

variable "subnet_cidr" {
  description = "The CIDR range for the subnet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "pods_range_name" {
  description = "The name of the secondary range for pods"
  type        = string
  default     = "pods-range"
}

variable "services_range_name" {
  description = "The name of the secondary range for services"
  type        = string
  default     = "services-range"
}

variable "pods_cidr" {
  description = "The CIDR range for pods"
  type        = string
  default     = "10.1.0.0/16"
}

variable "services_cidr" {
  description = "The CIDR range for services"
  type        = string
  default     = "10.2.0.0/16"
}

variable "master_authorized_networks" {
  description = "List of master authorized networks"
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "enable_private_nodes" {
  description = "Enable private nodes (nodes have no external IPs)"
  type        = bool
  default     = true
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint (master is only accessible via private IP)"
  type        = bool
  default     = false
}

variable "master_ipv4_cidr_block" {
  description = "The IP range in CIDR notation to use for the hosted master network"
  type        = string
  default     = "172.16.0.0/28"
}

variable "enable_workload_identity" {
  description = "Enable Workload Identity"
  type        = bool
  default     = true
}

variable "enable_network_policy" {
  description = "Enable network policy (Calico)"
  type        = bool
  default     = true
}

variable "enable_vertical_pod_autoscaling" {
  description = "Enable Vertical Pod Autoscaling"
  type        = bool
  default     = true
}

variable "enable_horizontal_pod_autoscaling" {
  description = "Enable Horizontal Pod Autoscaling"
  type        = bool
  default     = true
}

variable "enable_http_load_balancing" {
  description = "Enable HTTP load balancing"
  type        = bool
  default     = true
}

variable "enable_kubernetes_dashboard" {
  description = "Enable Kubernetes Dashboard"
  type        = bool
  default     = false
}

variable "enable_binary_authorization" {
  description = "Enable Binary Authorization"
  type        = bool
  default     = false
}

variable "enable_pod_security_policy" {
  description = "Enable Pod Security Policy"
  type        = bool
  default     = false
}

variable "enable_shielded_nodes" {
  description = "Enable Shielded GKE nodes"
  type        = bool
  default     = true
}

variable "enable_intranode_visibility" {
  description = "Enable Intra-node visibility"
  type        = bool
  default     = true
}

variable "enable_l4_ilb_subsetting" {
  description = "Enable L4 Internal Load Balancing Subsetting"
  type        = bool
  default     = true
}

variable "maintenance_window_start_time" {
  description = "Time window specified for daily maintenance operations"
  type        = string
  default     = "03:00"
}

variable "maintenance_window_end_time" {
  description = "Time window specified for daily maintenance operations"
  type        = string
  default     = "05:00"
}

variable "maintenance_recurrence" {
  description = "Frequency of the maintenance window"
  type        = string
  default     = "FREQ=DAILY"
}

variable "release_channel" {
  description = "The release channel of this cluster"
  type        = string
  default     = "REGULAR"
}

variable "enable_autopilot" {
  description = "Enable GKE Autopilot mode"
  type        = bool
  default     = false
}

variable "service_account_email" {
  description = "The service account email for Workload Identity"
  type        = string
  default     = ""
}

