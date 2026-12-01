# Security & Compliance Control Matrix

This matrix maps the preventative guardrails and network controls enforced across the Landing Zone to their corresponding security objectives and regulatory alignment (GDPR / BSI C5 / Zero-Trust principles).

---

## 1. Preventative Control Matrix

| Control ID | Layer | Resource / Constraint | Enforcement Mode | Risk Mitigated |
| :--- | :--- | :--- | :--- | :--- |
| **SEC-01** | Tier 1 (`1-org`) | `constraints/gcp.resourceLocations` | Allowlist: `in:europe-west3-locations` | Prevents unauthorized data replication or compute provisioning outside Frankfurt (EU/GDPR data sovereignty). |
| **SEC-02** | Tier 1 (`1-org`) | `constraints/iam.disableServiceAccountKeyCreation` | `enforce = true` | Eliminates static JSON Service Account keys, preventing credential exfiltration in source code or CI logs. |
| **SEC-03** | Tier 1 (`1-org`) | `constraints/compute.vmExternalIpAccess` | `deny_all = true` | Blocks public IP assignment on VM instances, eliminating direct internet exposure of compute workloads. |
| **SEC-04** | Tier 2 (`2-networking`) | `google_compute_network.lz_vpc` | `auto_create_subnetworks = false` | Prevents legacy default subnet creation across unintended global regions and enforces explicit IPAM CIDR planning. |
| **SEC-05** | Tier 2 (`2-networking`) | `google_compute_firewall.allow_iap_ssh` | Ingress `tcp/22` from `35.235.240.0/20` | Restricts administrative SSH access exclusively to authenticated Identity-Aware Proxy (IAP) tunnels. |
| **SEC-06** | Tier 2 (`2-networking`) | `google_compute_subnetwork.showcase_subnet` | `private_ip_google_access = true` | Enables private workloads to consume Google Cloud APIs without public IPs or external NAT traversal. |
| **SEC-07** | All Tiers | GCS Remote Backend + Lockfiles | State partitioning + `.terraform.lock.hcl` | Prevents local state leakage, tracks provider checksums, and isolates administrative blast radius. |

---

## 2. Operational Hygiene Guidelines

1. **No Secrets in Version Control**: `.gitignore` excludes `*.tfstate*`, `*.tfvars`, `.terraform/`, and `*credentials*.json`.
2. **Provider Pinning**: All tiers pin `hashicorp/google ~> 6.0` with committed `.terraform.lock.hcl` files for reproducible supply-chain builds.
3. **Least-Privilege Runtime Identities**: Environment workloads in Tier 3 (`dev`, `prod`) receive dedicated Service Accounts (`sa-lz-dev-ew3`, `sa-lz-prod-ew3`) with zero default project-wide Editor/Owner bindings.