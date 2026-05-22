resource "time_sleep" "wait_30_seconds" {
  depends_on = [
    google_compute_network.default_networks,
    google_project_organization_policy.list_policy,
    google_project_organization_policy.boolean_policy,
  ]

  create_duration = "30s"
}

resource "google_compute_firewall" "gce-firewall" {
  name    = "gce-firewall"
  network = google_compute_network.default_networks["project-a"].name
  project = module.project-factory["project-a"].project_id

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["80", "22"]
  }

  source_ranges = ["0.0.0.0/0"]
  source_tags   = ["webserver"]
}

resource "google_service_account" "nginx" {
  account_id   = "nginx-sa"
  display_name = "Custom SA for Nginx VM Instance"
  project      = module.project-factory["project-a"].project_id
}

resource "google_compute_instance" "nginx" {
  name                      = "debian-nginx"
  machine_type              = "n2-standard-2"
  zone                      = var.zone
  allow_stopping_for_update = true
  project                   = module.project-factory["project-a"].project_id

  tags = ["webserver"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      labels = {
        my_label = "o11y_demo"
      }
    }
  }

  network_interface {
    network = google_compute_network.default_networks["project-a"].name
  }

  metadata_startup_script = file("./scripts/nginx-cloud-ops-config.sh")

  service_account {
    # Google recommends custom service accounts that have cloud-platform scope and permissions granted via IAM Roles.
    email  = google_service_account.nginx.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot = true
  }

  desired_status = "RUNNING"

  depends_on = [
    time_sleep.wait_30_seconds,
  ]
}

resource "google_service_account" "apache" {
  account_id   = "apache-sa"
  display_name = "Custom SA for Apache VM Instance"
  project      = module.project-factory["project-a"].project_id
}

resource "google_compute_instance" "apache" {
  name                      = "ubuntu-app"
  machine_type              = "n2-standard-2"
  zone                      = var.zone
  allow_stopping_for_update = true
  project                   = module.project-factory["project-a"].project_id

  tags = ["appserver"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      labels = {
        my_label = "o11y_demo"
      }
    }
  }

  network_interface {
    network = google_compute_network.default_networks["project-a"].name
  }

  metadata_startup_script = "sudo apt-get update -y; sudo apt-get install apache2-utils -y"

  service_account {
    # Google recommends custom service accounts that have cloud-platform scope and permissions granted via IAM Roles.
    email  = google_service_account.apache.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot = true
  }

  desired_status = "RUNNING"

  depends_on = [
    time_sleep.wait_30_seconds,
  ]
}
