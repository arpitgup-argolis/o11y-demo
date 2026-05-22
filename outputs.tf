output "gce_project_id" {
  description = "The ID of the o11y project-a for the compute instances"
  value       = module.project-factory["project-a"].project_id
}

output "gke_project_id" {
  description = "The ID of the o11y project-b for GKE cluster"
  value       = module.project-factory["project-b"].project_id
}

output "central_project_id" {
  description = "The ID of the o11y central project"
  value       = module.project-factory["central-obs"].project_id
}

output "google_monitoring_notification_channel_name" {
  description = "Name of the created notification channel"
  value       = google_monitoring_notification_channel.email_channel.display_name
}

output "google_monitoring_notification_channel_id" {
  description = "ID of the created Slack notification channel"
  value       = google_monitoring_notification_channel.email_channel.id
  sensitive   = true
}

output "opentelemetry_project_id" {
  description = "The ID of the OpenTelemetry Demo project"
  value       = var.provision_otel_demo ? module.open_telemetry_demo[0].project_id : null
}

output "opentelemetry_frontendproxy_port_forward" {
  description = "Run this command to expose the `frontendproxy` service of the OpenTelemetry demo locally"
  value = var.provision_otel_demo ? join("; ", [
    "gcloud container clusters get-credentials otel-demo --region ${var.region} --project ${module.open_telemetry_demo[0].project_id}",
    "kubectl port-forward --namespace otel-demo svc/opentelemetry-demo-frontendproxy 8080:8080"
  ]) : null
}

/* COMMENTING OUT UNTIL GRAFANA DEPLOYMENT CAN BE CLEANED UP
output "grafana_endpoint" {
  description = "The endpoint of the Grafana instance"
  value       = google_cloud_run_v2_service.grafana.uri
}

output "grafana_admin_password" {
  description = "The password for the Grafana `admin` user"
  value       = random_password.grafana_admin_password.result
  sensitive   = true
}
*/