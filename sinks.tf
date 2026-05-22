# Folder sink to central project
resource "google_logging_folder_sink" "obs_folder_sink" {
  name               = "obs-folder-central-obs-project"
  description        = "This sink will capture logs at the folder level and ship them to the centralized observability project"
  folder             = google_folder.o11y-demo-folder.name
  destination        = "logging.googleapis.com/projects/${module.project-factory["central-obs"].project_id}"
  include_children   = true
  intercept_children = true
}

# Set up project-specific log routing in Central Obs Project
resource "google_logging_project_sink" "project_a_logs_to_bucket" {
  name                   = "project_a_logs_to_bucket"
  project                = module.project-factory["central-obs"].project_id
  destination            = "logging.googleapis.com/${google_logging_project_bucket_config.project_a_bucket.id}"
  filter                 = "logName =~ \"projects/${module.project-factory["project-a"].project_id}\""
  unique_writer_identity = true
}

resource "google_logging_project_sink" "project_b_logs_to_bucket" {
  name                   = "project_b_logs_to_bucket"
  project                = module.project-factory["central-obs"].project_id
  destination            = "logging.googleapis.com/${google_logging_project_bucket_config.project_b_bucket.id}"
  filter                 = "logName =~ \"projects/${module.project-factory["project-b"].project_id}\""
  unique_writer_identity = true
}

resource "google_logging_project_sink" "otel_project_logs_to_bucket" {
  count                  = var.provision_otel_demo ? 1 : 0
  name                   = "otel_project_logs_to_bucket"
  project                = module.project-factory["central-obs"].project_id
  destination            = "logging.googleapis.com/${google_logging_project_bucket_config.otel_project_bucket[0].id}"
  filter                 = "logName =~ \"projects/${module.open_telemetry_demo[0].project_id}\""
  unique_writer_identity = true
}

#### IAM PERMISSIONS
# Required roles detailed here:
# https://cloud.google.com/logging/docs/export/configure_export_v2#stopping_logs_ingestion
# Because our sink uses a `unique_writer`, we must grant that writer access to the bucket.
resource "google_project_iam_member" "obs_folder_bucket_writer" {
  depends_on = [module.project-factory]
  project    = module.project-factory["central-obs"].project_id
  role       = "roles/logging.bucketWriter"
  member     = google_logging_folder_sink.obs_folder_sink.writer_identity
}
/*
resource "google_project_iam_member" "project_b_bucket_writer" {
  project = module.project-factory["central-obs"].project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_folder_sink.obs_folder_sink.writer_identity
}

resource "google_project_iam_member" "otel_project_bucket_writer" {
  count = var.provision_otel_demo ? 1 : 0
  project = module.project-factory["central-obs"].project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_folder_sink.obs_folder_sink.writer_identity
}
*/
# Because our sink uses a `unique_writer`, we must grant that writer access to the Log.
resource "google_project_iam_member" "obs_folder_log_writer" {
  depends_on = [module.project-factory]
  project    = module.project-factory["central-obs"].project_id
  role       = "roles/logging.logWriter"
  member     = google_logging_folder_sink.obs_folder_sink.writer_identity
}
/*
resource "google_project_iam_member" "project_b_log_writer" {
  project = module.project-factory["central-obs"].project_id
  role    = "roles/logging.logWriter"
  member  = google_logging_folder_sink.obs_folder_sink.writer_identity
}

resource "google_project_iam_member" "otel_project_log_writer" {
  count = var.provision_otel_demo ? 1 : 0
  project = module.project-factory["central-obs"].project_id
  role    = "roles/logging.logWriter"
  member  = google_logging_project_sink.otel_project_sink[0].writer_identity
}
*/