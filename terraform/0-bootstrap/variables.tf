variable "project_id" {
  description = "Bootstrap seed project ID in europe-west3"
  type        = string
  default     = "prj-lz-lab-seed"
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "europe-west3"
}

variable "org_id" {
  description = "GCP Organization ID"
  type        = string
  default     = "000000000000"
}

variable "folder_id" {
  description = "Showcase folder numeric ID"
  type        = string
  default     = "111111111111"
}