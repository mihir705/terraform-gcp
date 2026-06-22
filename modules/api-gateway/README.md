# API Gateway Module

Creates a basic Google Cloud API Gateway API, config, and gateway.

## Usage

```hcl
module "api_gateway" {
  source = "../../modules/api-gateway"

  project_id = "my-project"
  api_id     = "app-api"
  gateway_id = "app-gateway"
  region     = "us-central1"
}
```

## Inputs

See `variables.tf`.

## Outputs

See `outputs.tf`.
