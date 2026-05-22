# Demonstrate Prometheus-style monitoring for Cloud Run services with the Managed Service for
# Prometheus sidecar.
#
# The sample app exposes the following metrics:
# - `example_requests_total`: The total number of HTTP requests by status code and method (counter).
# - `example_random_numbers`: A histogram of normally distributed random numbers (histogram). This
#   will render in Monarch as:
#   - `example_random_numbers_bucket`
#   - `example_random_numbers_count`
#   - `example_random_numbers_sum`
#
# In addition to the sample app metrics, the Managed Service for Prometheus sidecar reports the
# following metrics about itself to Cloud Monitoring:
#
# - `agent_uptime`: The uptime of the sidecar collector (counter).
# - `agent_memory_usage`: The memory being consumed by the sidecar collector (gauge).
# - `agent_api_request_count`: The number of API requests from the sidecar collector (counter).
# - `agent_monitoring_point_count`: The number of metric points written to Cloud Monitoring by the 
#   sidecar collector (counter).
#
# Sources :
# - https://cloud.google.com/stackdriver/docs/managed-prometheus/cloudrun-sidecar#custom-configuration

#####################################################
# Store custom `RunMonitoring` configuration for GMP sidecar in Secret.
#####################################################

resource "google_secret_manager_secret" "gmp_config" {
  project = module.project-factory["project-b"].project_id

  secret_id = "gmp-config"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "gmp_config" {
  secret      = google_secret_manager_secret.gmp_config.id
  secret_data = <<-EOT
    apiVersion: monitoring.googleapis.com/v1beta
    kind: RunMonitoring
    metadata:
      name: run-gmp-sidecar
    spec:
      endpoints:
      - port: 1234 # The sample app exposes metrics on port 1234...
        path: /metrics # ...and `/metrics` endpoint.
        interval: 10s
      targetLabels: # Add the `service` and `revision` metadata labels to every metric scraped.
        metadata:
        - service
        - revision
  EOT
}

#####################################################
# Host Prometheus example app with GMP Sidecar.
#####################################################

# Use a dedicated SA for the Prometheus example app.
resource "google_service_account" "prometheus_example_app" {
  account_id   = "prom-example-app-sa"
  display_name = "Prometheus Example App Service Account"
  project      = module.project-factory["project-b"].project_id
}

# Grant the Prometheus example app Service Account just enough permissions.
resource "google_project_iam_member" "prometheus_example_app_sa_roles" {
  for_each = toset([
    "roles/monitoring.metricWriter",      # Write metrics.
    "roles/logging.logWriter",            # Write logs.
    "roles/secretmanager.secretAccessor", # Read `RunMonitoring` configuration for GMP sidecar.
  ])
  project = module.project-factory["project-b"].project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.prometheus_example_app.email}"
}

resource "google_cloud_run_v2_service" "prometheus_example_app" {
  name                = "prometheus-example-app"
  location            = var.region
  project             = module.project-factory["project-b"].project_id
  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_ALL"

  template {
    service_account = google_service_account.prometheus_example_app.email

    containers {
      name = "app"
      # Use known, public image instead of building our own.
      image   = "nilebox/prometheus-example-app@sha256:dab60d038c5d6915af5bcbe5f0279a22b95a8c8be254153e22d7cd81b21b84c5"
      command = ["/main", "--process-metrics", "--go-metrics"]
      # The app listens on port 1234.
      ports {
        container_port = 1234
      }
      liveness_probe {
        http_get {
          path = "/metrics"
          port = 1234
        }
      }
      resources {
        # Use instance-based billing for maximum reliability (vs. request-based billing by default).
        #
        # Sources:
        # - https://cloud.google.com/stackdriver/docs/managed-prometheus/cloudrun-sidecar
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }
    }

    containers {
      name  = "collector"
      image = "us-docker.pkg.dev/cloud-ops-agents-artifacts/cloud-run-gmp-sidecar/cloud-run-gmp-sidecar:1.3.0"
      volume_mounts {
        name       = "gmp-config"
        mount_path = "/etc/rungmp/"
      }
      resources {
        # Use instance-based billing for maximum reliability (vs. request-based billing by default).
        #
        # Sources:
        # - https://cloud.google.com/stackdriver/docs/managed-prometheus/cloudrun-sidecar
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }
      depends_on = ["app"] # Wait for sample app to be ready before collecting metrics.
    }

    volumes {
      name = "gmp-config"
      secret {
        secret = google_secret_manager_secret.gmp_config.secret_id
        items {
          version = "latest"
          path    = "config.yaml"
        }
      }
    }

    scaling {
      max_instance_count = 1 # No need for more than one instance.
    }
  }
}
