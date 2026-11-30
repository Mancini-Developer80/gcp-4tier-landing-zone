# Tier 2 — Networking (Shared VPC Hub)

Centralized network perimeter inside `fldr-lz-lab-showcase` (`509789588399`) configured for `europe-west3` (Frankfurt).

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