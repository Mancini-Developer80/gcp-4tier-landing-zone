output "vpc_id" {
  description = "ID of the showcase custom VPC"
  value       = google_compute_network.lz_vpc.id
}

output "subnet_id" {
  description = "ID of the Frankfurt showcase subnetwork"
  value       = google_compute_subnetwork.showcase_subnet.id
}
