# HTTPS Load Balancer Module

Creates a global HTTPS load balancer with managed certificate placeholder.

## Usage

```hcl
module "https_load_balancer" {
  source = "../../modules/https-load-balancer"

  project_id = "my-project"
  name       = "app-https"
  region     = "us-central1"
  domains    = ["app.example.com"]
}
```

## Inputs

See `variables.tf`.

## Outputs

See `outputs.tf`.
