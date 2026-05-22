variable "org_id" {
  description = "The Organization ID"
  type        = string
}

variable "billing_account" {
  description = "The ID of the Billing Account to associate this project with"
  type        = string
}

variable "region" {
  description = "The default region to provision resources in"
  type        = string
}

variable "project_name" {
  description = "The Project name"
  type        = string
}

variable "folder_id" {
  description = "The parent Folder ID"
  type        = string
}

variable "helm_chart_version" {
  description = "The version of the Helm chart to use"
  type        = string
  default     = "0.38.4" # Check the latest version of `opentelemetry-demo-` at https://github.com/open-telemetry/opentelemetry-helm-charts/releases
}
