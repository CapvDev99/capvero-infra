variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "europe-west6"
}

variable "database_tier" {
  description = "Cloud SQL instance tier"
  type        = string
  default     = "db-f1-micro"
}

variable "database_name" {
  description = "Name of the PostgreSQL database"
  type        = string
  default     = "capvero_dev"
}

variable "database_user" {
  description = "Database user name"
  type        = string
  default     = "capvero"
}

variable "database_password" {
  description = "Database user password"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default = {
    environment = "development"
    project     = "capvero"
    managed_by  = "terraform"
  }
}
