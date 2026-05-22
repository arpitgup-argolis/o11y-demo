# Observability (o11y) Demo

This demo lets Customer Engineers (CEs) demonstrate centralized monitoring, logging and alerting across multiple Google Cloud Platform (GCP) Projects.

## Resources

The main golink to keep in mind is [go/o11y-demo](http://goto/o11y-demo). It includes links to other resources, mainly:

1. The Terraform code (this repository, accessible at [go/o11y-demo-code](http://goto/o11y-demo-code)) that can easily be deployed to your Argolis environment with an admin account. See [Prerequisites](#prerequisites) and [Usage](#usage) below for full instructions on how to provision the resources.

1. The demo guide ([go/o11y-demo-guide](http://goto/o11y-demo-guide)) that provides step-by-step instructions on how to present the most important Cloud Operations features included in the demo.

## Architecture

At a very high level, here is the target architecture for `v0.1`:

![Logging](./docs/logging.svg)
![Monitoring](./docs/monitoring.svg)
![Networking](./docs/networking.svg)

## Prerequisites

- A functional [Argolis Environment](https://cloud-environments.googleplex.com/) to host the demo resources

- An Argolis user with enough permissions **at the Organization level** to:

  | Description | Role |
  | --- | --- |
  | Create and delete folders | Folder Creator (`roles/resourcemanager.folderCreator`) + Folder Editor (`roles/resourcemanager.folderEditor`) |
  | Create and delete projects | Project Creator (`roles/resourcemanager.projectCreator`) + Project Deleter (`roles/resourcemanager.projectDeleter`) |
  | Override Organization Policies at the project level | Organization Policy Administrator (`roles/orgpolicy.policyAdmin`) |

  The Admin user of your Argolis environment usually has these permissions. If not, they can easily be granted with:

  ```sh
  ORG_ID=$(gcloud organizations list --format="value(ID)")
  USERNAME=admin
  export GOOGLE_USERNAME=<YOUR-GOOGLE-USERNAME>  # replace with your corporate username, without the @google.com suffix
  ```

  Followed by:

  ```sh
  gcloud organizations add-iam-policy-binding ${ORG_ID} \
      --member="user:${USERNAME}@${GOOGLE_USERNAME}.altostrat.com" \
      --role="roles/resourcemanager.folderCreator"
  
  gcloud organizations add-iam-policy-binding ${ORG_ID} \
      --member="user:${USERNAME}@${GOOGLE_USERNAME}.altostrat.com" \
      --role="roles/resourcemanager.folderEditor"
  
  gcloud organizations add-iam-policy-binding ${ORG_ID} \
      --member="user:${USERNAME}@${GOOGLE_USERNAME}.altostrat.com" \
      --role="roles/resourcemanager.projectCreator"
  
  gcloud organizations add-iam-policy-binding ${ORG_ID} \
      --member="user:${USERNAME}@${GOOGLE_USERNAME}.altostrat.com" \
      --role="roles/resourcemanager.projectDeleter"
  
  gcloud organizations add-iam-policy-binding ${ORG_ID} \
      --member="user:${USERNAME}@${GOOGLE_USERNAME}.altostrat.com" \
      --role="roles/orgpolicy.policyAdmin"
  ```

  Then make sure you are indeed authenticated as the `admin` user before running any Terraform commands, for example with:

  ```sh
  $ gcloud auth list
  Credentialed Accounts

  ACTIVE: *
  ACCOUNT: admin@XXXXXXX.altostrat.com

  [...]]
  ```

- An existing GCP project with the following APIs enabled. The Terraform scripts will be executed against this project:
  - Cloud Billing API
  - Identity and Access Management (IAM) API
  - Cloud Resource Manager API
  - Service Usage API
  
  These APIs can be enabled with:
  ```sh
  gcloud services enable cloudbilling.googleapis.com
  gcloud services enable iam.googleapis.com
  gcloud services enable cloudresourcemanager.googleapis.com
  gcloud services enable serviceusage.googleapis.com
  ```

- Access to a development environment with Terraform `>= v1.7.0`. We recommend using [Cloud Shell](https://cloud.google.com/shell) as everything is pre-installed, with Terraform `v1.7.0` at the time of writing. Alternatively, you can also use/request a [Cloudtop](go/cloudtop), provision a dedicated [Cloud Workstation](https://cloud.google.com/workstations?hl=en) or work locally on your machine.

## Usage

1. From your development environment, for example a Cloud Shell opened under a user account with enough permissions, clone this repo with:

    ```sh
    git clone git@gitlab.com:google-cloud-ce/communities/o11y-demo/o11y-demo.git
    cd o11y-demo
    ```

1. If you have not done so already in a previous step, provide your corporate username (without the `@google.com` suffix) with:

    ```sh
    export GOOGLE_USERNAME=<YOUR-GOOGLE-USERNAME>
    ```

1. [Optional - OpenTelemetry] If you need the OpenTelemetry Demo (running on GKE Autopilot, in a dedicated project), set the related Terraform input variable with:

    ```sh
    export TF_VAR_provision_otel_demo=true
    ```

    Note: This is equivalent to appending `provision_otel_demo = true` to `terraform.tfvars`.

    Note: **The OpenTelemetry demo significantly increases the overall provisioning time**. The GKE Autopilot cluster itself requires approximately 10 minutes. The workloads (the actual demo) require more 5 minutes. So 15 extra minutes overall. Slightly less on `terraform destroy` but still significantly more than without the OpenTelemetry demo.

    Note: **The OpenTelemetry demo significantly increases the overall cost** too. Do not let it run for multiple hours/days if there is no immediate outcome. Otherwise, you risk overspending your monthly budget in Argolis. 

1. Finally, run the `provision.sh` script with:

    ```sh
    $ ./provision.sh

    [...]

    Apply complete! Resources: 80 added, 0 changed, 0 destroyed.

    Outputs:

    central_project_id = "project-c-8b369360"
    gce_project_id = "project-a-8b369360"
    gke_project_id = "project-b-8b369360"
    google_monitoring_notification_channel_id = <sensitive>
    google_monitoring_notification_channel_name = "O11y Demo Notification Channel"
    grafana_admin_password = <sensitive>
    grafana_endpoint = "https://grafana-i72nn6sdba-uc.a.run.app"
    ```

1. At this point, once all the resources are provisioned, feel free to iterate on the code base and run `terraform plan` or `terraform apply` when appropriate to test your changes. Your Terraform state is stored locally in your development environment (in the unversioned `terraform.state` file) and does not affect anyone else.

1. If you plan to demonstrate the integration between Grafana and Managed Service for Prometheus, retrieve the Grafana URL and admin password with:

    ```sh
    $ terraform output grafana_endpoint
    "https://grafana-XXXXXXXXXXX-uc.a.run.app"
    $ terraform output grafana_admin_password
    "d@-%GE<G1%AV3+hTyZh}onRO"
    ```

    Copy/paste the URL or `Ctrl + click` it to access the Grafana console, then confirm you are able to log in as `admin` with the password above (**without the double quotes**, e.g. `d@-%GE<G1%AV3+hTyZh}onRO`).

    ![Log in as `admin`](./docs/grafana-login-screen.png)

    ![The Grafana console](./docs/grafana-console.png)

    Then confirm a sample dashboard called **GCE VM Instances** shows up in **Dashboards**:

    ![Grafana dashboards](./docs/grafana-dashboards.png)

    ![GCE VM Instances dashboard](./docs/grafana-gce-vm-instances-dashboard.png)

1. [Optional - OpenTelemetry] If you requested the OpenTelemetry demo, the Terraform outputs displayed at the end of `./provision.sh` include a command to expose the services locally (in `opentelemetry_frontendproxy_port_forward`). For example:

    ```sh
    You can apply this plan to save these new output values to the Terraform state, without changing any real infrastructure.

    Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

    Outputs:

    central_project_id = "project-c-adc5d734"
    gce_project_id = "project-a-adc5d734"
    gke_project_id = "project-b-adc5d734"
    google_monitoring_notification_channel_id = <sensitive>
    google_monitoring_notification_channel_name = "O11y Demo Notification Channel"
    opentelemetry_frontendproxy_port_forward = "gcloud container clusters get-credentials otel-demo --region us-central1 --project otel-adc5d734; kubectl port-forward svc/opentelemetry-demo-frontendproxy 8080:8080"
    opentelemetry_project_id = "otel-adc5d734"
    ```

    Run `gcloud container clusters get-credentials otel-demo --region us-central1 --project otel-adc5d734; kubectl port-forward svc/opentelemetry-demo-frontendproxy 8080:8080` to expose the services locally:

    ```sh
    $ gcloud container clusters get-credentials otel-demo --region us-central1 --project otel-adc5d734; kubectl port-forward svc/opentelemetry-demo-frontendproxy --namespace otel-demo 8080:8080
    Fetching cluster endpoint and auth data.
    kubeconfig entry generated for otel-demo.
    Forwarding from 127.0.0.1:8080 -> 8080
    Handling connection for 8080
    Handling connection for 8080
    Handling connection for 8080
    Handling connection for 8080
    Handling connection for 8080
    Handling connection for 8080
    Handling connection for 8080
    [...]
    ```

    With the `frontendproxy` port-forward set up, you can access:

    - Web store: http://localhost:8080/
    - Grafana: http://localhost:8080/grafana/
    - Load Generator UI: http://localhost:8080/loadgen/
    - Jaeger UI: http://localhost:8080/jaeger/ui/


## Cleanup

When you are done demoing the Cloud Operations setup, or when you need to reset your environment, tear down all the resources created by Terraform with:

```sh
$ terraform destroy

[...]
      - byte_length = 2 -> null
      - dec         = "49868" -> null
      - hex         = "c2cc" -> null
      - id          = "wsw" -> null
    }

Plan: 0 to add, 0 to change, 4 to destroy.

Changes to Outputs:
  - central_project_id = "project-c-14f831e7b20e2857" -> null

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: 
```

and confirm with `yes` to actually destroy the resources.

Note: If `terraform destroy` fails with:

```sh
Kubernetes cluster unreachable: invalid configuration: no configuration has been provided, try setting KUBERNETES_MASTER environment variable
```

Run `export TF_VAR_provision_otel_demo=true` and try again. This is a known issue where the Kubernetes and Helm providers responsible for managing the OpenTelemetry demo cannot be configured when the OpenTelemetry demo is not requested.

Note: Only the resources created and managed by Terraform will be destroyed. Any resource created manually will not be affected. Also note that manually-created resources might prevent Terraform from deleting its managed resources. For example, a manually-created VM might prevent the deletion of a managed VPC network it is still attached to. In such cases, it might be simpler to delete the all the projects and their parent folder manually from the Google Cloud console, then clean up your local installation with:

```sh
rm terraform.tfstate*
rm -rf .terraform/
```

## Contributing

Please use [Merge Requests](https://gitlab.com/google-cloud-ce/communities/o11y-demo/o11y-demo/-/merge_requests) to contribute. Do NOT commit and push directly to the `main` branch. Just in case, the repository is configured to prevent that anyway :-)

If looking where to start, check the [Issues](https://gitlab.com/google-cloud-ce/communities/o11y-demo/o11y-demo/-/issues) section for feature requests or bug reports. When available, create a branch from the Issue, start working there and create a new Merge Request when your code is ready for review.

Finally, if you have not done so already, consider using SSH keys to communicate with GitLab. In addition to being more secure, SSH keys greatly simplify your development workflow, as you don’t need to supply your username and password each time a `git` command like `git clone` or `git push` is issued. For more details on SSH access and how to set it up, watch the [Get Up and Running](https://sites.google.com/corp/google.com/ce-gitlab/resources?authuser=0#h.1n3cajymechx) video on the [CE GitLab website](https://sites.google.com/corp/google.com/ce-gitlab/home) or refer to the [official GitLab documentation](https://docs.gitlab.com/ee/user/ssh.html).
