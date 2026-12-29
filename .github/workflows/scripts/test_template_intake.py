import runpy
import subprocess
import tempfile
import unittest
from contextlib import chdir
from datetime import UTC, datetime, timedelta
from pathlib import Path

intake = runpy.run_path(str(Path(__file__).with_name("template-intake.py")))
added_manifests = intake["added_manifests"]
eligible = intake["eligible"]
NOW = datetime(2026, 12, 29, tzinfo=UTC)


def git(*args: str) -> str:
    return subprocess.check_output(
        ["git", "-c", "user.name=Test", "-c", "user.email=test@example.com", "-c", "core.hooksPath=/dev/null", *args],
        text=True,
    ).strip()


def commit(files: dict[str, str]) -> str:
    for name, content in files.items():
        path = Path(name)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
    git("add", ".")
    git("commit", "-qm", "fixture")
    return git("rev-parse", "HEAD")


class TemplateIntakeTest(unittest.TestCase):
    def test_classifies_changes_against_current_main(self):
        with tempfile.TemporaryDirectory() as tmp, chdir(tmp):
            git("init", "-q")
            fork = commit({"existing/template.toml": "v1"})
            maintenance = commit({"existing/template.toml": "v2", "existing/sub/template.toml": "nested"})
            proposal = commit({"new/template.toml": "proposed"})
            git("checkout", "-q", "--detach", fork)
            main = commit({"new/template.toml": "already listed"})
            git("mv", "existing", "renamed")
            rename = commit({})

            self.assertEqual(added_manifests(fork, maintenance), [])
            self.assertEqual(added_manifests(fork, proposal), ["new/template.toml"])
            self.assertEqual(added_manifests(main, proposal), [])
            self.assertEqual(added_manifests(main, rename), ["renamed/template.toml"])

    def test_drafts_get_at_least_48_hours(self):
        pr = {"state": "open", "base": {"ref": "main"}, "labels": [], "draft": True}
        pr["created_at"] = (NOW - timedelta(hours=47, minutes=59)).isoformat()
        self.assertFalse(eligible(pr, NOW))
        pr["created_at"] = (NOW - timedelta(hours=48)).isoformat()
        self.assertTrue(eligible(pr, NOW))
        self.assertTrue(eligible({**pr, "draft": False, "created_at": NOW.isoformat()}, NOW))

    def test_intake_leaves_other_prs_alone(self):
        pr = {"state": "open", "base": {"ref": "main"}, "labels": [], "draft": False}
        self.assertFalse(eligible({**pr, "labels": [{"name": "approved-new-template"}]}, NOW))
        self.assertFalse(eligible({**pr, "state": "closed"}, NOW))
        self.assertFalse(eligible({**pr, "base": {"ref": "v5"}}, NOW))


if __name__ == "__main__":
    unittest.main()
