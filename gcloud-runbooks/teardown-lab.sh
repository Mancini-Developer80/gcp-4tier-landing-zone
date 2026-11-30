#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/env.sh"

REGION="${DEFAULT_REGION:-europe-west3}"
PROJECT_ID="${NET_HOST_PROJECT_ID:-prj-lz-lab-seed}"
VPC_NAME="vpc-lz-lab-shared-hub"
ROUTER_NAME="cr-ew3-shared-nat"

echo "=== Tearing down Tier 3 lab resources on ${PROJECT_ID} ==="
for env_name in dev prod; do
  sa_email="sa-lz-lab-${env_name}-workload@${PROJECT_ID}.iam.gserviceaccount.com"
  repo_name="ar-ew3-${env_name}-apps"
  secret_name="sec-${env_name}-app-config"

  gcloud secrets delete "${secret_name}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true
  gcloud artifacts repositories delete "${repo_name}" --location="${REGION}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true
  gcloud iam service-accounts delete "${sa_email}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true
done

echo "=== Tearing down Tier 2 network resources on ${PROJECT_ID} ==="
gcloud compute routers delete "${ROUTER_NAME}" --region="${REGION}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true
gcloud compute firewall-rules delete fw-allow-iap-ssh-rdp fw-allow-gcp-health-checks --project="${PROJECT_ID}" --quiet 2>/dev/null || true

for subnet_name in snet-ew3-shared-mgmt snet-ew3-dev-workloads snet-ew3-prod-workloads; do
  gcloud compute networks subnets delete "${subnet_name}" --region="${REGION}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true
done

gcloud compute networks delete "${VPC_NAME}" --project="${PROJECT_ID}" --quiet 2>/dev/null || true

echo "=== TEARDOWN COMPLETED ==="