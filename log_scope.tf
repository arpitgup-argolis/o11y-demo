resource "google_logging_log_scope" "centralized_log_scope_otel" {
  count      = var.provision_otel_demo ? 1 : 0
  depends_on = [module.open_telemetry_demo]
  parent     = "projects/central-obs-${random_id.random.hex}"
  location   = "global"
  name       = "central-obs-log-scope"
  resource_names = [
    "projects/central-obs-${random_id.random.hex}/locations/us-central1/buckets/project-a-logs/views/_AllLogs",
    "projects/central-obs-${random_id.random.hex}/locations/us-central1/buckets/project-b-logs/views/_AllLogs",
    "projects/central-obs-${random_id.random.hex}/locations/us-central1/buckets/otel-project-logs/views/_AllLogs",
    "projects/central-obs-${random_id.random.hex}/locations/global/buckets/_Default/views/_AllLogs"
  ]
  description = "A log scope for Project A, Project B, the OTEL project, and the Central Observability project"
}

resource "google_logging_log_scope" "centralized_log_scope" {
  count      = var.provision_otel_demo ? 0 : 1
  depends_on = [module.project-factory]
  parent     = "projects/central-obs-${random_id.random.hex}"
  location   = "global"
  name       = "central-obs-log-scope"
  resource_names = [
    "projects/central-obs-${random_id.random.hex}/locations/us-central1/buckets/project-a-logs/views/_AllLogs",
    "projects/central-obs-${random_id.random.hex}/locations/us-central1/buckets/project-b-logs/views/_AllLogs",
    "projects/central-obs-${random_id.random.hex}/locations/global/buckets/_Default/views/_AllLogs"
  ]
  description = "A log scope for Project A, Project B, and the Central Observability project"
}