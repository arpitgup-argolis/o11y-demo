resource "google_project_iam_member" "nginx_sa_metric_writer" {

  project = module.project-factory["project-a"].project_id
  role    = "roles/monitoring.metricWriter"

  member = "serviceAccount:${google_service_account.nginx.email}"
}

resource "google_project_iam_member" "nginx_sa_log_writer" {

  project = module.project-factory["project-a"].project_id
  role    = "roles/logging.logWriter"

  member = "serviceAccount:${google_service_account.nginx.email}"
}
