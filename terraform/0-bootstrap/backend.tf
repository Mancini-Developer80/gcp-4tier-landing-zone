terraform {
  backend "gcs" {
    bucket = "bkt-lz-lab-tfstate-98289122064"
    prefix = "terraform/0-bootstrap"
  }
}