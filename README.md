# terraform-gcp

Reusable Terraform modules for Google Cloud Storage, Secret Manager, Cloud KMS, Cloud Functions, Cloud CDN, VPC, Load Balancer, HTTPS Load Balancer, Firewall rules, Artifact Registry, IAM service accounts, Compute Engine, Cloud SQL (PostgreSQL), API Gateway, Pub/Sub, GKE, Cloud Run, and Filestore — deployed per environment.

## Structure

```
terraform-gcp/
├── modules/
│   ├── project-services/
│   ├── cloud-storage/
│   ├── secret-manager/
│   ├── kms/
│   ├── cloud-functions/
│   ├── cloud-cdn/
│   ├── vpc/
│   ├── load-balancer/
│   ├── https-load-balancer/
│   ├── firewall/
│   ├── artifact-registry/
│   ├── iam/
│   ├── compute-instance/
│   ├── cloud-sql/
│   ├── api-gateway/
│   ├── pubsub-topic/
│   ├── pubsub-subscription/
│   ├── gke/
│   ├── cloud-run/
│   └── filestore/
└── environments/
    └── prod/
        ├── backend.tf
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        ├── versions.tf
        └── terraform.tfvars.example
```

Add more environments by copying `environments/prod` to `environments/dev`, `environments/staging`, etc.

## AWS / Azure to GCP module mapping

| AWS module | Azure module | GCP module |
|------------|--------------|------------|
| — | `resource-group` | `project-services` (API enablement on an existing project) |
| `s3` | `storage-account` | `cloud-storage` |
| `secrets-manager` | `key-vault-secret` | `secret-manager` |
| `kms` | `key-vault-key` | `kms` |
| `lambda` | `function-app` | `cloud-functions` |
| `cloudfront` | `cdn` | `cloud-cdn` |
| `vpc` | `vnet` | `vpc` |
| `alb` | `application-gateway` | `https-load-balancer` |
| `nlb` | `load-balancer` | `load-balancer` |
| `security-group` | `nsg` | `firewall` |
| `codebuild` / `codepipeline` | Azure DevOps / GitHub Actions | Cloud Build (outside this repo) or `artifact-registry` |
| `iam-policy` / `iam-role` / `iam-user` | `rbac-role` | `iam` |
| `ec2` | `virtual-machine` | `compute-instance` |
| `rds` | `postgresql-flexible` | `cloud-sql` |
| `apigateway` | `api-management` | `api-gateway` |
| `sns` | `service-bus-topic` | `pubsub-topic` |
| `sqs` | `service-bus-queue` | `pubsub-subscription` |
| `eks` | `aks` | `gke` |
| `ecr` | `container-registry` | `artifact-registry` |
| `ecs` | `container-apps` | `cloud-run` |
| `efs` | `storage-share` | `filestore` |
| `cognito` | Microsoft Entra External ID | Identity Platform / Firebase Auth (not Terraform-managed here) |
| `msk` | `event-hubs` | `pubsub-topic` + `pubsub-subscription` |

## How it works

Each **environment** (e.g. `prod`) manages all resources for that environment in one place:

| `terraform.tfvars` block | Module |
|--------------------------|--------|
| `projects` | Project Services (API enablement) |
| `cloud_storage_buckets` | Cloud Storage |
| `secret_manager_secrets` | Secret Manager |
| `kms_keys` | Cloud KMS |
| `cloud_functions` | Cloud Functions (2nd gen) |
| `cloud_cdn_backends` | Cloud CDN |
| `vpcs` | VPC |
| `load_balancers` | Regional Load Balancer (L4) |
| `https_load_balancers` | HTTPS Load Balancer (L7) |
| `firewall_rules` | VPC Firewall |
| `artifact_registries` | Artifact Registry |
| `iam_service_accounts` | IAM Service Account |
| `compute_instances` | Compute Engine |
| `cloud_sql_instances` | Cloud SQL PostgreSQL |
| `api_gateways` | API Gateway |
| `pubsub_topics` | Pub/Sub Topic |
| `pubsub_subscriptions` | Pub/Sub Subscription |
| `gke_clusters` | GKE |
| `cloud_run_services` | Cloud Run |
| `filestore_instances` | Filestore |

Each module includes a **`terraform.tfvars.example`** alongside its README with focused configuration examples. Copy the blocks you need into `environments/prod/terraform.tfvars`.

Modules are independent. Omit any block from `terraform.tfvars` when you are not managing that resource type. No empty `{}` required.

Outputs are grouped under `environment` and only include resource types you configure.

## Prerequisites

- **GCS bucket** for Terraform state (create manually or with a bootstrap stack)
- **GCP project** with billing enabled
- Authenticate with Application Default Credentials (`gcloud auth application-default login`) or a service account key before running Terraform

| Environment | State prefix |
|-------------|--------------|
| prod | `terraform-gcp/prod` |

Environment providers:

- `google` — primary provider
- `google-beta` — API Gateway and other beta resources
- `random` — generated passwords for secrets and databases
- `archive` — Cloud Functions package zip builds

## Quick start (prod)

```bash
cd environments/prod
cp terraform.tfvars.example terraform.tfvars
# edit backend.tf and terraform.tfvars
terraform init
terraform plan
terraform apply
```

```bash
terraform output environment
```

## Secret Manager dependency order

Secrets are standalone in Secret Manager. Reference them from Cloud Run, Cloud Functions, or GKE via IAM:

```hcl
secret_manager_secrets = {
  app-config = {
    secret_id = "app-config"
    generate_random_password = {
      length = 32
    }
  }
}
```

## Cloud Functions deployment packages

Zip-based Cloud Functions load code from Cloud Storage. Create a bucket first, then reference it:

```hcl
cloud_storage_buckets = {
  function-artifacts = {
    name = "mycompany-function-artifacts-prod"
  }
}

cloud_functions = {
  api-handler = {
    name              = "api-handler-prod"
    runtime           = "python312"
    entry_point       = "hello_http"
    source_dir        = "function-src/api-handler"
    source_bucket_key = "function-artifacts"
  }
}
```

## Module documentation

Each module under `modules/` has a README and `terraform.tfvars.example`:

- [modules/project-services/README.md](modules/project-services/README.md)
- [modules/cloud-storage/README.md](modules/cloud-storage/README.md)
- [modules/secret-manager/README.md](modules/secret-manager/README.md)
- [modules/kms/README.md](modules/kms/README.md)
- [modules/cloud-functions/README.md](modules/cloud-functions/README.md)
- [modules/cloud-cdn/README.md](modules/cloud-cdn/README.md)
- [modules/vpc/README.md](modules/vpc/README.md)
- [modules/load-balancer/README.md](modules/load-balancer/README.md)
- [modules/https-load-balancer/README.md](modules/https-load-balancer/README.md)
- [modules/firewall/README.md](modules/firewall/README.md)
- [modules/artifact-registry/README.md](modules/artifact-registry/README.md)
- [modules/iam/README.md](modules/iam/README.md)
- [modules/compute-instance/README.md](modules/compute-instance/README.md)
- [modules/cloud-sql/README.md](modules/cloud-sql/README.md)
- [modules/api-gateway/README.md](modules/api-gateway/README.md)
- [modules/pubsub-topic/README.md](modules/pubsub-topic/README.md)
- [modules/pubsub-subscription/README.md](modules/pubsub-subscription/README.md)
- [modules/gke/README.md](modules/gke/README.md)
- [modules/cloud-run/README.md](modules/cloud-run/README.md)
- [modules/filestore/README.md](modules/filestore/README.md)

Never commit real secret values to version control.
