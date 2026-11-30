# Tier 3 — Environments (Dev & Prod Isolation)

Configures isolated workload identities, subnet-scoped network permissions, container registries, and region-pinned secrets in `europe-west3` (Frankfurt).

## Environment Isolation Model

- **Dedicated Workload Service Accounts (no static keys):**
  - `sa-lz-lab-dev-workload` bound with `roles/compute.networkUser` strictly on `snet-ew3-dev-workloads` (`10.20.0.0/24`).
  - `sa-lz-lab-prod-workload` bound with `roles/compute.networkUser` strictly on `snet-ew3-prod-workloads` (`10.30.0.0/24`).
- **Artifact Registry (`europe-west3`):**
  - `ar-ew3-dev-apps` and `ar-ew3-prod-apps` (Docker format) with environment-scoped `roles/artifactregistry.reader` bindings.
- **Secret Manager (`europe-west3`):**
  - `sec-dev-app-config` and `sec-prod-app-config` configured with `--replication-policy="user-managed"` and `--locations="europe-west3"` to comply with Tier 1 `constraints/gcp.resourceLocations` policies, with `roles/secretmanager.secretAccessor` granted per environment SA.

## Runbooks

1. `01-env-isolation.sh` — Enables required APIs, provisions Dev and Prod workload service accounts, binds subnet access, and creates isolated Artifact Registry repositories and secrets.

## Manual `gcloud` Command Chain (No Automation)

Execute the commands in sequence on `prj-lz-lab-seed` in `europe-west3`:

```bash
# 1. Enable Artifact Registry and Secret Manager APIs
gcloud services enable \
  artifactregistry.googleapis.com \
  secretmanager.googleapis.com \
  --project=prj-lz-lab-seed

# --- DEV ENVIRONMENT ---

# 2. Create dedicated Dev workload Service Account (no exported keys allowed by Tier 1 Org Policy)
gcloud iam service-accounts create sa-lz-lab-dev-workload \
  --project=prj-lz-lab-seed \
  --display-name="LZ Showcase DEV Workload SA"

# 3. Grant subnet-level networkUser exclusively on the Dev subnet
gcloud compute networks subnets add-iam-policy-binding snet-ew3-dev-workloads \
  --project=prj-lz-lab-seed \
  --region=europe-west3 \
  --member="serviceAccount:sa-lz-lab-dev-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/compute.networkUser"

# 4. Create Dev Docker Artifact Registry in europe-west3 and grant reader access
gcloud artifacts repositories create ar-ew3-dev-apps \
  --project=prj-lz-lab-seed \
  --repository-format=docker \
  --location=europe-west3 \
  --description="Container registry for dev workloads"

gcloud artifacts repositories add-iam-policy-binding ar-ew3-dev-apps \
  --project=prj-lz-lab-seed \
  --location=europe-west3 \
  --member="serviceAccount:sa-lz-lab-dev-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/artifactregistry.reader"

# 5. Create region-pinned Dev secret in europe-west3 and grant secretAccessor
gcloud secrets create sec-dev-app-config \
  --project=prj-lz-lab-seed \
  --replication-policy="user-managed" \
  --locations=europe-west3 \
  --labels="env=dev,managed-by=gcloud-runbook"

gcloud secrets add-iam-policy-binding sec-dev-app-config \
  --project=prj-lz-lab-seed \
  --member="serviceAccount:sa-lz-lab-dev-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor"

# --- PROD ENVIRONMENT ---

# 6. Create dedicated Prod workload Service Account
gcloud iam service-accounts create sa-lz-lab-prod-workload \
  --project=prj-lz-lab-seed \
  --display-name="LZ Showcase PROD Workload SA"

# 7. Grant subnet-level networkUser exclusively on the Prod subnet
gcloud compute networks subnets add-iam-policy-binding snet-ew3-prod-workloads \
  --project=prj-lz-lab-seed \
  --region=europe-west3 \
  --member="serviceAccount:sa-lz-lab-prod-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/compute.networkUser"

# 8. Create Prod Docker Artifact Registry in europe-west3 and grant reader access
gcloud artifacts repositories create ar-ew3-prod-apps \
  --project=prj-lz-lab-seed \
  --repository-format=docker \
  --location=europe-west3 \
  --description="Container registry for prod workloads"

gcloud artifacts repositories add-iam-policy-binding ar-ew3-prod-apps \
  --project=prj-lz-lab-seed \
  --location=europe-west3 \
  --member="serviceAccount:sa-lz-lab-prod-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/artifactregistry.reader"

# 9. Create region-pinned Prod secret in europe-west3 and grant secretAccessor
gcloud secrets create sec-prod-app-config \
  --project=prj-lz-lab-seed \
  --replication-policy="user-managed" \
  --locations=europe-west3 \
  --labels="env=prod,managed-by=gcloud-runbook"

gcloud secrets add-iam-policy-binding sec-prod-app-config \
  --project=prj-lz-lab-seed \
  --member="serviceAccount:sa-lz-lab-prod-workload@prj-lz-lab-seed.iam.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor"