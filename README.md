# GCP 4-Tier Landing Zone (`maincloudlogic.de`)

Reference architecture and Terraform blueprint for a Zero-Trust 4-Tier Google Cloud Platform (GCP) Landing Zone designed for `europe-west3` (Frankfurt) and DACH enterprise/SME workloads, developed iteratively from `gcloud` runbooks to partitioned Infrastructure-as-Code.

## Architecture Overview

- **Region & Residency:** Strictly scoped to `europe-west3` (Frankfurt) to align with European data residency and GDPR requirements.
- **State Architecture:** Partitioned GCS remote state across four sequential tiers (`terraform/0-bootstrap`, `terraform/1-org`, `terraform/2-networking`, `terraform/3-environments`), linked via explicit `outputs.tf` and `terraform_remote_state` data sources.
- **Tier 0 — Bootstrap (`terraform/0-bootstrap`):** Enables foundational control-plane APIs (`cloudresourcemanager`, `orgpolicy`, `iam`, `serviceusage`, `cloudbilling`, `storage`, `compute`) and establishes quota/billing attribution.
- **Tier 1 — Organization Governance (`terraform/1-org`):** Enforces Organization Policy v2 guardrails at the folder level (`gcp.resourceLocations` in `europe-west3`, `iam.disableServiceAccountKeyCreation`, and `compute.vmExternalIpAccess` deny-all).
- **Tier 2 — Networking (`terraform/2-networking`):** Provisions a custom VPC (`vpc-lz-showcase-ew3`) with regional routing, a subnetwork (`sub-lz-showcase-ew3`, `10.10.0.0/24`) with Private Google Access enabled, and Zero-Trust firewall rules (IAP-only SSH from `35.235.240.0/20` and internal RFC1918 traffic).
- **Tier 3 — Environments (`terraform/3-environments`):** Consumes `2-networking` outputs via `terraform_remote_state` and provisions dedicated workload Service Accounts for `dev` (`sa-lz-dev-ew3`) and `prod` (`sa-lz-prod-ew3`) without static JSON keys.

## Repository Layout

- `terraform/0-bootstrap/` — Control-plane API enablement and bootstrap state.
- `terraform/1-org/` — Folder-level Organization Policy v2 guardrails.
- `terraform/2-networking/` — Custom VPC, `europe-west3` subnet, firewall rules, and network state outputs.
- `terraform/3-environments/` — Environment-scoped identities (`dev`, `prod`) wired to networking outputs.
- `gcloud-runbooks/` — Reference `gcloud` scripts and operational notes from iterative validation.
- `docs/` — Architecture diagrams (`architecture.md`), ADRs (`adr-decisions.md`), deployment runbook (`deployment-guide.md`), and control matrix (`security-compliance.md`).

## Documentation

- [Architecture & Topology](docs/architecture.md)
- [Architecture Decision Records (ADRs)](docs/adr-decisions.md)
- [Deployment & Teardown Guide](docs/deployment-guide.md)
- [Security & Compliance Matrix](docs/security-compliance.md)