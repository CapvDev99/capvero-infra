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

# Enable required APIs
resource "google_project_service" "required_apis" {
  for_each = toset([
    "run.googleapis.com",
    "sqladmin.googleapis.com",
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "storage.googleapis.com",
  ])

  project = var.project_id
  service = each.value

  disable_on_destroy = false
}

# Artifact Registry for Docker images
resource "google_artifact_registry_repository" "capvero" {
  location      = var.region
  repository_id = "capvero"
  description   = "Docker repository for Capvero application"
  format        = "DOCKER"

  depends_on = [google_project_service.required_apis]
}

# Cloud SQL Instance
resource "google_sql_database_instance" "capvero_db" {
  name             = "capvero-db-dev"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier              = var.database_tier
    disk_size         = 10
    availability_type = "ZONAL"
    disk_type         = "PD_SSD"

    backup_configuration {
      enabled = false
    }

    ip_configuration {
      ipv4_enabled    = true
      private_network = null
      
      authorized_networks {
        name  = "allow-all"
        value = "0.0.0.0/0"
      }
    }
  }

  deletion_protection = false

  depends_on = [google_project_service.required_apis]
}

# Database
resource "google_sql_database" "capvero" {
  name     = var.database_name
  instance = google_sql_database_instance.capvero_db.name
}

# Database User
resource "google_sql_user" "capvero" {
  name     = var.database_user
  instance = google_sql_database_instance.capvero_db.name
  password = var.database_password
}

# Storage Bucket for Exports
resource "google_storage_bucket" "exports" {
  name          = "${var.project_id}-capvero-exports-dev"
  location      = "EU"
  storage_class = "STANDARD"
  force_destroy = true

  uniform_bucket_level_access = true

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 30
    }
  }

  depends_on = [google_project_service.required_apis]
}

# Outputs
output "database_connection_name" {
  description = "Database connection name for Cloud SQL Proxy"
  value       = google_sql_database_instance.capvero_db.connection_name
}

output "database_public_ip" {
  description = "Public IP address of the database"
  value       = google_sql_database_instance.capvero_db.public_ip_address
}

output "artifact_registry_url" {
  description = "Artifact Registry URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/capvero"
}

output "exports_bucket_name" {
  description = "Name of the exports storage bucket"
  value       = google_storage_bucket.exports.name
}
