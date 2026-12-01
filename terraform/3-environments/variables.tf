variable "project_id" {
  description = "Seed project ID used for quota and API billing"
  type        = string
  default     = "prj-lz-lab-seed"
}

variable "folder_id" {
  description = "Showcase folder numeric ID governed by org policies"
  type        = string
  default     = "509789588399"
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "europe-west3"
}

variable "environments" {
  description = "Map of logical environments and their regional configuration"
  type = map(object({
    region = string
    tier   = string
  }))
  default = {
    dev = {
      region = "europe-west3"
      tier   = "non-prod"
    }
    prod = {
      region = "europe-west3"
      tier   = "prod"
    }
  }
}