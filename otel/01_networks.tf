resource "google_compute_network" "otel_k8s_network" {
  project = module.project-factory.project_id

  name = "k8s-network"

  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "otel_k8s_subnetwork" {
  project = module.project-factory.project_id

  ip_cidr_range = "10.132.0.0/20"
  name          = "k8s-subnetwork"
  network       = google_compute_network.otel_k8s_network.id

  region = var.region
}

# Create a Cloud NAT so the private GKE cluster has outbound internet access.
resource "google_compute_router" "otel_k8s_router" {
  project = module.project-factory.project_id

  name    = "k8s-router"
  network = google_compute_network.otel_k8s_network.id

  region = google_compute_subnetwork.otel_k8s_subnetwork.region
}

resource "google_compute_router_nat" "otel_k8s_nat" {
  project = module.project-factory.project_id

  name                               = "k8s-nat"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  router                             = google_compute_router.otel_k8s_router.name

  region                 = google_compute_router.otel_k8s_router.region
  nat_ip_allocate_option = "AUTO_ONLY"
}
