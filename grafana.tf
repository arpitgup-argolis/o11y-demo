# Provision a secure Grafana instance on Cloud Run,
# with a Data Source pointing to Managed Service for Prometheus.
#
# Based on:
# - https://cloud.google.com/stackdriver/docs/managed-prometheus/query#ui-grafana

#####################################################
# Grafana instance
#####################################################

/* COMMENTING OUT UNTIL DEPLOYMENT CAN BE CLEANED UP

# Replace the default `admin` password with a newer, more secure one.
resource "random_password" "grafana_admin_password" {
  length = 24
}

# Use a dedicated SA instead of the default Compute Engine SA for better security.
resource "google_service_account" "grafana" {
  account_id   = "grafana-sa"
  display_name = "Grafana Service Account"
  project      = module.project-factory["central-obs"].project_id
}

resource "google_cloud_run_v2_service" "grafana" {
  name     = "grafana"
  location = var.region
  project  = module.project-factory["central-obs"].project_id

  ingress = "INGRESS_TRAFFIC_ALL"

  template {
    service_account = google_service_account.grafana.email

    containers {
      image = "grafana/grafana:12.0"

      ports {
        container_port = 3000
      }

      # Configure Grafana through environment variables.
      env {
        name  = "GF_SECURITY_ADMIN_USER"
        value = "admin"
      }
      env {
        name  = "GF_SECURITY_ADMIN_PASSWORD"
        value = random_password.grafana_admin_password.result
      }

      resources {
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }

      liveness_probe {
        http_get {
          path = "/api/health"
        }
      }
    }

    scaling {
      max_instance_count = 2
      min_instance_count = 0
    }
  }
}

# Allow unauthenticated access
# Source: https://cloud.google.com/run/docs/samples/cloudrun-access-control-parent-tag
resource "google_cloud_run_service_iam_binding" "grafana" {
  location = google_cloud_run_v2_service.grafana.location
  project  = module.project-factory["central-obs"].project_id

  service = google_cloud_run_v2_service.grafana.name

  role = "roles/run.invoker"
  members = [
    "allUsers"
  ]
}

#####################################################
# Grafana resources, e.g. Data Sources and Service Accounts
#####################################################

# Configure the Grafana provider with basic auth and the new, secure random password.
provider "grafana" {
  url  = google_cloud_run_v2_service.grafana.uri
  auth = "admin:${random_password.grafana_admin_password.result}"
}

# Wait for Cloud Run instance to be up and healthy before sending requests
# to Grafana API to create resources like Data Sources, Service Accounts,
# or Dashboards. This prevents provisioning errors like:
#
# │ Error: &{ <nil> } (*models.ErrorResponseBody) is not supported by the TextConsumer, can be resolved by supporting TextUnmarshaler interface
# │ 
# │   with grafana_data_source.managed_prometheus,
# │   on grafana.tf line 98, in resource "grafana_data_source" "managed_prometheus":
# │   98: resource "grafana_data_source" "managed_prometheus" {
# |
resource "time_sleep" "wait_for_grafana_api" {
  depends_on = [
    google_cloud_run_v2_service.grafana,
  ]

  create_duration = "70s" # "1m" works most of the time, but not always.
}

# Create a placeholder for the Managed Service for Prometheus data source.
# Data Source Syncer will be responsible for setting most of the attributes.
resource "grafana_data_source" "managed_prometheus" {
  name = "Managed Service for Prometheus"
  type = "prometheus"
  url  = "http://localhost:9090" # Required. Can be anything. Will be overridden by Data Source Syncer.

  depends_on = [
    time_sleep.wait_for_grafana_api,
  ]

  # Ignore any changes to `url`, as Data Source Syncer will override the default value above.
  lifecycle {
    ignore_changes = [
      url,
      json_data_encoded,
    ]
  }

  # The remaining attributes will be set by Data Source Syncer.
}

# Create a Service Account and a token for the Data Source Syncer.

resource "grafana_service_account" "data_source_syncer" {
  name = "Data Source Syncer"
  role = "Admin"

  depends_on = [
    time_sleep.wait_for_grafana_api,
  ]
}

resource "grafana_service_account_token" "data_source_syncer" {
  name               = "Data Source Syncer Token"
  service_account_id = grafana_service_account.data_source_syncer.id
}

# Store the token in Secret Manager.

resource "google_secret_manager_secret" "datasource-syncer" {
  project = module.project-factory["central-obs"].project_id

  secret_id = "datasource-syncer"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "datasource-syncer" {
  secret      = google_secret_manager_secret.datasource-syncer.id
  secret_data = grafana_service_account_token.data_source_syncer.key
}

resource "grafana_dashboard" "samples" {
  for_each = fileset("${path.module}/dashboards/grafana", "*.json")
  config_json = templatefile(
    "${path.module}/dashboards/grafana/${each.key}", { prometheus_data_source_uid = grafana_data_source.managed_prometheus.uid }
  )

  depends_on = [
    time_sleep.wait_for_grafana_api,
  ]
}

#####################################################
# Data Source Syncer
#####################################################

# Create a Cloud Run Job for Data Source Syncer, as well as a dedicated SA.

resource "google_service_account" "gmp_ds_syncer" {
  project    = module.project-factory["central-obs"].project_id
  account_id = "gmp-ds-syncer-sa"
  disabled   = false
}

resource "google_project_iam_member" "gmp_ds_syncer" {
  for_each = toset([
    "roles/monitoring.viewer",
    "roles/iam.serviceAccountTokenCreator",
    "roles/secretmanager.secretAccessor",
    "roles/run.invoker",
  ])
  project = module.project-factory["central-obs"].project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.gmp_ds_syncer.email}"
}

resource "google_cloud_run_v2_job" "datasource_syncer" {
  name     = "datasource-syncer-job"
  location = var.region
  project  = module.project-factory["central-obs"].project_id

  template {
    task_count = 1

    template {
      service_account = google_service_account.gmp_ds_syncer.email

      containers {
        name  = "datasource-syncer"
        image = "gke.gcr.io/prometheus-engine/datasource-syncer:v0.15.3-gke.0"
        args = [
          "--datasource-uids=${grafana_data_source.managed_prometheus.uid}",
          "--grafana-api-endpoint=${google_cloud_run_v2_service.grafana.uri}",
          "--project-id=${module.project-factory["central-obs"].project_id}",
        ]

        env {
          name = "GRAFANA_SERVICE_ACCOUNT_TOKEN"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.datasource-syncer.secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }

  # The Job needs permissions to run, which are granted in gmp_ds_syncer.
  # It also needs the secret to exist before it can mount it.
  depends_on = [
    google_project_iam_member.gmp_ds_syncer,
    google_secret_manager_secret_version.datasource-syncer,
  ]
}


# Create a Cloud Scheduler job to run Data Source Syncer on a regular basis, and execute it once manually to avoid having to wait 10 minutes.
resource "google_cloud_scheduler_job" "datasource_syncer" {
  name        = "datasource-syncer"
  description = "Triggers the datasource-syncer Cloud Run job every 10 minutes."
  region      = var.region
  project     = module.project-factory["central-obs"].project_id

  schedule  = "* /10 * * * *"       # DELETE SPACE AFTER FIRST * WHEN EDITING
  time_zone = "Etc/UTC"
  http_target {
    http_method = "POST"
    uri         = "https://${var.region}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${module.project-factory["central-obs"].project_id}/jobs/${google_cloud_run_v2_job.datasource_syncer.name}:run"

    oauth_token {
      service_account_email = google_service_account.gmp_ds_syncer.email
    }
  }
}

module "run_datasource_syncer_scheduled_job_once" {
  source          = "terraform-google-modules/gcloud/google"
  create_cmd_body = "scheduler jobs run ${google_cloud_scheduler_job.datasource_syncer.name} --location ${var.region} --project ${module.project-factory["central-obs"].project_id}"
}

*/