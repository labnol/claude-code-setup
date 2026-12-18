# Cloud Console links

Use Markdown links with these targets. Every link carries `project=<project>`.

| What | Link |
|---|---|
| Project | `https://console.cloud.google.com/home/dashboard?project=<project>` |
| Cloud Run service | `https://console.cloud.google.com/run/detail/<region>/<service>/metrics?project=<project>` |
| Cloud Run job | `https://console.cloud.google.com/run/jobs/details/<region>/<job>/executions?project=<project>` |
| 1st gen function | `https://console.cloud.google.com/functions/details/<region>/<function>?env=gen1&project=<project>` |
| 2nd gen function | `https://console.cloud.google.com/functions/details/<region>/<function>?env=gen2&project=<project>` |
| App Engine versions | `https://console.cloud.google.com/appengine/versions?project=<project>` |
| Docker repository | `https://console.cloud.google.com/artifacts/docker/<project>/<location>/<repo>?project=<project>` |
| Bucket | `https://console.cloud.google.com/storage/browser/<bucket>?project=<project>` |
| Deleted bucket | `https://console.cloud.google.com/storage/browser?project=<project>` |

A function's name keeps its case (`sendReport`), while its Cloud Run service is lowercase (`sendreport`). Read the name from `gcloud functions list`.
