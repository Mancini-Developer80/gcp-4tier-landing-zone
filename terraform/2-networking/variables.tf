variable "project_id" {
  description = "Seed project ID used for quota and API billing"
  type        = string
  default     = "prj-lz-lab-seed"
}

variable "network_project_id" {
  description = "Project ID where VPC, subnets, and firewall rules are created"
  type        = string
  default     = "prj-lz-lab-seed"
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "europe-west3"
}

variable "subnet_cidr" {
  description = "Primary IPv4 CIDR block for the Frankfurt showcase subnet"
  type        = string
  default     = "10.10.0.0/24"
}