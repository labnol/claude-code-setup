---
name: gcloud-cleanup
description: Find unused container images, old revisions, quiet Cloud Run services and old registry buckets in your Google Cloud projects, then delete the ones you approve.
argument-hint: "Optional: the projects to check. Leave it empty to check them all."
disable-model-invocation: true
---

Free up storage in the user's Google Cloud projects. Steps 1 and 2 only read. Delete only what the user approves in step 3, because the deletes are permanent: images, revisions and services cannot be restored, and a deleted bucket comes back only if its soft delete policy is on.

Four words sort everything you find:

- **Live**: a revision in a service's traffic list, the service's latest ready or latest created revision, every image digest those revisions use (including the child platform digests of a live multi-arch manifest list), and every image a Cloud Run job, function or App Engine version uses.
- **Idle**: a revision that is not live. Its image becomes unused once the revision is deleted, unless a live revision uses the same digest or the revision is kept as a rollback.
- **Unused**: an image or bucket that nothing live uses, including images used only by idle revisions you will delete.
- **Quiet**: a service with no request in its request logs for the last 30 days, found by the _quiet check_ in step 1.

Run every command under `bash`, because zsh does not split `$var` into words. Write each script longer than one line to a file in the scratchpad and run it with `bash <file>`: nested quotes inside `bash -c '...'` break. Add `</dev/null` to each `gcloud` call so a prompt fails fast. Never answer yes to enabling an API. Pass `--account=<acct> --project=<proj>` on every project-scoped command, and use `--format=json` or `--format=value(...)` for every read.

Report sizes in decimal units (1 GB is 10^9 bytes). Build a Cloud Console link for every project, service, function, repository and bucket you name from the table in [`CONSOLE-LINKS.md`](CONSOLE-LINKS.md).

## 1. Find

1. List the accounts with `gcloud auth list` and the projects of each with `gcloud projects list --account=...`. If a login has expired, tell the user to run `! gcloud auth login <account>`, and continue with the other accounts. If the user named projects, check only those. A project can appear under several accounts: record one account per project, and when a read or a delete is refused, retry it once with another account that lists the project.
2. Keep the projects that have `artifactregistry`, `containerregistry`, `run`, `cloudfunctions` or `appengine` enabled (`gcloud services list --enabled`). Note whether `container` (GKE) or `compute` (Compute Engine) is enabled. Run up to 12 projects at a time.
3. In each project, collect:
   - Cloud Run services, then the revisions of each service with `--region` set to that service's region. Without `--region` the list fails. One service name can exist in several regions, so key every service and revision by region and name. Record the live revisions, their image digests and each service's ready condition. A revision with no digest runs either `scratch` (a source-less service, nothing to keep) or an image by tag: find that tag's digest in the image lists and count it live.
   - Cloud Run jobs (`gcloud run jobs list`) and the image digests they use.
   - Functions with their generation and registry, and App Engine versions. A 1st gen function does not report its image digest.
   - Every Docker repository in `STANDARD_REPOSITORY` mode (`gcloud artifacts repositories list`) and its images with `gcloud artifacts docker images list <host>/<project>/<repo> --include-tags`. Remote repositories are caches and virtual repositories only point at others, so leave both out. A package can be nested, such as `gcr.io/cloud-run-source-deploy/<name>`, so compare full package paths.
   - The old Container Registry buckets (`artifacts.<project>.appspot.com` and its `us.`, `eu.` and `asia.` forms) with their size, date range and `gcloud artifacts settings describe` redirection state. They hold image layers only, so a digest search inside them proves nothing. Also note `<project>_cloudbuild` and `run-sources-*` buckets. Record each bucket's soft delete duration (`gcloud storage buckets describe --format='value(soft_delete_policy.retentionDurationSeconds)'`).
   - A project where any of these reads is refused, even after the other account, is not fully read.
4. Build one set of live image digests across all scanned projects, because a service can run an image stored in another project. Match by digest, not by package: 2nd gen functions deployed together often run one digest stored in another function's package. Then mark each image, revision and bucket live, idle or unused.
5. Run the _quiet check_ on each live service: `gcloud logging read 'resource.type="cloud_run_revision" AND resource.labels.service_name="<name>" AND resource.labels.location="<region>" AND log_id("run.googleapis.com/requests")' --freshness=30d --limit=1`. No entry makes the service quiet, but only when the project's `_Default` log sink is enabled with no exclusions (`gcloud logging sinks describe _Default`). Otherwise call it unknown. For each quiet service note its last deploy date, its minimum instances, and whether `goog-managed-by: cloudfunctions` marks it as a function.
6. Search the current working directory, and any folder the user names, for each repository path you are about to offer, such as `gcr.io/<project>` or `<region>-docker.pkg.dev/<project>`. A deploy script, CI config or Dockerfile `FROM` line may pull an image by tag. Note each hit, and whether the file pulls an existing tag or only pushes a fresh one, such as a commit hash.

Done when every project is either checked or listed as one you could not read, with the reason.

## 2. Report and ask

Show one table per project: what is unused, the count, the size, the date range, and what stays. If the user named projects, warn that images used from unscanned projects were not checked. Then sort the findings into three groups, and number every item across all groups so the user can answer with numbers.

- **Clearly unused**: idle revisions, and images that nothing live uses, in projects without GKE or Compute Engine.
- **Check first**:
  - Any image in a project with GKE or Compute Engine enabled. Clusters, VMs and instance templates can run images, and they are not inspected.
  - Any repository or bucket that a 1st gen function in the same project may use, such as `gcf-artifacts` or a `gcr.io` path with `gcf` in it.
  - Any image whose path or tag turned up in the code search, with the file that names it and whether that file pulls an old tag.
  - Every old registry or build bucket, above all in a project that still runs a service, function or App Engine version deployed from a `gcr.io` image whose digest is in no repository. With redirection on, gcr.io pulls go to Artifact Registry and never read the bucket. With redirection off, that live image may sit in the bucket.
- **Quiet services**: each quiet service, with its last deploy date. Say that deleting a service with zero minimum instances frees no storage, that logs reach back only 30 days so a rare caller is missed, and that a function's service is removed by deleting the function.

Keep the 2 most recent idle revisions, and their images, of any service deployed in the last 30 days as rollback versions. Mention them and leave them out of what you offer. Leave out build cache packages (paths ending in `/cache`): the next deploy rebuilds them, and deleting them only slows that build. Leave out buckets that may hold user data such as uploads, and anything in a project you could not fully read.

End with one question that names each project and what would be deleted in it, lists the buckets on their own lines with their soft delete duration so each one is confirmed, and says which services would lose their rollback revisions. Say plainly when a bucket's soft delete is off, because that delete cannot be undone. Stop there until the user answers. When the user asks for the list again, show only what is still left, with the same numbers.

## 3. Delete what was approved

For each approved project:

1. Fetch the services, jobs, revisions and their digests again. If any of them changed since step 1, rebuild that project's lists from what exists now, and delete only approved items that are still idle or unused. Say what dropped out.
2. Delete the idle revisions first: `gcloud run revisions delete <name> --region=<region> --quiet`.
3. Delete an approved quiet service only after the quiet check still finds no request: `gcloud run services delete <name> --region=<region> --quiet`, or `gcloud functions delete <name> --region=<region> --quiet` for a function.
4. Delete images by digest: `gcloud artifacts docker images delete <package>@<digest> --delete-tags --quiet`. Keep every digest that a revision existing now uses, live or kept, and every image pushed in the last hour, because a deploy may be about to use it. Skip every child digest of a live multi-arch manifest list. Delete a whole package in one call only when it holds no live image.
5. Delete the buckets the user confirmed with `gcloud storage rm -r --all-versions gs://<bucket> --quiet`, only while `gcloud builds list --ongoing` is empty in that project. Report any bucket that a retention policy or hold keeps.

Run many deletes at once with a small helper script that takes one target line per call, carrying the account, project and item, and appends the item to `ok.log`, or the item, a tab and the error to `failed.log`, such as `xargs -P 6 -n3 bash delete-one.sh < targets`. Six at a time is a safe limit. Give each round of deletes its own folder, so earlier logs stay. A round is complete only when the items in its `ok.log` and `failed.log` together equal the lines in its `targets`. Retry each refused item once with the project's other account, then report what still failed. On macOS, `xargs -I` with a long command line prints `command line cannot be assembled, too long` and runs nothing, so the count is the check.

## 4. Verify and report

1. List every repository and bucket you touched again. Each must hold only its live images and kept rollbacks. Rerun step 3 for anything left over. The repository size in the console updates hours later.
2. Confirm each live revision still exists, and compare each service's ready condition with the one you recorded in step 1: a service that was not ready then is not a result of the deletes. Then read each live service's request logs since the deletes, and compare its `5xx` count with the same span before them, at least 15 minutes each.
3. For each deleted bucket, read its generation and hard delete time from the JSON API: `curl -H "Authorization: Bearer $(gcloud auth print-access-token --account=<acct>)" "https://storage.googleapis.com/storage/v1/b?project=<proj>&softDeleted=true"`. In gcloud 596, `gcloud storage ls --soft-deleted --buckets` shows the name but not the generation. Restoring takes two commands, because a restored bucket comes back empty: `gcloud storage restore gs://<bucket>#<generation>`, then `gcloud storage restore 'gs://<bucket>/**' --async` for its objects. Give the user both, and the date they stop working. Soft-deleted data is billed until that date.
4. Tell the user what was deleted per project and roughly how much space was freed. Say what can still be recovered. Then list what you left and why, including failed deletes, projects you could not read, and images and buckets that became unused when their quiet service was deleted, to offer in the next round.
5. Offer to keep the images from piling up again with [`KEEP-CLEAN.md`](KEEP-CLEAN.md).
