# Create a dedicated Service Account (vs. reusing the Default Compute Engine Service Account with too broad permissions,
# that might be disabled by an Org Policy in Argolis anyway).
resource "google_service_account" "otel_sa" {
  project = module.project-factory.project_id

  account_id   = "opentelemetry-demo"
  display_name = "OpenTelemetry Demo"
}

# Grant the OpenTelemetry Service Account enough permissions for Kubernetes metrics, logs and traces to show up
# in Cloud Operations.
#
# DO NOT use the `google_project_iam_binding` Terraform resource. It is authoritative for a given role, meaning existing
# principals with this specific role will lose their permissions if they are not listed here.
resource "google_project_iam_member" "otel_sa_k8s_observability" {
  for_each = toset([
    "roles/monitoring.metricWriter",
    "roles/logging.logWriter",
    "roles/cloudtrace.agent",
  ])

  project = module.project-factory.project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.otel_sa.email}"
}

# Set up authentication with Workload Identity.
#
# DO NOT use the `google_project_iam_binding` Terraform resource. It is authoritative for a given role, meaning existing
# principals with this specific role will lose their permissions if they are not listed here.
resource "google_service_account_iam_binding" "otel_sa_workload_identity_user" {
  service_account_id = "projects/${module.project-factory.project_id}/serviceAccounts/${google_service_account.otel_sa.email}"
  role               = "roles/iam.workloadIdentityUser"
  members = [
    "serviceAccount:${module.project-factory.project_id}.svc.id.goog[otel-demo/opentelemetry-demo-otelcol]",
  ]

  depends_on = [
    google_container_cluster.otel_demo, # The Identity Pool is created by the GKE cluster.
  ]
}
