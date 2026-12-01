cat << 'EOF' > docs/architecture.md
# Reference Architecture: 4-Tier GCP Landing Zone

## 1. Executive Summary

This blueprint implements a modular, Zero-Trust Google Cloud Platform (GCP) Landing Zone engineered with Terraform. The architecture enforces strict separation of concerns across four independent lifecycle tiers (`0-bootstrap`, `1-org`, `2-networking`, `3-environments`), isolating blast radius while maintaining deterministic state dependencies via Google Cloud Storage (GCS) remote backends.

All resources are strictly constrained to the **`europe-west3` (Frankfurt)** region to satisfy European data residency requirements and engineered for zero idle compute/network overhead.

---

## 2. Layered Dependency & State Topology

Each tier owns an isolated remote state prefix inside a versioned GCS state bucket and communicates exclusively through explicit `outputs.tf` contracts consumed via `terraform_remote_state`.

```mermaid
flowchart TD
    subgraph GCS["GCS Remote State Backend (Versioned)"]
        S0["terraform/0-bootstrap/default.tfstate"]
        S1["terraform/1-org/default.tfstate"]
        S2["terraform/2-networking/default.tfstate"]
        S3["terraform/3-environments/default.tfstate"]
    end

    subgraph T0["Tier 0: Bootstrap (Seed Project)"]
        APIs["Core Control Plane APIs<br/>(Resource Manager, Org Policy, IAM, Compute, Billing)"]
    end

    subgraph T1["Tier 1: Organization Governance (Target Folder)"]
        OP1["gcp.resourceLocations<br/>(in:europe-west3-locations)"]
        OP2["iam.disableServiceAccountKeyCreation<br/>(Enforced)"]
        OP3["compute.vmExternalIpAccess<br/>(Deny All)"]
    end

    subgraph T2["Tier 2: Zero-Trust Networking (europe-west3)"]
        VPC["Custom VPC (vpc-lz-showcase-ew3)<br/>Regional Routing"]
        SUB["Subnet (sub-lz-showcase-ew3)<br/>10.10.0.0/24 | Private Google Access"]
        FW1["fw-allow-iap-ssh<br/>tcp/22 from 35.235.240.0/20"]
        FW2["fw-allow-internal-lz<br/>RFC1918 Intra-VPC Traffic"]
    end

    subgraph T3["Tier 3: Workload Environments"]
        SAD["DEV Workload Service Account<br/>(Keyless Identity)"]
        SAP["PROD Workload Service Account<br/>(Keyless Identity)"]
    end

    T0 --> S0
    T1 --> S1
    T2 --> S2
    T3 --> S3

    S0 -.->|"Enables APIs & Quota Project"| T1
    S2 -.->|"terraform_remote_state (vpc_id, subnet_id)"| T3
    T1 -.->|"Governs & Constrains"| T2
    T1 -.->|"Governs & Constrains"| T3

    ```

---

## 3. Tier Breakdown

| Tier | Directory | Scope | Primary Responsibilities |
| :--- | :--- | :--- | :--- |
| **Tier 0** | `terraform/0-bootstrap` | Seed Project | Enables foundational GCP control-plane APIs (`cloudresourcemanager`, `orgpolicy`, `iam`, `serviceusage`, `cloudbilling`, `storage`, `compute`) and establishes the quota/billing anchor. |
| **Tier 1** | `terraform/1-org` | Target Folder | Enforces preventative Organization Policy v2 guardrails across all descendant projects (regional lock, keyless IAM, private-only compute). |
| **Tier 2** | `terraform/2-networking` | Network / Seed Project | Provisions a custom VPC (`auto_create_subnetworks = false`), regional subnet in `europe-west3` with Private Google Access, and Zero-Trust firewall rules (IAP-only SSH, default deny ingress). |
| **Tier 3** | `terraform/3-environments` | Workload Environments | Consumes `2-networking` outputs via `terraform_remote_state` and provisions isolated environment identities (`dev`, `prod`) compliant with keyless authentication guardrails. |

---

## 4. Network & Access Control Flow

* **No Public Attack Surface**: External IP assignment on Compute Engine instances is blocked at the folder level (`constraints/compute.vmExternalIpAccess`).
* **Identity-Aware Proxy (IAP) Tunneling**: Administrative SSH access is permitted exclusively from Google's IAP CIDR block (`35.235.240.0/20`) on `tcp/22`, requiring IAM authentication and 2FA before packet forwarding.
* **Private Google Access**: Enabled on `sub-lz-showcase-ew3` (`10.10.0.0/24`), allowing private workloads to reach Google APIs and Artifact Registry without traversing the public internet or requiring a Cloud NAT gateway.