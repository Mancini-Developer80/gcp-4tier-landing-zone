terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project               = var.network_project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}