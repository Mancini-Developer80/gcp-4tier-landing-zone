# Deployment & Operations Guide

## 1. Prerequisites

* **Terraform**: `>= 1.6.0`
* **Google Cloud SDK (`gcloud`)**: Authenticated with Application Default Credentials (ADC)
* **IAM Permissions**:
  * Folder level: `roles/orgpolicy.policyAdmin`
  * Seed / Network project level: `roles/resourcemanager.projectIamAdmin`, `roles/compute.networkAdmin`, `roles/iam.serviceAccountAdmin`, `roles/serviceusage.serviceUsageAdmin`
* **Remote State Bucket**: A versioned GCS bucket created during bootstrap to store partitioned state prefixes.

---

## 2. Authentication & Quota Project Configuration

Folder-level Organization Policy API calls (`orgpolicy.googleapis.com`) require an explicit billing/quota project header when authenticating via local user credentials.

```bash
gcloud auth login
gcloud auth application-default login
gcloud auth application-default set-quota-project <YOUR_SEED_PROJECT_ID>
```

All provider blocks in this repository also set `user_project_override = true` and `billing_project = var.project_id` to ensure deterministic API quota attribution in CI/CD pipelines.

---

## 3. Sequential Provisioning Workflow

Execute each tier in strict numerical order so downstream remote state dependencies resolve cleanly.

### Step 1: Tier 0 — Bootstrap APIs

```bash
cd terraform/0-bootstrap
terraform init
terraform plan
terraform apply
```

### Step 2: Tier 1 — Organization Governance

```bash
cd ../1-org
terraform init
terraform plan
terraform apply
```

*(Note: If an Organization Policy already exists on the target folder from prior manual configuration, import it prior to applying: `terraform import google_org_policy_policy.<resource_name> folders/<FOLDER_ID>/policies/<constraint_name>`.)*

### Step 3: Tier 2 — Zero-Trust Networking

```bash
cd ../2-networking
terraform init
terraform plan
terraform apply
```

### Step 4: Tier 3 — Workload Environments

```bash
cd ../3-environments
terraform init
terraform plan
terraform apply
```

---

## 4. State Verification

Verify that all four state objects exist in the remote GCS backend:

```bash
gcloud storage ls -r gs://<YOUR_TFSTATE_BUCKET>/
```

Expected output structure:

```text
gs://<YOUR_TFSTATE_BUCKET>/terraform/0-bootstrap/default.tfstate
gs://<YOUR_TFSTATE_BUCKET>/terraform/1-org/default.tfstate
gs://<YOUR_TFSTATE_BUCKET>/terraform/2-networking/default.tfstate
gs://<YOUR_TFSTATE_BUCKET>/terraform/3-environments/default.tfstate
```

---

## 5. Clean Teardown (Reverse Order)

To destroy the environment without dependency locks, run `terraform destroy` in reverse order (`3` → `2` → `1` → `0`):

```bash
cd terraform/3-environments && terraform destroy
cd ../2-networking && terraform destroy
cd ../1-org && terraform destroy
cd ../0-bootstrap && terraform destroy
```

*(Note: `google_project_service` resources in Tier 0 and Tier 2 set `disable_on_destroy = false` to prevent accidental disruption of shared control-plane APIs.)*