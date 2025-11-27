variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "europe-west6"
}

variable "secret_key" {
  description = "Secret key for JWT"
  type        = string
  sensitive   = true
}
