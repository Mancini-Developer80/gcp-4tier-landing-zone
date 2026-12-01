output "network_vpc_id" {
  description = "VPC ID imported from tier 2-networking remote state"
  value       = data.terraform_remote_state.networking.outputs.vpc_id
}

output "workload_service_accounts" {
  description = "Service account emails created per environment"
  value       = { for k, sa in google_service_account.env_workload_sa : k => sa.email }
}