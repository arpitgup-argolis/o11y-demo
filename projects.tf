resource "random_id" "random" {
  byte_length = 4
}

locals {
  project_names       = ["project-a", "project-b", "central-obs"]
  central_bucket_name = "central-bucket-${random_id.random.hex}"
}

module "project-factory" {
  for_each = toset(local.project_names)

  source  = "terraform-google-modules/project-factory/google"
  version = "~> 18.2"

  name                        = "${each.value}-${random_id.random.hex}"
  random_project_id           = false
  folder_id                   = google_folder.o11y-demo-folder.folder_id
  org_id                      = var.org_id
  billing_account             = var.billing_account
  activate_apis               = var.gcp_service_list
  disable_services_on_destroy = false
  deletion_policy             = "DELETE"
}

# Provision the OpenTelemetry demo conditionally, based on the value of `provision_otel_demo`.
module "open_telemetry_demo" {
  count = var.provision_otel_demo ? 1 : 0

  source          = "./otel"
  project_name    = "otel-${random_id.random.hex}"
  region          = var.region
  folder_id       = google_folder.o11y-demo-folder.folder_id
  org_id          = var.org_id
  billing_account = var.billing_account
}
