terraform {
  backend "gcs" {
    bucket = "tfstate-kubernetes-hardway-439211"
    prefix = "terraform-gcp/prod"
  }
}
