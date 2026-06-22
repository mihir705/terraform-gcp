output "global_address" {
  description = "Global static IP address."
  value       = google_compute_global_address.address.address
}

output "backend_service_id" {
  description = "Backend service ID."
  value       = google_compute_backend_service.backend.id
}

output "url_map_id" {
  description = "URL map ID."
  value       = google_compute_url_map.url_map.id
}

output "certificate_id" {
  description = "Managed SSL certificate ID."
  value       = google_compute_managed_ssl_certificate.certificate.id
}

output "forwarding_rule_id" {
  description = "Global HTTPS forwarding rule ID."
  value       = google_compute_global_forwarding_rule.forwarding_rule.id
}
