terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Cloud SQL Instance
module "database" {
  source = "../../modules/cloud_sql"

  project_id         = var.project_id
  region             = var.region
  instance_name      = "capvero-db-dev"
  database_version   = "POSTGRES_15"
  tier               = "db-f1-micro"
  disk_size          = 10
  availability_type  = "ZONAL"
  backup_enabled     = false
  database_name      = "capvero"
}

# Backend Cloud Run Service
module "backend" {
  source = "../../modules/cloud_run"

  project_id  = var.project_id
  region      = var.region
  service_name = "capvero-backend-dev"
  image       = "${var.region}-docker.pkg.dev/${var.project_id}/capvero/capvero-backend:latest"
  
  environment_variables = {
    ENVIRONMENT  = "development"
    DATABASE_URL = module.database.database_url
    SECRET_KEY   = var.secret_key
  }

  min_instances = 0
  max_instances = 3
  memory        = "512Mi"
  cpu           = "1"
  timeout       = 300

  allow_unauthenticated = true
}

# Frontend Cloud Run Service
module "frontend" {
  source = "../../modules/cloud_run"

  project_id   = var.project_id
  region       = var.region
  service_name = "capvero-frontend-dev"
  image        = "${var.region}-docker.pkg.dev/${var.project_id}/capvero/capvero-frontend:latest"
  
  environment_variables = {
    NEXT_PUBLIC_API_URL = module.backend.service_url
    NEXT_PUBLIC_APP_URL = "https://app-dev.capvero.io"
  }

  min_instances = 0
  max_instances = 3
  memory        = "512Mi"
  cpu           = "1"
  timeout       = 60

  allow_unauthenticated = true
}

# Storage Bucket for Exports
module "exports_storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  location      = "EU"
  bucket_name   = "${var.project_id}-capvero-exports-dev"
  storage_class = "STANDARD"

  lifecycle_rules = [
    {
      action = {
        type = "Delete"
      }
      condition = {
        age = 30
      }
    }
  ]
}

# Outputs
output "backend_url" {
  description = "Backend service URL"
  value       = module.backend.service_url
}

output "frontend_url" {
  description = "Frontend service URL"
  value       = module.frontend.service_url
}

output "database_connection" {
  description = "Database connection name"
  value       = module.database.instance_connection_name
  sensitive   = true
}
