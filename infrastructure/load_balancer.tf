# SSL Certificate
resource "google_compute_managed_ssl_certificate" "main" {
  name = "${var.project_name}-ssl-cert"

  managed {
    domains = ["products-manager.example.com", "api.products-manager.example.com"]
  }
}

# Backend Service for Frontend
resource "google_compute_backend_service" "frontend" {
  name        = "${var.project_name}-frontend-backend"
  description = "Backend service for frontend application"
  
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 10

  health_checks = [google_compute_health_check.frontend.id]

  backend {
    group           = google_compute_instance_group_manager.frontend.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

# Backend Service for API
resource "google_compute_backend_service" "backend" {
  name        = "${var.project_name}-backend-backend"
  description = "Backend service for API application"
  
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30

  health_checks = [google_compute_health_check.backend.id]

  backend {
    group           = google_compute_instance_group_manager.backend.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

# URL Map
resource "google_compute_url_map" "main" {
  name        = "${var.project_name}-url-map"
  description = "URL map for Products Manager application"

  default_service = google_compute_backend_service.frontend.id

  host_rule {
    hosts        = ["api.products-manager.example.com"]
    path_matcher = "api"
  }

  path_matcher {
    name            = "api"
    default_service = google_compute_backend_service.backend.id

    path_rule {
      paths   = ["/api/*"]
      service = google_compute_backend_service.backend.id
    }
  }
}

# HTTP(S) Proxy
resource "google_compute_target_https_proxy" "main" {
  name    = "${var.project_name}-https-proxy"
  url_map = google_compute_url_map.main.id
  ssl_certificates = [
    google_compute_managed_ssl_certificate.main.id
  ]
}

# HTTP to HTTPS redirect
resource "google_compute_url_map" "redirect" {
  name = "${var.project_name}-redirect-url-map"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}

resource "google_compute_target_http_proxy" "redirect" {
  name    = "${var.project_name}-http-proxy"
  url_map = google_compute_url_map.redirect.id
}

# Global Forwarding Rules
resource "google_compute_global_forwarding_rule" "https" {
  name       = "${var.project_name}-https-forwarding-rule"
  target     = google_compute_target_https_proxy.main.id
  port_range = "443"
  ip_address = google_compute_global_address.main.address
}

resource "google_compute_global_forwarding_rule" "http" {
  name       = "${var.project_name}-http-forwarding-rule"
  target     = google_compute_target_http_proxy.redirect.id
  port_range = "80"
  ip_address = google_compute_global_address.main.address
}

# Health Checks
resource "google_compute_health_check" "frontend" {
  name        = "${var.project_name}-frontend-health-check"
  description = "Health check for frontend"

  timeout_sec        = 5
  check_interval_sec = 10

  http_health_check {
    port         = var.frontend_port
    request_path = "/health"
  }
}

resource "google_compute_health_check" "backend" {
  name        = "${var.project_name}-backend-health-check"
  description = "Health check for backend API"

  timeout_sec        = 5
  check_interval_sec = 10

  http_health_check {
    port         = var.app_port
    request_path = "/api/v1/health"
  }
}