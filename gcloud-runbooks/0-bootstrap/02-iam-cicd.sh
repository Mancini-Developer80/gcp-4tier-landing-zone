#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../env.sh"

SEED_PROJECT_ID="prj-${PREFIX}-seed"
TFSTATE_BUCKET="bkt-${PREFIX}-tfstate-${ORG_ID}"
TF_SA_NAME="sa-${PREFIX}-terraform"
TF_SA_EMAIL="${TF_SA_NAME}@${SEED_PROJECT_ID}.iam.gserviceaccount.com"

FOLDER_RESOURCE_NAME=$(gcloud resource-manager folders list \
  --organization="${ORG_ID}" \
  --filter="displayName=${SHOWCASE_FOLDER_NAME}" \
  --format="value(name)" | tr -d '\r\n')

SHOWCASE_FOLDER_ID="${FOLDER_RESOURCE_NAME#folders/}"

if [[ -z "${SHOWCASE_FOLDER_ID}" ]]; then
  echo "ERROR: Folder ${SHOWCASE_FOLDER_NAME} not found."
  exit 1
fi
echo "Target isolated folder ID: ${SHOWCASE_FOLDER_ID}"

echo "=== 2. Creating Terraform automation Service Account ==="
if ! gcloud iam service-accounts describe "${TF_SA_EMAIL}" --project="${SEED_PROJECT_ID}" >/dev/null 2>&1; then
  gcloud iam service-accounts create "${TF_SA_NAME}" \
    --display-name="Landing Zone Terraform Automation SA" \
    --project="${SEED_PROJECT_ID}"
  echo "Created Service Account: ${TF_SA_EMAIL}"
else
  echo "Service Account already exists: ${TF_SA_EMAIL}"
fi

echo "Waiting for IAM propagation..."
sleep 10

echo "=== 3. Binding least-privilege IAM roles on folder ${SHOWCASE_FOLDER_ID} ==="
FOLDER_ROLES=(
  "roles/resourcemanager.folderAdmin"
  "roles/resourcemanager.projectCreator"
  "roles/resourcemanager.projectDeleter"
  "roles/compute.xpnAdmin"
  "roles/compute.networkAdmin"
  "roles/compute.securityAdmin"
  "roles/iam.securityAdmin"
  "roles/logging.admin"
  "roles/bigquery.admin"
)

for ROLE in "${FOLDER_ROLES[@]}"; do
  gcloud resource-manager folders add-iam-policy-binding "${SHOWCASE_FOLDER_ID}" \
    --member="serviceAccount:${TF_SA_EMAIL}" \
    --role="${ROLE}" \
    --quiet >/dev/null
  echo "Bound ${ROLE}"
done

gcloud organizations add-iam-policy-binding "${ORG_ID}" \
  --member="serviceAccount:${TF_SA_EMAIL}" \
  --role="roles/orgpolicy.policyAdmin" \
  --quiet >/dev/null
echo "Bound roles/orgpolicy.policyAdmin on organization ${ORG_ID}"

echo "=== 4. Granting Billing User & State Bucket access ==="
gcloud beta billing accounts add-iam-policy-binding "${BILLING_ACCOUNT_ID}" \
  --member="serviceAccount:${TF_SA_EMAIL}" \
  --role="roles/billing.user" \
  --quiet >/dev/null

gcloud storage buckets add-iam-policy-binding "gs://${TFSTATE_BUCKET}" \
  --member="serviceAccount:${TF_SA_EMAIL}" \
  --role="roles/storage.objectAdmin" \
  --quiet >/dev/null

echo "=== 5. Enabling Service Account Impersonation ==="
gcloud iam service-accounts add-iam-policy-binding "${TF_SA_EMAIL}" \
  --member="user:${ADMIN_USER}" \
  --role="roles/iam.serviceAccountTokenCreator" \
  --project="${SEED_PROJECT_ID}" \
  --quiet >/dev/null

echo "=== BOOTSTRAP STEP 02 COMPLETED: ${TF_SA_EMAIL} ==="