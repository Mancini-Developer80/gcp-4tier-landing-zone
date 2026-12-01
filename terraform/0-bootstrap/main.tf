locals {
  bootstrap_apis = toset([
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "serviceusage.googleapis.com",
    "cloudbilling.googleapis.com",
    "storage.googleapis.com",
    "orgpolicy.googleapis.com",
  ])
}

resource "google_project_service" "bootstrap_apis" {
  for_each = local.bootstrap_apis

  project            = var.project_id
  service            = each.key
  disable_on_destroy = false
}