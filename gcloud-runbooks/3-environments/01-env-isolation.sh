#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../env.sh"

REGION="${DEFAULT_REGION:-europe-west3}"
NET_HOST_PROJECT_ID="${NET_HOST_PROJECT_ID:-prj-lz-lab-seed}"
DEV_PROJECT_ID="${DEV_PROJECT_ID:-prj-lz-lab-seed}"
PROD_PROJECT_ID="${PROD_PROJECT_ID:-prj-lz-lab-seed}"

echo "=== 1. Enabling Artifact Registry & Secret Manager APIs ==="
for PRJ in $(printf "%s\n%s\n" "${DEV_PROJECT_ID}" "${PROD_PROJECT_ID}" | sort -u); do
  gcloud services enable \
    artifactregistry.googleapis.com \
    secretmanager.googleapis.com \
    --project="${PRJ}"
done

setup_environment() {
  local env_name="$1"
  local target_project="$2"
  local subnet_name="$3"
  local sa_name="sa-lz-lab-${env_name}-workload"
  local sa_email="${sa_name}@${target_project}.iam.gserviceaccount.com"
  local repo_name="ar-ew3-${env_name}-apps"
  local secret_name="sec-${env_name}-app-config"

  echo "=== Configuring Environment: ${env_name^^} (Project: ${target_project}) ==="

  if ! gcloud iam service-accounts describe "${sa_email}" --project="${target_project}" >/dev/null 2>&1; then
    gcloud iam service-accounts create "${sa_name}" \
      --project="${target_project}" \
      --display-name="LZ Showcase ${env_name^^} Workload SA"
    sleep 5
  else
    echo "Service Account already exists: ${sa_email}"
  fi

  gcloud compute networks subnets add-iam-policy-binding "${subnet_name}" \
    --project="${NET_HOST_PROJECT_ID}" \
    --region="${REGION}" \
    --member="serviceAccount:${sa_email}" \
    --role="roles/compute.networkUser" >/dev/null

  if ! gcloud artifacts repositories describe "${repo_name}" \
      --location="${REGION}" \
      --project="${target_project}" >/dev/null 2>&1; then
    gcloud artifacts repositories create "${repo_name}" \
      --project="${target_project}" \
      --repository-format=docker \
      --location="${REGION}" \
      --description="Container registry for ${env_name} workloads"
  else
    echo "Artifact Registry already exists: ${repo_name}"
  fi

  gcloud artifacts repositories add-iam-policy-binding "${repo_name}" \
    --project="${target_project}" \
    --location="${REGION}" \
    --member="serviceAccount:${sa_email}" \
    --role="roles/artifactregistry.reader" >/dev/null

  if ! gcloud secrets describe "${secret_name}" --project="${target_project}" >/dev/null 2>&1; then
    gcloud secrets create "${secret_name}" \
      --project="${target_project}" \
      --replication-policy="user-managed" \
      --locations="${REGION}" \
      --labels="env=${env_name},managed-by=gcloud-runbook"
  else
    echo "Secret already exists: ${secret_name}"
  fi

  gcloud secrets add-iam-policy-binding "${secret_name}" \
    --project="${target_project}" \
    --member="serviceAccount:${sa_email}" \
    --role="roles/secretmanager.secretAccessor" >/dev/null
}

setup_environment "dev" "${DEV_PROJECT_ID}" "snet-ew3-dev-workloads"
setup_environment "prod" "${PROD_PROJECT_ID}" "snet-ew3-prod-workloads"

echo "=== ENVIRONMENTS STEP 01 COMPLETED: DEV & PROD ISOLATED ==="