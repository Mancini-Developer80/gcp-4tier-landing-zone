terraform {
  backend "gcs" {
    bucket = "bkt-lz-lab-tfstate-98289122064"
    prefix = "terraform/2-networking"
  }
}