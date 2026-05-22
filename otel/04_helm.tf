resource "helm_release" "opentelemetry_demo" {
  name  = "opentelemetry-demo"
  chart = "https://github.com/open-telemetry/opentelemetry-helm-charts/releases/download/opentelemetry-demo-${var.helm_chart_version}/opentelemetry-demo-${var.helm_chart_version}.tgz"

  namespace        = "otel-demo"
  create_namespace = true

  values = [
    templatefile("${path.module}/otel-demo-config-values.yaml.tftpl", {
      gcloud_project = module.project-factory.project_id
    })
  ]

  timeout = "600" # seconds = 10 minutes

  depends_on = [
    google_container_cluster.otel_demo
  ]
}
