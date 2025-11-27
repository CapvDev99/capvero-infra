# Capvero Infrastructure

Infrastructure as Code (IaC) für die Capvero SaaS-Plattform mit Terraform auf Google Cloud Platform.

## Überblick

Dieses Repository enthält die vollständige Infrastruktur-Definition für die Capvero-Plattform, einschließlich:

- **Cloud Run** - Serverless Container für Frontend und Backend
- **Cloud SQL** - Verwaltete PostgreSQL-Datenbank
- **Cloud Storage** - Objektspeicher für Exporte und Assets
- **Load Balancer** - Globaler HTTPS Load Balancer
- **IAM** - Identity and Access Management
- **Networking** - VPC, Subnets, Firewall-Regeln

## Projektstruktur

```
capvero-infra/
├── environments/               # Umgebungsspezifische Konfigurationen
│   ├── dev/                   # Entwicklungsumgebung
│   ├── stage/                 # Staging-Umgebung
│   └── prod/                  # Produktionsumgebung
├── modules/                   # Wiederverwendbare Terraform-Module
│   ├── cloud_run/            # Cloud Run Service
│   ├── cloud_sql/            # Cloud SQL PostgreSQL
│   ├── iam/                  # IAM Rollen & Service Accounts
│   ├── networking/           # VPC, Load Balancer, DNS
│   └── storage/              # Cloud Storage Buckets
└── main.tf                   # Globale Konfiguration
```

## Voraussetzungen

### Software

- [Terraform](https://www.terraform.io/downloads) >= 1.6.0
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) (gcloud)
- Authentifizierung mit Google Cloud

### Google Cloud Projekt

1. Erstellen Sie ein neues GCP-Projekt oder verwenden Sie ein bestehendes
2. Aktivieren Sie die erforderlichen APIs:
   ```bash
   gcloud services enable compute.googleapis.com
   gcloud services enable run.googleapis.com
   gcloud services enable sqladmin.googleapis.com
   gcloud services enable storage.googleapis.com
   gcloud services enable artifactregistry.googleapis.com
   gcloud services enable cloudresourcemanager.googleapis.com
   gcloud services enable iam.googleapis.com
   ```

3. Authentifizieren Sie sich:
   ```bash
   gcloud auth application-default login
   ```

## Verwendung

### Initialisierung

```bash
cd environments/dev
terraform init
```

### Planung

```bash
terraform plan -var-file="terraform.tfvars"
```

### Anwendung

```bash
terraform apply -var-file="terraform.tfvars"
```

### Zerstörung

```bash
terraform destroy -var-file="terraform.tfvars"
```

## Umgebungen

### Development (dev)

- Minimale Ressourcen für Kosteneffizienz
- Cloud Run: min-instances=0, max-instances=3
- Cloud SQL: db-f1-micro, keine Backups
- Öffentlich zugänglich für Tests

### Staging (stage)

- Produktionsähnliche Konfiguration
- Cloud Run: min-instances=0, max-instances=5
- Cloud SQL: db-g1-small, tägliche Backups
- Authentifizierung erforderlich

### Production (prod)

- Hochverfügbarkeit und Performance
- Cloud Run: min-instances=1, max-instances=10
- Cloud SQL: db-custom-2-7680, stündliche Backups, Hochverfügbarkeit
- Multi-Region-Replikation
- Strikte Sicherheitsrichtlinien

## Terraform State

Der Terraform State wird in einem Google Cloud Storage Bucket gespeichert:

```hcl
terraform {
  backend "gcs" {
    bucket = "capvero-terraform-state"
    prefix = "terraform/state"
  }
}
```

## Secrets Management

Sensible Daten werden über Google Secret Manager verwaltet:

- Datenbank-Passwörter
- API-Keys
- JWT-Secrets

## Kosten-Schätzung

### Development
- Cloud Run: ~5-10 CHF/Monat
- Cloud SQL: ~10-15 CHF/Monat
- Storage: ~1-2 CHF/Monat
- **Total: ~20-30 CHF/Monat**

### Production
- Cloud Run: ~50-100 CHF/Monat
- Cloud SQL: ~200-300 CHF/Monat
- Storage: ~10-20 CHF/Monat
- Load Balancer: ~20-30 CHF/Monat
- **Total: ~300-500 CHF/Monat**

## Sicherheit

- Alle Ressourcen sind standardmäßig privat
- HTTPS erzwungen über Load Balancer
- Least-Privilege IAM-Rollen
- Verschlüsselung at-rest und in-transit
- Regelmäßige Backups und Point-in-Time Recovery

## Monitoring & Logging

- Cloud Monitoring für Metriken
- Cloud Logging für Logs
- Uptime Checks für Verfügbarkeit
- Alerting bei Problemen

## Lizenz

Proprietary - Capvero © 2025
