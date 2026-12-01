# Tier 0 — Bootstrap

This tier establishes the foundational control plane for the Google Cloud 4-Tier Landing Zone showcase under organization `maincloudlogic.de` (`000000000000`), targeting `europe-west3` (Frankfurt).

## Scope & Isolation Boundaries

- **Isolated Folder (`fldr-lz-lab-showcase` / `111111111111`):** Isolates all showcase resources from existing workloads and keeps blast radius contained.
- **Seed Project (`prj-lz-lab-seed`):** Hosts bootstrap APIs, the Terraform remote state bucket, and the Terraform automation service account.
- **Remote State Bucket (`bkt-lz-lab-tfstate-000000000000`):** Regional bucket in `europe-west3` with object versioning enabled, uniform bucket-level access, and public access prevention enforced.
- **Automation Identity (`sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com`):** Scoped with least-privilege IAM roles on the showcase folder, billing user access, state bucket access, and keyless impersonation (`roles/iam.serviceAccountTokenCreator`) for the admin identity. Organization policy administration (`roles/orgpolicy.policyAdmin`) is bound at the organization level as required by GCP.

## Runbooks

1. `01-seed-project.sh` — Creates the isolated showcase folder and seed project, links billing, enables foundational control-plane APIs, and provisions the versioned Terraform state bucket in `europe-west3`.
2. `02-iam-cicd.sh` — Resolves the showcase folder ID, creates the Terraform service account, applies scoped IAM bindings, grants billing and state access, and configures service account impersonation.

## Local Configuration

- Copy `gcloud-runbooks/env.sh.example` to `gcloud-runbooks/env.sh` and populate environment-specific identifiers locally.
- `gcloud-runbooks/env.sh` is excluded from Git via `.gitignore` and must never be committed.

## Sequential gcloud Reference

Non-sensitive command sequence representing the control-plane operations executed in Tier 0 (using generic placeholders instead of real account or organization identifiers):

## Sequential gcloud Reference

Non-sensitive command sequence representing the control-plane operations executed in Tier 0 (using generic placeholders instead of real account or organization identifiers):

### 1. Isolated Folder & Seed Project

gcloud resource-manager folders create \
 --display-name="fldr-lz-lab-showcase" \
 --organization="<ORG_ID>"

gcloud projects create prj-lz-lab-seed \
 --name="LZ Showcase Seed" \
 --folder="<SHOWCASE_FOLDER_ID>"

gcloud beta billing projects link prj-lz-lab-seed \
 --billing-account="<BILLING_ACCOUNT_ID>

### 2. Foundational APIs & Remote State Bucket

gcloud services enable \
 cloudresourcemanager.googleapis.com \
 iam.googleapis.com \
 iamcredentials.googleapis.com \
 serviceusage.googleapis.com \
 cloudbilling.googleapis.com \
 storage.googleapis.com \
 orgpolicy.googleapis.com \
 --project="prj-lz-lab-seed"

gcloud storage buckets create gs://bkt-lz-lab-tfstate-<ORG_ID> \
 --project="prj-lz-lab-seed" \
 --location="europe-west3" \
 --uniform-bucket-level-access \
 --public-access-prevention

gcloud storage buckets update gs://bkt-lz-lab-tfstate-<ORG_ID> \
 --versioning

### 3. Automation Service Account, Scoped IAM & Impersonation

gcloud iam service-accounts create sa-lz-lab-terraform \
 --display-name="Landing Zone Terraform Automation SA" \
 --project="prj-lz-lab-seed"

gcloud resource-manager folders add-iam-policy-binding "<SHOWCASE_FOLDER_ID>" \
 --member="serviceAccount:sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com" \
 --role="roles/resourcemanager.folderAdmin"

gcloud organizations add-iam-policy-binding "<ORG_ID>" \
 --member="serviceAccount:sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com" \
 --role="roles/orgpolicy.policyAdmin"

gcloud beta billing accounts add-iam-policy-binding "<BILLING_ACCOUNT_ID>" \
 --member="serviceAccount:sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com" \
 --role="roles/billing.user"

gcloud storage buckets add-iam-policy-binding "gs://bkt-lz-lab-tfstate-<ORG_ID>" \
 --member="serviceAccount:sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com" \
 --role="roles/storage.objectAdmin"

gcloud iam service-accounts add-iam-policy-binding sa-lz-lab-terraform@prj-lz-lab-seed.iam.gserviceaccount.com \
 --member="user:<ADMIN_USER>" \
 --role="roles/iam.serviceAccountTokenCreator" \
 --project="prj-lz-lab-seed"
