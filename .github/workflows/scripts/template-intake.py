import json
import os
import subprocess
import sys
from datetime import UTC, datetime, timedelta
from pathlib import Path

IDEAS = "https://github.com/noctalia-dev/community-templates/discussions/categories/template-ideas"
USER_TEMPLATES = "https://docs.noctalia.dev/noctalia/theming/app-theming/#user-templates"
REDIRECT = (
    "This catalog accepts fixes and compatibility updates to existing templates. "
    f"Please propose new catalog entries in [Template Ideas]({IDEAS}) and wait for a maintainer invitation, "
    f"or publish your work as a [Noctalia user template]({USER_TEMPLATES})."
)


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args])


def gh_json(*args: str):
    return json.loads(subprocess.check_output(["gh", "api", *args]))


def eligible(pr: dict, now: datetime) -> bool:
    return (
        pr["state"] == "open"
        and pr["base"]["ref"] == "main"
        and all(label["name"] != "approved-new-template" for label in pr["labels"])
        and (not pr["draft"] or now - datetime.fromisoformat(pr["created_at"]) >= timedelta(hours=48))
    )


def added_manifests(base: str, head: str) -> list[str]:
    paths = git(
        "diff", "--name-only", "-z", "--no-renames", "--diff-filter=A",
        f"{base}...{head}", "--", ":(glob)*/template.toml",
    )
    # A branch can add a manifest that landed on main after it forked.
    return [
        path for path in os.fsdecode(paths).split("\0")
        if path and not git("--literal-pathspecs", "ls-tree", "-z", base, "--", path)
    ]


def inspect(pr: dict, repo: str, base: str, now: datetime, event: str) -> None:
    if not eligible(pr, now) or (event == "pull_request_target" and pr["draft"]):
        return

    number = pr["number"]
    head = pr["head"]["sha"]
    pull = f"{repo}/pulls/{number}"
    git("fetch", "--no-tags", "--no-recurse-submodules", "origin", f"refs/pull/{number}/head")
    if git("rev-parse", "FETCH_HEAD").decode().strip() != head:
        print(f"#{number}: head changed during fetch, skipping")
        return

    paths = added_manifests(base, head)
    if not paths:
        return
    if event == "workflow_dispatch":
        print(f"Would close #{number}: {json.dumps(paths)}")
        return

    if gh_json(f"{repo}/git/ref/heads/main")["object"]["sha"] != base:
        print(f"#{number}: main changed during intake, skipping")
        return
    current = gh_json(pull)
    if not eligible(current, now) or current["draft"] != pr["draft"] or current["head"]["sha"] != head:
        print(f"#{number}: PR changed during intake, skipping")
        return

    subprocess.run(["gh", "api", "--silent", "-X", "PATCH", pull, "-f", "state=closed"], check=True)
    print(f"Closed #{number}: {json.dumps(paths)}", flush=True)
    subprocess.run(
        ["gh", "api", "--silent", "-X", "POST", f"{repo}/issues/{number}/comments", "-f", f"body={REDIRECT}"],
        check=True,
    )


def main() -> int:
    event = os.environ["GITHUB_EVENT_NAME"]
    repo = f"repos/{os.environ['GITHUB_REPOSITORY']}"
    base = git("rev-parse", "HEAD").decode().strip()
    now = datetime.now(UTC)
    if event == "pull_request_target":
        number = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_bytes())["number"]
        pulls = [gh_json(f"{repo}/pulls/{number}")]
    else:
        pages = gh_json("--paginate", "--slurp", f"{repo}/pulls?state=open&base=main&per_page=100")
        pulls = (pr for page in pages for pr in page)

    failed = False
    for pr in pulls:
        try:
            inspect(pr, repo, base, now, event)
        except subprocess.CalledProcessError as error:
            print(f"#{pr['number']}: {error}", file=sys.stderr)
            failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
