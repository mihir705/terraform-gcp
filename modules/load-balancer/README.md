# Load Balancer Module

Creates a regional TCP/UDP load balancer with health check and forwarding rule.

## Usage

```hcl
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_id        = "my-project"
  name              = "app-lb"
  region            = "us-central1"
  network           = module.vpc.vpc_self_link
  subnet            = module.vpc.public_subnet_self_links["public-a"]
  backend_instances = [module.compute_instance.instance_self_link]
}
```

## Inputs

See `variables.tf`.

## Outputs

See `outputs.tf`.
