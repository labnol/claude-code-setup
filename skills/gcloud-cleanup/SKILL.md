---
name: gcloud-cleanup
description: Find unused container images and old revisions in your Google Cloud projects, then delete the ones you approve.
argument-hint: "Optional: the projects to check. Leave it empty to check them all."
disable-model-invocation: true
---

Free up storage in the user's Google Cloud projects. Steps 1 and 2 only read. Delete only what the user approves in step 3, because the deletes are permanent: images and revisions cannot be restored, and a deleted bucket comes back only if its soft delete policy is on.

Three words sort everything you find:

- **Live**: a revision in a service's traffic list, the service's latest ready or latest created revision, every image digest those revisions use (including the child platform digests of a live multi-arch manifest list), and every image a Cloud Run job, function or App Engine version uses.
- **Idle**: a revision that is not live. Its image becomes unused once the revision is deleted, unless a live revision uses the same digest or the revision is kept as a rollback.
- **Unused**: an image or bucket that nothing live uses, including images used only by idle revisions you will delete.

Run every command under `bash`, because zsh does not split `$var` into words. Add `</dev/null` to each `gcloud` call so a prompt fails fast. Never answer yes to enabling an API. Pass `--account=<acct> --project=<proj>` on every project-scoped command, and use `--format=json` or `--format=value(...)` for every read.

## 1. Find

1. List the accounts with `gcloud auth list` and the projects of each with `gcloud projects list --account=...`. If a login has expired, note it for the report and continue with the rest. If the user named projects, check only those.
2. Keep the projects that have `artifactregistry`, `containerregistry`, `run`, `cloudfunctions` or `appengine` enabled (`gcloud services list --enabled`). Note whether `container` (GKE) or `compute` (Compute Engine) is enabled. Run up to 12 projects at a time.
3. In each project, collect:
   - Cloud Run services, then the revisions of each service with `--region` set to that service's region. Without `--region` the list fails. Record the live revisions and their image digests.
   - Cloud Run jobs (`gcloud run jobs list`) and the image digests they use.
   - Functions with their generation and registry, and App Engine versions. A 1st gen function does not report its image digest.
   - Every Docker repository in `STANDARD_REPOSITORY` mode (`gcloud artifacts repositories list`) and its images with `gcloud artifacts docker images list <host>/<project>/<repo> --include-tags`. Remote repositories are caches and virtual repositories only point at others, so leave both out. A package can be nested, such as `gcr.io/cloud-run-source-deploy/<name>`, so compare full package paths.
   - The old Container Registry buckets (`artifacts.<project>.appspot.com` and its `us.`, `eu.` and `asia.` forms) with their size, date range and `gcloud artifacts settings describe` redirection state. Also note `<project>_cloudbuild` and `run-sources-*` buckets. Record each bucket's soft delete duration (`gcloud storage buckets describe --format='value(soft_delete_policy.retentionDurationSeconds)'`).
4. Build one set of live image digests across all scanned projects, because a service can run an image stored in another project. Then mark each image, revision and bucket live, idle or unused.
5. Search the current working directory, and any folder the user names, for each repository path you are about to offer, such as `gcr.io/<project>` or `<region>-docker.pkg.dev/<project>`. A deploy script, CI config or Dockerfile `FROM` line may pull an image by tag. Note each hit.

Done when every project is either checked or listed as one you could not read, with the reason.

## 2. Report and ask

Show one table per project: what is unused, the count, the size, the date range, and what stays. If the user named projects, warn that images used from unscanned projects were not checked. Then sort the findings into two groups.

- **Clearly unused**: idle revisions, and images that nothing live uses, in projects without GKE or Compute Engine.
- **Check first**:
  - Any image in a project with GKE or Compute Engine enabled. Clusters, VMs and instance templates can run images, and they are not inspected.
  - Any repository or bucket that a 1st gen function in the same project may use, such as `gcf-artifacts` or a `gcr.io` path with `gcf` in it.
  - Any image whose path or tag turned up in the code search, with the file that names it.
  - Every old registry or build bucket, above all in a project that still runs a service, function or App Engine version deployed from a `gcr.io` image. The live image may sit in that bucket.

Keep the 2 most recent idle revisions, and their images, of any service deployed in the last 30 days as rollback versions. Mention them and leave them out of what you offer. Leave out build cache packages (paths ending in `/cache`): the next deploy rebuilds them, and deleting them only slows that build. Leave out whole services, buckets that may hold user data such as uploads, and anything in a project you could not fully read.

End with one question that names each project and what would be deleted in it, lists the buckets on their own lines with their soft delete duration so each one is confirmed, and says which services would lose their rollback revisions. Say plainly when a bucket's soft delete is off, because that delete cannot be undone. Stop there until the user answers.

## 3. Delete what was approved

For each approved project:

1. Fetch the services, jobs, live revisions and live digests again. If anything changed since step 1, skip that project and say why.
2. Delete the idle revisions first: `gcloud run revisions delete <name> --region=<region> --quiet`.
3. Delete images by digest: `gcloud artifacts docker images delete <package>@<digest> --delete-tags --quiet`. Skip every child digest of a live multi-arch manifest list. Delete a whole package in one call only when it holds no live image.
4. Delete the buckets the user confirmed with `gcloud storage rm -r --all-versions gs://<bucket> --quiet`. Report any bucket that a retention policy or hold keeps.

Run many deletes at once with a small helper script that takes one item per call and appends the item to `ok.log` or `failed.log`, such as `xargs -P 6 -n1 bash delete-one.sh < targets`. Six at a time is a safe limit. The run is complete only when the lines in `ok.log` equal the lines in `targets`. On macOS, `xargs -I` with a long command line prints `command line cannot be assembled, too long` and runs nothing, so the count is the check.

## 4. Verify and report

1. List every repository and bucket you touched again. Each must hold only its live images and kept rollbacks. Rerun step 3 for anything left over.
2. Confirm each live revision still exists and is ready. Then read each live service's request logs since the deletes, and compare its `5xx` count with the same span before them.
3. Tell the user what was deleted per project and roughly how much space was freed. Say what can still be recovered: each bucket until its soft delete duration ends, and images and revisions never. Then list what you left and why, including failed deletes and projects you could not read.
