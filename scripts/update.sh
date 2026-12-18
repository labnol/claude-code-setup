#!/usr/bin/env bash
# Compare each skill in vendor/skill-lock.json with its upstream repository.
#   ./scripts/update.sh          show what changed, change nothing
#   ./scripts/update.sh --apply  copy the changed skills into vendor/ and update vendor/skill-lock.json
# Review the diff before you commit. An update can rename skills or make
# them call new skills.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
APPLY="${1:-}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
python3 - "$REPO" "$TMP" "$APPLY" <<'PY'
import json, os, subprocess, sys, datetime
repo, tmp, apply = sys.argv[1], sys.argv[2], sys.argv[3] == "--apply"
lock_path = os.path.join(repo, "vendor", "skill-lock.json")
lock = json.load(open(lock_path))
now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")
clones = {}
changed = 0
for name, e in sorted(lock["skills"].items()):
    src = e["source"]
    if src not in clones:
        dest = os.path.join(tmp, src.replace("/", "__"))
        subprocess.run(["git", "clone", "-q", "--depth", "1", e["sourceUrl"], dest], check=True)
        clones[src] = dest
    up = os.path.join(clones[src], os.path.dirname(e["skillPath"]))
    local = os.path.join(repo, "vendor", name)
    if not os.path.isdir(up):
        print(f"GONE     {name}: {src} no longer has {e['skillPath']}. Check its changelog for a rename.")
        continue
    diff = subprocess.run(["diff", "-rq", "-x", ".git", up, local], capture_output=True, text=True).stdout
    if not diff:
        print(f"same     {name}")
        continue
    changed += 1
    print(f"CHANGED  {name}")
    for line in diff.strip().splitlines():
        print("         " + line.replace(up, "upstream").replace(local, "local"))
    if apply:
        subprocess.run(["rsync", "-a", "--delete", "--exclude", ".git", up + "/", local + "/"], check=True)
        tree = subprocess.run(["git", "-C", clones[src], "rev-parse", "HEAD:" + os.path.dirname(e["skillPath"])],
                              capture_output=True, text=True, check=True).stdout.strip()
        e.update(skillFolderHash=tree, updatedAt=now)
if apply and changed:
    json.dump(lock, open(lock_path, "w"), indent=2)
    open(lock_path, "a").write("\n")
    print(f"\nUpdated {changed} skill(s). Check the new SKILL.md files for skills they call that are not installed.")
elif changed:
    print(f"\n{changed} skill(s) changed. Run ./scripts/update.sh --apply to copy them.")
PY
