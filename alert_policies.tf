resource "google_monitoring_notification_channel" "email_channel" {
  display_name = "O11y Demo Notification Channel"
  project      = module.project-factory["central-obs"].project_id
  type         = "email"
  labels = {
    email_address = var.notification_channel
  }
  force_delete = false
}

# Alert when the CPU utilization of a VM instance is greater than 90% for over one minute
resource "google_monitoring_alert_policy" "CPU_Utilization" {
  display_name = "Nginx Server - CPU Utilization > 90%"
  project      = module.project-factory["central-obs"].project_id
  documentation {
    content = "The $${metric.display_name} of the $${resource.type} $${resource.label.instance_id} in $${resource.project} has exceeded 90% for over 1 minute."
  }
  combiner = "OR"
  conditions {
    display_name = "CPU Utililization"
    condition_threshold {
      comparison      = "COMPARISON_GT"
      duration        = "60s"
      filter          = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\" AND resource.type=\"gce_instance\""
      threshold_value = "0.9"
      trigger {
        count = "1"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email_channel.id]

  user_labels = {
    severity = "warning"
  }
}
