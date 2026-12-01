# Tier 2 — Networking (Shared VPC Hub)

Centralized network perimeter inside `fldr-lz-lab-showcase` (`111111111111`) configured for `europe-west3` (Frankfurt).

## Network Topology

- **Shared VPC Host Project:** `prj-lz-lab-seed` (parameterized via `NET_HOST_PROJECT_ID` to support migration to a dedicated `prj-lz-lab-net-host` project once billing project quota is increased).
- **Custom VPC (`vpc-lz-lab-shared-hub`):** Custom subnet mode (`--subnet-mode=custom`) and regional BGP routing (`--bgp-routing-mode=regional`) to prevent automatic subnets in non-approved regions.
- **Regional Subnets (`europe-west3`):**
  - `snet-ew3-shared-mgmt` (`10.10.0.0/24`) — Shared management and tooling
  - `snet-ew3-dev-workloads` (`10.20.0.0/24`) — Development workloads
  - `snet-ew3-prod-workloads` (`10.30.0.0/24`) — Production workloads
  - Private Google Access and VPC Flow Logs enabled on all subnets.
- **Firewall & Routing:**
  - `fw-allow-iap-ssh-rdp`: Ingress TCP `22,3389` from Google IAP range (`35.235.240.0/20`) without external IPs.
  - `fw-allow-gcp-health-checks`: Ingress TCP from Google Cloud load balancer health-check ranges (`35.191.0.0/16`, `130.211.0.0/22`).
  - `cr-ew3-shared-nat`: Cloud Router in `europe-west3` (Cloud NAT gateway omitted in lab mode to avoid idle hourly charges).

## Runbooks

1. `01-shared-vpc-host.sh` — Enables Compute Engine and Shared VPC Host, creates the custom VPC, regional subnets, baseline firewall rules, and Cloud Router.

## Manual `gcloud` Command Chain (No Automation)

Execute the commands in sequence on the target project (`prj-lz-lab-seed`) and region (`europe-west3`):

```bash
# 1. Verify target project and folder context
gcloud projects describe prj-lz-lab-seed
gcloud resource-manager folders describe 111111111111

# 2. Grant Shared VPC Admin role on the showcase folder (required before enabling XPN host)
gcloud resource-manager folders add-iam-policy-binding 111111111111 \
  --member="user:$(gcloud config get-value account)" \
  --role="roles/compute.xpnAdmin"

# 3. Enable Compute Engine API
gcloud services enable compute.googleapis.com \
  --project=prj-lz-lab-seed

# 4. Enable Shared VPC Host on the host project
gcloud compute shared-vpc enable prj-lz-lab-seed

# 5. Create custom Shared VPC with regional BGP routing
gcloud compute networks create vpc-lz-lab-shared-hub \
  --project=prj-lz-lab-seed \
  --subnet-mode=custom \
  --bgp-routing-mode=regional

# 6. Create regional subnets in europe-west3
gcloud compute networks subnets create snet-ew3-shared-mgmt \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --region=europe-west3 \
  --range=10.10.0.0/24 \
  --enable-private-ip-google-access \
  --enable-flow-logs

gcloud compute networks subnets create snet-ew3-dev-workloads \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --region=europe-west3 \
  --range=10.20.0.0/24 \
  --enable-private-ip-google-access \
  --enable-flow-logs

gcloud compute networks subnets create snet-ew3-prod-workloads \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --region=europe-west3 \
  --range=10.30.0.0/24 \
  --enable-private-ip-google-access \
  --enable-flow-logs

# 7. Create baseline ingress firewall rules (IAP & GCP Load Balancer Health Checks)
gcloud compute firewall-rules create fw-allow-iap-ssh-rdp \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:22,tcp:3389 \
  --source-ranges=35.235.240.0/20 \
  --description="Allow SSH/RDP via Identity-Aware Proxy (no public IPs)"

gcloud compute firewall-rules create fw-allow-gcp-health-checks \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --direction=INGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --description="Allow Google Cloud Load Balancer health checks"

# 8. Create Cloud Router in europe-west3
gcloud compute routers create cr-ew3-shared-nat \
  --project=prj-lz-lab-seed \
  --network=vpc-lz-lab-shared-hub \
  --region=europe-west3