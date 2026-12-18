# Keep it clean

Each deploy pushes a new image. An Artifact Registry cleanup policy on the repositories the user deploys to often stops them piling up again. [`cleanup-policy.json`](cleanup-policy.json) deletes versions older than 30 days and keeps the 5 newest of each package and any tag starting with `latest`. It deletes tagged versions too, because deploy scripts tag every image.

With the user's approval, for each repository:

1. Set the policy in dry-run mode: `gcloud artifacts repositories set-cleanup-policies <repo> --location=<location> --policy=<this skill's folder>/cleanup-policy.json --dry-run`. Check that `gcloud artifacts repositories describe` shows `cleanupPolicyDryRun: true`.
2. Preview it yourself: per package, sort versions by create time, keep the 5 newest and any `latest` tag, and mark the rest older than 30 days. Compare the marked digests with the ones every current revision and job uses. A live digest in the preview blocks the next step until a Keep rule covers its package, such as `packageNamePrefixes`.
3. Dry-run results appear only in Data Access audit logs. Check `gcloud projects get-iam-policy <proj>` for an `auditConfigs` entry that turns on `DATA_WRITE` for `artifactregistry.googleapis.com`. If there is none, ask the user to choose: turn those logs on (an IAM policy change), or rely on the preview.
4. After the policy's first daily pass, read its dry-run deletes with `gcloud logging read 'protoPayload.serviceName="artifactregistry.googleapis.com" AND protoPayload.request.validateOnly=true' --freshness=2d`. Ask before you switch the policy on with `--policy=<file> --no-dry-run`.

Done when each approved repository shows the policy in dry run, the preview reaches no live image, and the user knows how the dry run will be checked and when to come back.

Then offer a read-only pass over what this skill does not scan: every other bucket (including `gcf-sources-*` and `gcf-v2-sources-*`, which keep a source zip for every deploy), Compute Engine disks, snapshots and images, BigQuery datasets, log buckets kept longer than 30 days, and Firebase Hosting versions. Offer a lifecycle rule that deletes objects older than 30 days in each `*_cloudbuild` and `run-sources-*` bucket.
