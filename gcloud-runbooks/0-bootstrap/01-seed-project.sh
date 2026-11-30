#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../env.sh"

SEED_PROJECT_ID="prj-${PREFIX}-seed"
TFSTATE_BUCKET="bkt-${PREFIX}-tfstate-${ORG_ID}"

echo "=== 1. Checking or creating isolated root folder: ${SHOWCASE_FOLDER_NAME} ==="
SHOWCASE_FOLDER_ID=$(gcloud resource-manager folders list \
  --organization="${ORG_ID}" \
  --filter="displayName=${SHOWCASE_FOLDER_NAME}" \
  --format="value(name)" | awk -F'/' '{print $2}')

if [[ -z "${SHOWCASE_FOLDER_ID}" ]]; then
  SHOWCASE_FOLDER_ID=$(gcloud resource-manager folders create \
    --display-name="${SHOWCASE_FOLDER_NAME}" \
    --organization="${ORG_ID}" \
    --format="value(name)" | awk -F'/' '{print $2}')
  echo "Created folder ${SHOWCASE_FOLDER_NAME} with ID: ${SHOWCASE_FOLDER_ID}"
else
  echo "Folder already exists with ID: ${SHOWCASE_FOLDER_ID}"
fi

echo "=== 2. Checking or creating bootstrap seed project: ${SEED_PROJECT_ID} ==="
if ! gcloud projects describe "${SEED_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud projects create "${SEED_PROJECT_ID}" \
    --name="LZ Showcase Seed" \
    --folder="${SHOWCASE_FOLDER_ID}" \
    --labels="env=showcase,tier=bootstrap,managed-by=gcloud"
  echo "Created project ${SEED_PROJECT_ID}"
else
  echo "Project ${SEED_PROJECT_ID} already exists"
fi

echo "=== 3. Linking Billing Account ==="
gcloud beta billing projects link "${SEED_PROJECT_ID}" \
  --billing-account="${BILLING_ACCOUNT_ID}"

echo "=== 4. Enabling foundational APIs on seed project ==="
gcloud services enable \
  cloudresourcemanager.googleapis.com \
  iam.googleapis.com \
  iamcredentials.googleapis.com \
  serviceusage.googleapis.com \
  cloudbilling.googleapis.com \
  storage.googleapis.com \
  orgpolicy.googleapis.com \
  --project="${SEED_PROJECT_ID}"

echo "=== 5. Creating Terraform remote state bucket (${DEFAULT_REGION}) ==="
if ! gcloud storage buckets describe "gs://${TFSTATE_BUCKET}" --project="${SEED_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud storage buckets create "gs://${TFSTATE_BUCKET}" \
    --project="${SEED_PROJECT_ID}" \
    --location="${DEFAULT_REGION}" \
    --uniform-bucket-level-access \
    --public-access-prevention
  gcloud storage buckets update "gs://${TFSTATE_BUCKET}" --versioning
  echo "Created bucket gs://${TFSTATE_BUCKET} with versioning enabled"
else
  echo "Bucket gs://${TFSTATE_BUCKET} already exists"
fi

echo ""
echo "=== BOOTSTRAP STEP 01 COMPLETED ==="
echo "SHOWCASE_FOLDER_ID=${SHOWCASE_FOLDER_ID}"
echo "SEED_PROJECT_ID=${SEED_PROJECT_ID}"
echo "TFSTATE_BUCKET=gs://${TFSTATE_BUCKET}"
