resource "google_compute_managed_ssl_certificate" "certificate" {
  project = var.project_id
  name    = "${var.name}-cert"

  managed {
    domains = var.domains
  }
}

resource "google_compute_health_check" "health_check" {
  project = var.project_id
  name    = "${var.name}-hc"

  http_health_check {
    port = var.backend_port
  }
}

resource "google_compute_backend_service" "backend" {
  project = var.project_id
  name    = "${var.name}-backend"

  protocol    = try(var.backend_service.protocol, "HTTP")
  port_name   = "http"
  timeout_sec = try(var.backend_service.timeout_sec, 30)

  connection_draining_timeout_sec = try(var.backend_service.connection_draining_timeout_sec, 0)
  health_checks                 = [google_compute_health_check.health_check.id]

  dynamic "backend" {
    for_each = var.backend_instance_groups
    content {
      group = backend.value
    }
  }
}

resource "google_compute_url_map" "url_map" {
  project = var.project_id
  name    = "${var.name}-url-map"

  default_service = google_compute_backend_service.backend.id
}

resource "google_compute_target_https_proxy" "proxy" {
  project = var.project_id
  name    = "${var.name}-https-proxy"

  url_map          = google_compute_url_map.url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.certificate.id]
}

resource "google_compute_global_address" "address" {
  project = var.project_id
  name    = "${var.name}-ip"
}

resource "google_compute_global_forwarding_rule" "forwarding_rule" {
  project = var.project_id
  name    = "${var.name}-https-fr"

  load_balancing_scheme = "EXTERNAL"
  ip_address            = google_compute_global_address.address.address
  port_range            = "443"
  target                = google_compute_target_https_proxy.proxy.id
}
