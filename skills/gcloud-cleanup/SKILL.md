---
name: gcloud-cleanup
description: Find unused container images and old revisions in your Google Cloud projects, then delete the ones you approve.
argument-hint: "Optional: the projects to check. Leave it empty to check them all."
disable-model-invocation: true
---

Free up storage in the user's Google Cloud projects. Steps 1 and 2 only read. Delete only what the user approves in step 3, because the deletes are permanent: images and revisions cannot be restored, and a deleted bucket comes back only through its soft delete window.

Three words sort everything you find:

- **Live**: a revision in a service's traffic list, the service's latest ready or latest created revision, every image digest those revisions use, and every image a function or App Engine version uses.
- **Idle**: a revision that is not live. Its image is still in use until the revision is deleted.
- **Unused**: an image or bucket that nothing live or idle uses.

Run every command under `bash`, because zsh does not split `$var` into words. Add `</dev/null` to each `gcloud` call so a prompt fails fast. Never answer yes to enabling an API.

## 1. Find

1. List the accounts with `gcloud auth list` and the projects of each with `gcloud projects list --account=...`. If a login has expired, note it for the report and continue with the rest. If the user named projects, check only those.
2. Keep the projects that have `artifactregistry`, `containerregistry`, `run`, `cloudfunctions` or `appengine` enabled (`gcloud services list --enabled`). Run up to 12 projects at a time.
3. In each project, collect:
   - Cloud Run services, then the revisions of each service with `--region` set to that service's region. Without `--region` the list fails. Record the live revisions and their image digests.
   - Functions with their environment and registry, and App Engine versions.
   - Every Docker repository (`gcloud artifacts repositories list`) and its images with `gcloud artifacts docker images list <host>/<project>/<repo> --include-tags`. A package can be nested, such as `gcr.io/cloud-run-source-deploy/<name>`, so compare full package paths.
   - The old Container Registry buckets (`artifacts.<project>.appspot.com` and its `us.`, `eu.` and `asia.` forms) with their size, date range and `gcloud artifacts settings describe` redirection state. Also note `<project>_cloudbuild` and `run-sources-*` buckets.
4. Mark each image and bucket live, idle or unused.

Done when every project is either checked or listed as one you could not read, with the reason.

## 2. Report and ask

Show one table per project: what is unused, the count, the size, the date range, and what stays. Then sort the findings into two groups.

- **Clearly unused**: images and old buckets that nothing live uses, plus idle revisions.
- **Check first**: an old registry bucket in a project that still runs a service, function or App Engine version deployed from a `gcr.io` image. The live image may sit in that bucket.

Keep the newest images and idle revisions of a service that has been deployed in the last month, as its rollback versions. Mention them and leave them out of what you offer. Leave out whole services, buckets that may hold user data such as uploads, and anything in a project you could not fully read.

End with one question that names each project and what would be deleted in it, and says which services would lose their rollback revisions. Stop there until the user answers.

## 3. Delete what was approved

For each approved project:

1. Fetch the services, live revisions and live digests again. If anything changed since step 1, skip that project and say why.
2. Delete the idle revisions first: `gcloud run revisions delete <name> --region=<region> --quiet`.
3. Delete images by digest: `gcloud artifacts docker images delete <package>@<digest> --delete-tags --quiet`. Delete a whole package in one call only when it holds no live image.
4. Delete approved buckets with `gcloud storage rm -r gs://<bucket> --quiet`.

Run many deletes at once with a small helper script that takes one item per call, such as `xargs -P 12 -n1 bash delete-one.sh < targets`. On macOS, `xargs -I` with a long command line runs nothing and still exits 0, so check the results rather than the exit code.

## 4. Verify and report

1. List every repository and bucket you touched again. Each must hold only its live images. Rerun step 3 for anything left over.
2. Confirm each live revision still exists, and read the last few hours of its request logs to check that its status codes have not changed.
3. Tell the user what was deleted per project and roughly how much space was freed. Say what can still be recovered: buckets until their soft delete window ends, images and revisions never. Then list what you left and why, including the projects you could not read.
