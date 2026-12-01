# Architecture Decision Records (ADR)

This document records the key architectural trade-offs and design decisions behind the 4-tier GCP Landing Zone.

---

## ADR-001: Partitioned Remote State per Tier over Monolithic State

* **Status**: Accepted
* **Context**: Managing organization policies, shared VPC networking, and environment workloads inside a single Terraform root module creates high blast radius, slow plan execution, and overly broad IAM permissions for CI/CD pipelines.
* **Decision**: Partition the infrastructure into four sequential directories (`0-bootstrap`, `1-org`, `2-networking`, `3-environments`), each backed by its own prefix in a GCS remote state bucket, communicating strictly via `terraform_remote_state` data sources.
* **Consequences**:
  * *Positive*: Isolates blast radius; allows independent RBAC per tier (e.g., network engineers cannot modify Organization Policies).
  * *Negative*: Requires strict sequential execution during initial provisioning (`0` → `1` → `2` → `3`) and explicit output management.

---

## ADR-002: Enforce Keyless Service Accounts & IAP-Only SSH Access

* **Status**: Accepted
* **Context**: Long-lived JSON Service Account keys and public SSH ports (`0.0.0.0/0` on `tcp/22`) remain the primary vectors for credential leakage and automated brute-force compromise in cloud environments.
* **Decision**: Enforce `constraints/iam.disableServiceAccountKeyCreation` and `constraints/compute.vmExternalIpAccess` (`deny_all = true`) at the folder level in Tier 1, paired with a firewall rule allowing `tcp/22` exclusively from `35.235.240.0/20` (Cloud IAP) in Tier 2.
* **Consequences**:
  * *Positive*: Eliminates static key management overhead and removes public IP exposure across all descendant projects.
  * *Negative*: Workloads and CI/CD pipelines must authenticate via Workload Identity Federation (WIF), attached Service Accounts, or short-lived ADC impersonation.

---

## ADR-003: Strict Regional Constraint to `europe-west3` (Frankfurt)

* **Status**: Accepted
* **Context**: Enterprise workloads operating in Germany and the DACH/EU region require strict data residency guarantees to simplify GDPR compliance and sovereign cloud audits.
* **Decision**: Enforce `constraints/gcp.resourceLocations` with `allowed_values = ["in:europe-west3-locations"]` at the folder root.
* **Consequences**:
  * *Positive*: Guarantees at the control-plane level that no engineer or automation script can accidentally provision storage buckets, databases, or compute nodes outside Frankfurt.
  * *Negative*: Global or multi-regional services (such as `US` or `EU` multi-region GCS buckets) must be explicitly scoped to `europe-west3` or exempted via scoped policy overrides where required.

---

## ADR-004: Zero-Idle-Cost FinOps Baseline

* **Status**: Accepted
* **Context**: Reference architectures and sandbox environments frequently incur continuous hourly charges due to idle Cloud NAT gateways, static external IPs, or managed load balancers.
* **Decision**: Rely on Private Google Access (`private_ip_google_access = true`) on the regional subnet rather than provisioning a Cloud NAT gateway for baseline outbound Google API connectivity, and avoid persistent compute/static IP allocations in the core Landing Zone tiers.
* **Consequences**:
  * *Positive*: 0.00 EUR/month baseline infrastructure cost while retaining full enterprise control-plane governance.
  * *Negative*: Outbound egress to third-party public internet endpoints from private VMs requires provisioning an ephemeral Cloud NAT or egress proxy in Tier 3 when needed.