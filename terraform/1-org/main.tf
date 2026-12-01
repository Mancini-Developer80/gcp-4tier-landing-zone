locals {
  folder_parent = "folders/${var.folder_id}"
}

# 1. Data residency: restrict supported resources to Frankfurt (europe-west3)
resource "google_org_policy_policy" "restrict_resource_locations" {
  name   = "${local.folder_parent}/policies/gcp.resourceLocations"
  parent = local.folder_parent

  spec {
    rules {
      values {
        allowed_values = ["in:europe-west3-locations"]
      }
    }
  }
}

# 2. Security: disable static Service Account JSON key creation
resource "google_org_policy_policy" "disable_sa_key_creation" {
  name   = "${local.folder_parent}/policies/iam.disableServiceAccountKeyCreation"
  parent = local.folder_parent

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

# 3. Zero-Trust Network: deny external public IP addresses on Compute Engine VMs
resource "google_org_policy_policy" "deny_vm_external_ip" {
  name   = "${local.folder_parent}/policies/compute.vmExternalIpAccess"
  parent = local.folder_parent

  spec {
    rules {
      deny_all = "TRUE"
    }
  }
}