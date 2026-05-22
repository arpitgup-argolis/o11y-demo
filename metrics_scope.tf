resource "google_monitoring_monitored_project" "add_project_a" {
  metrics_scope = module.project-factory["central-obs"].project_id
  name          = module.project-factory["project-a"].project_id
}

resource "google_monitoring_monitored_project" "add_project_b" {
  metrics_scope = module.project-factory["central-obs"].project_id
  name          = module.project-factory["project-b"].project_id
}

resource "google_monitoring_monitored_project" "add_otel_project" {
  count         = var.provision_otel_demo ? 1 : 0
  metrics_scope = module.project-factory["central-obs"].project_id
  name          = module.open_telemetry_demo[0].project_id
}