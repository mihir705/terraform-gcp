terraform {
  backend "gcs" {
    bucket = "terraform-state-mycompany"
    prefix = "terraform-gcp/prod"
  }
}
