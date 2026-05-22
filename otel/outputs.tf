output "k8s_endpoint" {
  value = resource.google_container_cluster.otel_demo.endpoint
}

output "k8s_master_auth_cluster_ca_certificate" {
  value = google_container_cluster.otel_demo.master_auth[0].cluster_ca_certificate
}

output "project_id" {
  value = module.project-factory.project_id
}
