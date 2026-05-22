resource "google_container_cluster" "otel_demo" {
  project = module.project-factory.project_id

  name = "otel-demo"

  enable_autopilot = true # Provisioning can take up to 10 minutes.

  location = var.region

  network    = google_compute_network.otel_k8s_network.id
  subnetwork = google_compute_subnetwork.otel_k8s_subnetwork.id

  private_cluster_config {
    enable_private_nodes = true
  }

  # On version 5.0.0+ of the provider, you must explicitly set `deletion_protection = false`
  # and run `terraform apply` to write the field to state in order to destroy a cluster.
  # Allow the cluster to be deleted from the beginning, so demo users can run `terraform destroy`
  # without any modifications to these Terraform scripts.
  deletion_protection = false

  depends_on = [
    google_compute_router_nat.otel_k8s_nat # so K8s resources can pull Docker images
  ]
}
