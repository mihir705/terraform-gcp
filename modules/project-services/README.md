# Project Services Module

Enables Google Cloud APIs on a project. This is the GCP equivalent of bootstrapping a resource group / subscription for Terraform workloads.

## Example

```hcl
projects = {
  app = {
    project_id = "my-gcp-project-id"
    services = [
      "compute.googleapis.com",
      "storage.googleapis.com",
    ]
  }
}
```
