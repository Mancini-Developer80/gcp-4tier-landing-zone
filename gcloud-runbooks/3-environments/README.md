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