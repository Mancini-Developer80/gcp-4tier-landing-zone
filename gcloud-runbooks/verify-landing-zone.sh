#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/env.sh"

REGION="${DEFAULT_REGION:-europe-west3}"
PROJECT_ID="${NET_HOST_PROJECT_ID:-prj-lz-lab-seed}"

echo "============================================================"
echo " GCP 4-TIER LANDING ZONE — LIVE VERIFICATION REPORT"
echo "============================================================"

echo -e "\n[TIER 0/1] Isolated Folder & Org Policies:"
gcloud resource-manager folders list \
  --organization="${ORG_ID}" \
  --filter="displayName=${SHOWCASE_FOLDER_NAME}" \
  --format="table(name,displayName,lifecycleState)"

echo -e "\n[TIER 2] Custom VPC & Regional Subnets (${REGION}):"
gcloud compute networks list \
  --project="${PROJECT_ID}" \
  --filter="name=vpc-lz-lab-shared-hub" \
  --format="table(name,x_gcloud_subnet_mode,routingConfig.routingMode)"

gcloud compute networks subnets list \
  --project="${PROJECT_ID}" \
  --filter="network~vpc-lz-lab-shared-hub" \
  --format="table(name,region,ipCidrRange,privateIpGoogleAccess,logConfig.enable)"

echo -e "\n[TIER 2] Firewall Rules & Cloud Router:"
gcloud compute firewall-rules list \
  --project="${PROJECT_ID}" \
  --filter="network~vpc-lz-lab-shared-hub" \
  --format="table(name,direction,priority,sourceRanges.list():label=SOURCES,allowed[].map().firewall_rule().list():label=ALLOW)"

gcloud compute routers list \
  --project="${PROJECT_ID}" \
  --filter="network~vpc-lz-lab-shared-hub" \
  --format="table(name,region,network.basename())"

echo -e "\n[TIER 3] Workload Service Accounts, Artifact Registry & Secrets:"
gcloud iam service-accounts list \
  --project="${PROJECT_ID}" \
  --filter="email~sa-lz-lab-.*-workload" \
  --format="table(email,displayName,disabled)"

gcloud artifacts repositories list \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --format="table(name.basename(),format,location)"

gcloud secrets list \
  --project="${PROJECT_ID}" \
  --filter="labels.managed-by=gcloud-runbook" \
  --format="table(name,replication.userManaged.replicas[].location.list():label=LOCATIONS,labels)"

echo -e "\n=== VERIFICATION COMPLETED ==="