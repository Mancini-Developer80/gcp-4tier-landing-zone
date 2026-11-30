# GCP 4-Tier Landing Zone (`maincloudlogic.de`)

Reference architecture and automation blueprint for a 4-Tier Google Cloud Landing Zone designed for `europe-west3` (Frankfurt) and DACH enterprise/SME workloads, developed iteratively via `gcloud` runbooks as a foundation for modular `Terraform` infrastructure-as-code.

## Architecture Overview

- **Organization & Region:** GCP Organization `98289122064`, primary region `europe-west3`.
- **Tier 0/1 — Governance & Bootstrap:** Isolated folder `fldr-lz-lab-showcase` (`509789588399`), Organization Policies v2 enforcing EU-only resource locations and blocking static Service Account keys, plus seed/state consolidation on `prj-lz-lab-seed` while billing project quota expansion is pending.
- **Tier 2 — Networking:** Custom Shared VPC hub (`vpc-lz-lab-shared-hub`, regional BGP routing) with segmented subnets (`snet-ew3-shared-mgmt` `10.10.0.0/24`, `snet-ew3-dev-workloads` `10.20.0.0/24`, `snet-ew3-prod-workloads` `10.30.0.0/24`), Private Google Access, VPC Flow Logs, IAP/Health Check firewall rules, and Cloud Router (`cr-ew3-shared-nat`).
- **Tier 3 — Environments:** Segregated `dev` and `prod` workload service accounts (`sa-lz-lab-dev-workload`, `sa-lz-lab-prod-workload`) with subnet-scoped `roles/compute.networkUser`, isolated Docker Artifact Registry repositories (`ar-ew3-dev-apps`, `ar-ew3-prod-apps`), and region-pinned (`europe-west3`) Secret Manager entries (`sec-dev-app-config`, `sec-prod-app-config`).

## Repository Layout

- `gcloud-runbooks/` — Executable, idempotent `gcloud` scripts (`1-org`, `2-networking`, `3-environments`), live verification (`verify-landing-zone.sh`), and cleanup (`teardown-lab.sh`).
- `terraform/` — Target modular Infrastructure-as-Code structure (`modules/bootstrap`, `modules/governance`, `modules/networking`, `modules/environments`).
- `docs/` — Architectural notes and decision records.