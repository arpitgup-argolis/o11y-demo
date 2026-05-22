resource "google_logging_project_bucket_config" "central_obs_default_bucket" {
  project          = module.project-factory["central-obs"].project_id
  bucket_id        = "_Default"
  location         = "global"
  enable_analytics = true
}

resource "google_logging_project_bucket_config" "project_a_bucket" {
  project          = module.project-factory["central-obs"].project_id
  bucket_id        = "project-a-logs"
  location         = "us-central1"
  enable_analytics = true
}

resource "google_logging_project_bucket_config" "project_b_bucket" {
  project          = module.project-factory["central-obs"].project_id
  bucket_id        = "project-b-logs"
  location         = "us-central1"
  enable_analytics = true
}
resource "google_logging_project_bucket_config" "otel_project_bucket" {
  count            = var.provision_otel_demo ? 1 : 0
  project          = module.project-factory["central-obs"].project_id
  bucket_id        = "otel-project-logs"
  location         = "us-central1"
  enable_analytics = true
}