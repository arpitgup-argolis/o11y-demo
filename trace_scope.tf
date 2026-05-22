resource "google_observability_trace_scope" "observability_trace_scope_otel" {
  count          = var.provision_otel_demo ? 1 : 0
  depends_on     = [module.open_telemetry_demo]
  trace_scope_id = "central-obs-trace-scope"
  location       = "global"
  resource_names = [
    "projects/project-a-${random_id.random.hex}",
    "projects/project-b-${random_id.random.hex}",
    "projects/central-obs-${random_id.random.hex}",
    "projects/otel-${random_id.random.hex}",
  ]
  project     = "central-obs-${random_id.random.hex}"
  description = "A trace scope for Project A, Project B, the OTEL project, and the Central Observability project"
}

resource "google_observability_trace_scope" "observability_trace_scope" {
  count          = var.provision_otel_demo ? 0 : 1
  depends_on     = [module.project-factory]
  trace_scope_id = "central-obs-trace-scope"
  location       = "global"
  resource_names = [
    "projects/project-a-${random_id.random.hex}",
    "projects/project-b-${random_id.random.hex}",
    "projects/central-obs-${random_id.random.hex}",
  ]
  project     = "central-obs-${random_id.random.hex}"
  description = "A trace scope for Project A, Project B, and the Central Observability project"
}
