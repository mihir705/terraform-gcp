locals {
  placeholder_openapi = <<-EOT
    openapi: 3.0.0
    info:
      title: ${var.api_id}
      version: 1.0.0
    paths:
      /health:
        get:
          operationId: health
          responses:
            '200':
              description: OK
  EOT

  openapi_documents = {
    placeholder = {
      contents = base64encode(coalesce(var.openapi_spec, local.placeholder_openapi))
      path     = "openapi.yaml"
    }
  }
}

resource "google_api_gateway_api" "api" {
  provider = google-beta

  project      = var.project_id
  api_id       = var.api_id
  display_name = var.api_id
}

resource "google_api_gateway_api_config" "config" {
  provider = google-beta

  project      = var.project_id
  api          = google_api_gateway_api.api.api_id
  api_config_id = "${var.api_id}-config"

  openapi_documents {
    document {
      path     = local.openapi_documents.placeholder.path
      contents = local.openapi_documents.placeholder.contents
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_api_gateway_gateway" "gateway" {
  provider = google-beta

  project      = var.project_id
  region       = var.region
  gateway_id   = var.gateway_id
  api_config   = google_api_gateway_api_config.config.id
  display_name = var.gateway_id
}
