output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}

output "region" {
  description = "GCP Region"
  value       = var.region
}

output "zone" {
  description = "GCP Zone"
  value       = var.zone
}

# Network Outputs
output "network_name" {
  description = "VPC network name"
  value       = google_compute_network.main.name
}

output "network_self_link" {
  description = "VPC network self link"
  value       = google_compute_network.main.self_link
}

output "public_subnet_name" {
  description = "Public subnet name"
  value       = google_compute_subnetwork.public.name
}

output "private_subnet_name" {
  description = "Private subnet name"
  value       = google_compute_subnetwork.private.name
}

# Database Outputs
output "database_instance_name" {
  description = "Cloud SQL instance name"
  value       = google_sql_database_instance.main.name
}

output "database_connection_name" {
  description = "Cloud SQL instance connection name"
  value       = google_sql_database_instance.main.connection_name
}

output "database_private_ip" {
  description = "Cloud SQL instance private IP"
  value       = google_sql_database_instance.main.private_ip_address
  sensitive   = true
}

output "database_public_ip" {
  description = "Cloud SQL instance public IP"
  value       = google_sql_database_instance.main.public_ip_address
  sensitive   = true
}

# Redis Outputs
output "redis_host" {
  description = "Redis instance host"
  value       = google_redis_instance.main.host
}

output "redis_port" {
  description = "Redis instance port"
  value       = google_redis_instance.main.port
}

output "redis_auth_string" {
  description = "Redis auth string"
  value       = google_redis_instance.main.auth_string
  sensitive   = true
}

# GKE Outputs
output "gke_cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.main.name
}

output "gke_cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = google_container_cluster.main.endpoint
  sensitive   = true
}

output "gke_cluster_ca_certificate" {
  description = "GKE cluster CA certificate"
  value       = google_container_cluster.main.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

# Load Balancer Outputs
output "load_balancer_ip" {
  description = "Load balancer external IP"
  value       = google_compute_global_address.main.address
}

output "ssl_certificate_id" {
  description = "SSL certificate ID"
  value       = google_compute_managed_ssl_certificate.main.id
}

# Service Account Outputs
output "gke_service_account_email" {
  description = "GKE nodes service account email"
  value       = google_service_account.gke_nodes.email
}

output "compute_service_account_email" {
  description = "Compute instances service account email"
  value       = google_service_account.compute.email
}

# Application URLs
output "application_urls" {
  description = "Application URLs"
  value = {
    frontend = "https://products-manager.example.com"
    api      = "https://api.products-manager.example.com"
    docs     = "https://api.products-manager.example.com/api/docs"
  }
}

# Instance Group Outputs
output "frontend_instance_group" {
  description = "Frontend instance group"
  value       = google_compute_instance_group_manager.frontend.instance_group
}

output "backend_instance_group" {
  description = "Backend instance group"
  value       = google_compute_instance_group_manager.backend.instance_group
}

# Connection Strings (for application configuration)
output "database_url" {
  description = "Database connection URL"
  value       = "postgresql://${var.db_user}:${var.db_password}@${google_sql_database_instance.main.private_ip_address}:5432/${var.db_name}"
  sensitive   = true
}

output "redis_url" {
  description = "Redis connection URL"
  value       = "redis://${google_redis_instance.main.host}:${google_redis_instance.main.port}"
}

# Kubernetes connection command
output "gke_connect_command" {
  description = "Command to connect to GKE cluster"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.main.name} --region ${var.region} --project ${var.project_id}"
}