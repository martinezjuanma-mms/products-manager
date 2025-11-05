# Random password for Cloud SQL (if not provided)
resource "random_password" "db_password" {
  length  = 16
  special = true
}

# Cloud SQL PostgreSQL Instance
resource "google_sql_database_instance" "main" {
  name             = "${var.project_name}-db"
  database_version = "POSTGRES_15"
  region           = var.region
  deletion_protection = false

  settings {
    tier = var.db_tier
    
    ip_configuration {
      ipv4_enabled    = true
      private_network = google_compute_network.main.id
      
      authorized_networks {
        name  = "allow-all"
        value = "0.0.0.0/0"
      }
    }

    backup_configuration {
      enabled                        = true
      start_time                     = "03:00"
      location                       = var.region
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }

    maintenance_window {
      day          = 7
      hour         = 4
      update_track = "stable"
    }

    disk_autoresize = true
    disk_size      = 20
    disk_type      = "PD_SSD"

    database_flags {
      name  = "log_checkpoints"
      value = "on"
    }

    database_flags {
      name  = "log_connections"
      value = "on"
    }

    database_flags {
      name  = "log_disconnections"
      value = "off"
    }
  }

  depends_on = [google_project_service.sql]
}

# Database
resource "google_sql_database" "main" {
  name     = var.db_name
  instance = google_sql_database_instance.main.name
}

# Database User
resource "google_sql_user" "main" {
  name     = var.db_user
  instance = google_sql_database_instance.main.name
  password = var.db_password != "" ? var.db_password : random_password.db_password.result
}

# Memorystore Redis Instance
resource "google_redis_instance" "main" {
  name           = "${var.project_name}-redis"
  memory_size_gb = var.redis_memory_size_gb
  region         = var.region
  
  tier                    = var.redis_tier
  authorized_network      = google_compute_network.main.id
  connect_mode           = "PRIVATE_SERVICE_ACCESS"
  redis_version          = "REDIS_7_0"
  display_name           = "Products Manager Redis Cache"
  
  auth_enabled = false
  
  maintenance_policy {
    weekly_maintenance_window {
      day = "SUNDAY"
      start_time {
        hours   = 4
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
  }

  depends_on = [google_project_service.redis]
}

# Private Service Connection for Cloud SQL
resource "google_compute_global_address" "private_ip_address" {
  name          = "${var.project_name}-private-ip"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main.id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}