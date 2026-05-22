terraform {
  required_version = ">= 1.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.0.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 5.0.0"
    }
    grafana = {
      source  = "grafana/grafana"
      version = "4.5.2"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.13.2"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.30.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.10.0"
    }
  }
}

# Configure the Kubernetes and Helm providers with OAuth2 access token.
# Reference: https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/client_config#example-usage-configure-kubernetes-provider-with-oauth2-access-token
data "google_client_config" "current" {}

# FIXME This generates the following error when `provision_otel_demo` transitions from `true` to `false`:
# Kubernetes cluster unreachable: invalid configuration: no configuration has been provided, try setting KUBERNETES_MASTER environment variable
#
# How to handle this use case gracefully, so users are not forced to `terraform destroy` the whole demo when they just want to remove the
# OpenTelemetry component? 
provider "kubernetes" {
  host = var.provision_otel_demo ? "https://${module.open_telemetry_demo[0].k8s_endpoint}" : null

  token = data.google_client_config.current.access_token

  cluster_ca_certificate = var.provision_otel_demo ? base64decode(
    module.open_telemetry_demo[0].k8s_master_auth_cluster_ca_certificate
  ) : null
}

provider "helm" {
  kubernetes = {
    host = var.provision_otel_demo ? "https://${module.open_telemetry_demo[0].k8s_endpoint}" : null

    token = data.google_client_config.current.access_token

    cluster_ca_certificate = var.provision_otel_demo ? base64decode(
      module.open_telemetry_demo[0].k8s_master_auth_cluster_ca_certificate
    ) : null
  }
}
