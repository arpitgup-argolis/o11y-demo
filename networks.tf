resource "google_compute_network" "default_networks" {
  for_each = module.project-factory

  project                 = each.value.project_id
  name                    = "default"
  auto_create_subnetworks = true
}

resource "google_compute_router" "router" {
  project = module.project-factory["project-a"].project_id

  name    = "my-router"
  region  = var.region
  network = google_compute_network.default_networks["project-a"].name
}

resource "google_compute_router_nat" "nat" {
  project = module.project-factory["project-a"].project_id

  name                               = "my-router-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
