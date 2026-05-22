resource "google_folder" "o11y-demo-folder" {
  display_name        = "o11y-demo-folder-${random_id.random.hex}"
  parent              = "organizations/${var.org_id}"
  deletion_protection = false
}
