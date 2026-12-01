terraform {
  backend "gcs" {
    bucket = "bkt-lz-lab-tfstate-000000000000"
    prefix = "terraform/2-networking"
  }
}