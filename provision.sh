#!/usr/bin/env bash
set -exuo pipefail

# Retrieve your Organization ID and Billing Account ID.
ORG_ID=$(gcloud organizations list --format="value(ID)")
BILLING_ACCOUNT_ID=$(gcloud billing accounts list --format="value(ACCOUNT_ID)")

# Render `terraform.tfvars.sample` by replacing the placeholders in `terraform.tfvars`
# with their actual values, and save the results to `terraform.tfvars`.
GOOGLE_EMAIL=${GOOGLE_USERNAME:-no-reply}@google.com
cat terraform.tfvars.sample \
    | sed "s/<YOUR-ORG-ID>/${ORG_ID}/" \
    | sed "s/<YOUR-BILLING-ACCOUNT-ID>/${BILLING_ACCOUNT_ID}/" \
    | sed "s/<YOUR-GOOGLE-EMAIL>/${GOOGLE_EMAIL}/" \
    > terraform.tfvars

# Initiaze Terraform and provision the demo resources.
terraform init
terraform apply -auto-approve

#set default log and trace scopes
export central_obs_proj_id=$(gcloud projects list --filter="name:central-obs*" --format="value(projectId)")
gcloud config set project "${central_obs_proj_id}"
gcloud observability scopes update _Default --trace-scope=projects/"${central_obs_proj_id}"/locations/global/traceScopes/central-obs-trace-scope --location=global
gcloud observability scopes update _Default --log-scope=logging.googleapis.com/projects/"${central_obs_proj_id}"/locations/global/logScopes/central-obs-log-scope --location=global