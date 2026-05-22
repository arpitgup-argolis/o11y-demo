locals {
  boolean_org_policies = flatten([
    for p in module.project-factory : [
      for boolean_org_policy in var.boolean_org_policies : {
        project = p.project_id
        policy  = boolean_org_policy
      }
    ]
  ])

  list_org_policies = flatten([
    for p in module.project-factory : [
      for list_org_policy in var.list_org_policies : {
        project = p.project_id
        policy  = list_org_policy
      }
    ]
  ])
}

resource "google_project_organization_policy" "boolean_policy" {
  count = length(local.boolean_org_policies)

  project    = local.boolean_org_policies[count.index].project
  constraint = local.boolean_org_policies[count.index].policy

  boolean_policy {
    enforced = false
  }
}

resource "google_project_organization_policy" "list_policy" {
  count = length(local.list_org_policies)

  project    = local.list_org_policies[count.index].project
  constraint = local.list_org_policies[count.index].policy

  list_policy {
    allow {
      all = true
    }
  }
}
