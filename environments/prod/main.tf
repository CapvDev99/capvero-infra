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

# Cloud SQL Instance (Production)
module "database" {
  source = "../../modules/cloud_sql"

  project_id         = var.project_id
  region             = var.region
  instance_name      = "capvero-db-prod"
  database_version   = "POSTGRES_15"
  tier               = "db-custom-2-7680"  # 2 vCPU, 7.5 GB RAM
  disk_size          = 100
  availability_type  = "REGIONAL"  # High availability
  backup_enabled     = true
  database_name      = "capvero"
}

# Backend Cloud Run Service (Production)
module "backend" {
  source = "../../modules/cloud_run"

  project_id   = var.project_id
  region       = var.region
  service_name = "capvero-backend"
  image        = "${var.region}-docker.pkg.dev/${var.project_id}/capvero/capvero-backend:latest"
  
  environment_variables = {
    ENVIRONMENT  = "production"
    DATABASE_URL = module.database.database_url
    SECRET_KEY   = var.secret_key
  }

  min_instances = 1  # Always at least 1 instance running
  max_instances = 10
  memory        = "1Gi"
  cpu           = "2"
  timeout       = 300

  allow_unauthenticated = true
}

# Frontend Cloud Run Service (Production)
module "frontend" {
  source = "../../modules/cloud_run"

  project_id   = var.project_id
  region       = var.region
  service_name = "capvero-frontend"
  image        = "${var.region}-docker.pkg.dev/${var.project_id}/capvero/capvero-frontend:latest"
  
  environment_variables = {
    NEXT_PUBLIC_API_URL = "https://api.capvero.io"
    NEXT_PUBLIC_APP_URL = "https://app.capvero.io"
  }

  min_instances = 1
  max_instances = 10
  memory        = "1Gi"
  cpu           = "2"
  timeout       = 60

  allow_unauthenticated = true
}

# Storage Bucket for Exports (Production)
module "exports_storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  location      = "EU"
  bucket_name   = "${var.project_id}-capvero-exports"
  storage_class = "STANDARD"
  
  versioning_enabled = true

  lifecycle_rules = [
    {
      action = {
        type          = "SetStorageClass"
        storage_class = "NEARLINE"
      }
      condition = {
        age = 90
      }
    },
    {
      action = {
        type = "Delete"
      }
      condition = {
        age = 365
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
