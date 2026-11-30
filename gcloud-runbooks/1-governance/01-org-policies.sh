#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../env.sh"

ALLOWED_REGION="${DEFAULT_REGION:-europe-west3}"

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
echo "Enforced region: ${ALLOWED_REGION}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "=== 2. Applying gcp.resourceLocations (${ALLOWED_REGION}) ==="
cat <<EOF > "${TMP_DIR}/resource_locations.yaml"
name: folders/${SHOWCASE_FOLDER_ID}/policies/gcp.resourceLocations
spec:
  rules:
    - values:
        allowedValues:
          - "in:${ALLOWED_REGION}-locations"
EOF
gcloud org-policies set-policy "${TMP_DIR}/resource_locations.yaml" --quiet >/dev/null
echo "Applied gcp.resourceLocations"

echo "=== 3. Applying iam.disableServiceAccountKeyCreation ==="
cat <<EOF > "${TMP_DIR}/disable_sa_keys.yaml"
name: folders/${SHOWCASE_FOLDER_ID}/policies/iam.disableServiceAccountKeyCreation
spec:
  rules:
    - enforce: true
EOF
gcloud org-policies set-policy "${TMP_DIR}/disable_sa_keys.yaml" --quiet >/dev/null
echo "Applied iam.disableServiceAccountKeyCreation"

echo "=== 4. Applying storage.uniformBucketLevelAccess ==="
cat <<EOF > "${TMP_DIR}/uniform_bucket_access.yaml"
name: folders/${SHOWCASE_FOLDER_ID}/policies/storage.uniformBucketLevelAccess
spec:
  rules:
    - enforce: true
EOF
gcloud org-policies set-policy "${TMP_DIR}/uniform_bucket_access.yaml" --quiet >/dev/null
echo "Applied storage.uniformBucketLevelAccess"

echo "=== 5. Applying storage.publicAccessPrevention ==="
cat <<EOF > "${TMP_DIR}/public_access_prevention.yaml"
name: folders/${SHOWCASE_FOLDER_ID}/policies/storage.publicAccessPrevention
spec:
  rules:
    - enforce: true
EOF
gcloud org-policies set-policy "${TMP_DIR}/public_access_prevention.yaml" --quiet >/dev/null
echo "Applied storage.publicAccessPrevention"

echo "=== GOVERNANCE STEP 01 COMPLETED ON FOLDER ${SHOWCASE_FOLDER_ID} ==="