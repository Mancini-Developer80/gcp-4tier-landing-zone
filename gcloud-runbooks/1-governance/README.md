# Tier 1 — Governance (Organization Policies)

This tier enforces preventive guardrails on the isolated showcase folder `fldr-lz-lab-showcase` (`509789588399`), aligned with `europe-west3` (Frankfurt) and least-privilege identity practices.

## Enforced Guardrails

- **Allowed Resource Locations (`constraints/gcp.resourceLocations`):** Restricts location-dependent resources to `in:europe-west3-locations`.
- **Disable Service Account Key Creation (`constraints/iam.disableServiceAccountKeyCreation`):** Prevents creation of static exported Service Account keys (`enforce: true`). _(Note: GCP also offers the newer managed constraint `constraints/iam.managed.disableServiceAccountKeyCreation` supporting dry-run and simulation)._
- **Uniform Bucket-Level Access (`constraints/storage.uniformBucketLevelAccess`):** Enforces uniform IAM permissions across Cloud Storage buckets (`enforce: true`).
- **Public Access Prevention (`constraints/storage.publicAccessPrevention`):** Blocks public access on Cloud Storage buckets (`enforce: true`).

## Runbooks

1. `01-org-policies.sh` — Resolves the showcase folder ID and applies the Org Policy v2 specifications to `folders/<SHOWCASE_FOLDER_ID>`.

## Sequential gcloud Reference

Non-sensitive policy application sequence using generic placeholders:

```bash
gcloud org-policies set-policy resource_locations.yaml
gcloud org-policies set-policy disable_sa_keys.yaml
gcloud org-policies set-policy uniform_bucket_access.yaml
gcloud org-policies set-policy public_access_prevention.yaml
```

name: folders/<SHOWCASE_FOLDER_ID>/policies/gcp.resourceLocations
spec:
  rules:
    - values:
        allowedValues:
          - "in:europe-west3-locations"
