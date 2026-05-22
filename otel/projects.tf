module "project-factory" {
  source  = "terraform-google-modules/project-factory/google"
  version = "~> 18.2"

  name              = var.project_name
  random_project_id = false
  folder_id         = var.folder_id
  org_id            = var.org_id
  billing_account   = var.billing_account
  activate_apis = [
    "compute.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "cloudtrace.googleapis.com",
    "container.googleapis.com",
  ]

  # Enable the Default Compute Engine Service Account. Otherwise, Argolis will automatically disable the default Service
  # Accounts upon enforcing the `iam.automaticIamGrantsForDefaultServiceAccounts` Organization Policy.
  # Required to create the Kubernetes cluster hosting the OpenTelemetry demo. 
  default_service_account     = "KEEP"
  deletion_policy             = "DELETE"
  disable_services_on_destroy = false
}
