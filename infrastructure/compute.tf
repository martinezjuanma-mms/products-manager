# Instance Templates
resource "google_compute_instance_template" "frontend" {
  name_prefix  = "${var.project_name}-frontend-"
  description  = "Template for frontend instances"
  machine_type = "e2-micro"
  region       = var.region

  disk {
    source_image = "cos-cloud/cos-stable"
    auto_delete  = true
    boot         = true
    disk_size_gb = 10
    disk_type    = "pd-standard"
  }

  network_interface {
    network    = google_compute_network.main.name
    subnetwork = google_compute_subnetwork.public.name

    access_config {
      # Ephemeral public IP
    }
  }

  metadata_startup_script = <<-EOF
#!/bin/bash
sudo su
docker run -d -p 80:80 products-manager/frontend:latest
EOF

  service_account {
    email  = google_service_account.compute.email
    scopes = ["cloud-platform"]
  }

  tags = ["http-server", "frontend"]

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_template" "backend" {
  name_prefix  = "${var.project_name}-backend-"
  description  = "Template for backend instances"
  machine_type = "e2-small"
  region       = var.region

  disk {
    source_image = "cos-cloud/cos-stable"
    auto_delete  = true
    boot         = true
    disk_size_gb = 20
    disk_type    = "pd-standard"
  }

  network_interface {
    network    = google_compute_network.main.name
    subnetwork = google_compute_subnetwork.public.name

    access_config {
      # Ephemeral public IP
    }
  }

  metadata_startup_script = <<-EOF
#!/bin/bash
# Install Docker
sudo apt-get update
sudo apt-get install -y docker.io

# Run backend container
docker run -d -p 3000:3000 \
  -e DATABASE_HOST=${google_sql_database_instance.main.private_ip_address} \
  -e DATABASE_PASSWORD=${var.db_password} \
  -e REDIS_HOST=${google_redis_instance.main.host} \
  products-manager/backend:latest
EOF

  service_account {
    email  = google_service_account.compute.email
    scopes = ["cloud-platform"]
  }

  tags = ["backend"]

  lifecycle {
    create_before_destroy = true
  }
}

# Instance Group Managers
resource "google_compute_instance_group_manager" "frontend" {
  name = "${var.project_name}-frontend-igm"
  zone = var.zone

  version {
    instance_template = google_compute_instance_template.frontend.id
  }

  base_instance_name = "${var.project_name}-frontend"
  target_size        = 2

  named_port {
    name = "http"
    port = var.frontend_port
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.frontend.id
    initial_delay_sec = 300
  }
}

resource "google_compute_instance_group_manager" "backend" {
  name = "${var.project_name}-backend-igm"
  zone = var.zone

  version {
    instance_template = google_compute_instance_template.backend.id
  }

  base_instance_name = "${var.project_name}-backend"
  target_size        = 2

  named_port {
    name = "http"
    port = var.app_port
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.backend.id
    initial_delay_sec = 300
  }
}

# Autoscalers
resource "google_compute_autoscaler" "frontend" {
  name   = "${var.project_name}-frontend-autoscaler"
  zone   = var.zone
  target = google_compute_instance_group_manager.frontend.id

  autoscaling_policy {
    max_replicas    = 5
    min_replicas    = 2
    cooldown_period = 60

    cpu_utilization {
      target = 0.7
    }
  }
}

resource "google_compute_autoscaler" "backend" {
  name   = "${var.project_name}-backend-autoscaler"
  zone   = var.zone
  target = google_compute_instance_group_manager.backend.id

  autoscaling_policy {
    max_replicas    = 10
    min_replicas    = 2
    cooldown_period = 60

    cpu_utilization {
      target = 0.7
    }
  }
}

# Service Account for Compute instances
resource "google_service_account" "compute" {
  account_id   = "${var.project_name}-compute"
  display_name = "Compute Service Account"
  description  = "Service account for compute instances"
}

# IAM bindings
resource "google_project_iam_member" "compute_sql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.compute.email}"
}

resource "google_project_iam_member" "compute_redis_editor" {
  project = var.project_id
  role    = "roles/redis.editor"
  member  = "serviceAccount:${google_service_account.compute.email}"
}