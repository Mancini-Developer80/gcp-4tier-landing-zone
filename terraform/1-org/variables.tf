variable "project_id" {
  description = "Seed project ID used for quota and API billing"
  type        = string
  default     = "prj-lz-lab-seed"
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "europe-west3"
}

variable "folder_id" {
  description = "Target showcase folder numeric ID"
  type        = string
  default     = "509789588399"
}