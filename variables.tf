variable "org_id" {
  description = "The Organization ID"
  type        = string
}

variable "billing_account" {
  description = "The ID of the Billing Account to associate this project with"
  type        = string
}

variable "notification_channel" {
  description = "The email where notification alerts are sent"
  type        = string
  default     = "no-reply@gmail.com"
}

variable "gcp_service_list" {
  description = "The list of APIs necessary for the project"
  type        = list(string)
  default = [
    "cloudasset.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "cloudscheduler.googleapis.com",
    "compute.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "cloudtrace.googleapis.com",
    "orgpolicy.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "servicehealth.googleapis.com",
    "serviceusage.googleapis.com",
    "observability.googleapis.com",
    "telemetry.googleapis.com"
  ]
}

variable "boolean_org_policies" {
  description = "The list of boolean Org Policies necessary for the project"
  type        = list(string)
  default = [
    "compute.requireOsLogin",
    "compute.requireShieldedVm",
    "compute.disableSerialPortAccess",
  ]
}

variable "list_org_policies" {
  description = "The list of list Org Policies necessary for the project"
  type        = list(string)
  default = [
    "iam.allowedPolicyMemberDomains",
    "compute.vmExternalIpAccess",
  ]
}

variable "region" {
  description = "The default region to provision resources in"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The default zone to provision resources in"
  type        = string
  default     = "us-central1-a"
}

variable "provision_otel_demo" {
  description = "Whether to provision the OpenTelemetry demo, running in a GKE Autopilot cluster"
  type        = bool
  default     = false
}
