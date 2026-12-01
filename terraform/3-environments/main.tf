data "terraform_remote_state" "networking" {
  backend = "gcs"
  config = {
    bucket = "bkt-lz-lab-tfstate-000000000000"
    prefix = "terraform/2-networking"
  }
}

resource "google_service_account" "env_workload_sa" {
  for_each = var.environments

  project      = var.project_id
  account_id   = "sa-lz-${each.key}-ew3"
  display_name = "Landing Zone ${upper(each.key)} Workload SA (${each.value.region})"
}