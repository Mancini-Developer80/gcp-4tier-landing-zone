#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../env.sh"

REGION="${DEFAULT_REGION:-europe-west3}"
NET_HOST_PROJECT_ID="${NET_HOST_PROJECT_ID:-prj-lz-lab-seed}"
VPC_NAME="vpc-lz-lab-shared-hub"
ROUTER_NAME="cr-ew3-shared-nat"

echo "=== 1. Resolving isolated showcase folder ID ==="
FOLDER_RESOURCE_NAME=$(gcloud resource-manager folders list \
  --organization="${ORG_ID}" \
  --filter="displayName=${SHOWCASE_FOLDER_NAME}" \
  --format="value(name)" | tr -d '\r\n')

SHOWCASE_FOLDER_ID="${FOLDER_RESOURCE_NAME#folders/}"

if [[ -z "${SHOWCASE_FOLDER_ID}" ]]; then
  echo "ERROR: Folder ${SHOWCASE_FOLDER_NAME} not found."
  exit 1
fi
echo "Target folder: ${SHOWCASE_FOLDER_NAME} (${SHOWCASE_FOLDER_ID})"
echo "Target Host Project: ${NET_HOST_PROJECT_ID}"

echo "=== 2. Verifying Host Project (${NET_HOST_PROJECT_ID}) ==="
gcloud projects describe "${NET_HOST_PROJECT_ID}" >/dev/null

echo "=== 3. Enabling Compute Engine API ==="
gcloud services enable compute.googleapis.com \
  --project="${NET_HOST_PROJECT_ID}"

echo "=== 4. Enabling Shared VPC Host ==="
gcloud compute shared-vpc enable "${NET_HOST_PROJECT_ID}"

echo "=== 5. Creating Custom Shared VPC (${VPC_NAME}) ==="
if ! gcloud compute networks describe "${VPC_NAME}" --project="${NET_HOST_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud compute networks create "${VPC_NAME}" \
    --project="${NET_HOST_PROJECT_ID}" \
    --subnet-mode=custom \
    --bgp-routing-mode=regional
else
  echo "VPC already exists: ${VPC_NAME}"
fi

create_subnet() {
  local subnet_name="$1"
  local cidr_range="$2"

  if ! gcloud compute networks subnets describe "${subnet_name}" \
      --region="${REGION}" \
      --project="${NET_HOST_PROJECT_ID}" >/dev/null 2>&1; then
    gcloud compute networks subnets create "${subnet_name}" \
      --project="${NET_HOST_PROJECT_ID}" \
      --network="${VPC_NAME}" \
      --region="${REGION}" \
      --range="${cidr_range}" \
      --enable-private-ip-google-access \
      --enable-flow-logs
  else
    echo "Subnet already exists: ${subnet_name} (${cidr_range})"
  fi
}

echo "=== 6. Creating Regional Subnets in ${REGION} ==="
create_subnet "snet-ew3-shared-mgmt" "10.10.0.0/24"
create_subnet "snet-ew3-dev-workloads" "10.20.0.0/24"
create_subnet "snet-ew3-prod-workloads" "10.30.0.0/24"

echo "=== 7. Configuring Baseline Firewall Rules (IAP & Health Checks) ==="
if ! gcloud compute firewall-rules describe "fw-allow-iap-ssh-rdp" --project="${NET_HOST_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud compute firewall-rules create "fw-allow-iap-ssh-rdp" \
    --project="${NET_HOST_PROJECT_ID}" \
    --network="${VPC_NAME}" \
    --direction=INGRESS \
    --priority=1000 \
    --action=ALLOW \
    --rules=tcp:22,tcp:3389 \
    --source-ranges=35.235.240.0/20 \
    --description="Allow SSH/RDP via Identity-Aware Proxy (no public IPs)"
else
  echo "Firewall rule already exists: fw-allow-iap-ssh-rdp"
fi

if ! gcloud compute firewall-rules describe "fw-allow-gcp-health-checks" --project="${NET_HOST_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud compute firewall-rules create "fw-allow-gcp-health-checks" \
    --project="${NET_HOST_PROJECT_ID}" \
    --network="${VPC_NAME}" \
    --direction=INGRESS \
    --priority=1000 \
    --action=ALLOW \
    --rules=tcp \
    --source-ranges=35.191.0.0/16,130.211.0.0/22 \
    --description="Allow Google Cloud Load Balancer health checks"
else
  echo "Firewall rule already exists: fw-allow-gcp-health-checks"
fi

echo "=== 8. Creating Cloud Router (${ROUTER_NAME}) in ${REGION} ==="
if ! gcloud compute routers describe "${ROUTER_NAME}" \
    --region="${REGION}" \
    --project="${NET_HOST_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud compute routers create "${ROUTER_NAME}" \
    --project="${NET_HOST_PROJECT_ID}" \
    --network="${VPC_NAME}" \
    --region="${REGION}"
else
  echo "Cloud Router already exists: ${ROUTER_NAME}"
fi

echo "=== NETWORKING STEP 01 COMPLETED: ${NET_HOST_PROJECT_ID} / ${VPC_NAME} ==="