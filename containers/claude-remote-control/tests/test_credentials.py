import pathlib
import subprocess
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]


class CredentialTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        directory = pathlib.Path(self.directory.name)
        self.token = directory / "token"
        self.helper = directory / "helper"
        self.gh = directory / "gh"
        fake_gh = directory / "fake-gh"
        fake_gh.write_text('#!/bin/sh\nprintf "%s %s\\n" "$GH_TOKEN" "$*"\n')
        fake_gh.chmod(0o755)
        self.helper.write_text(
            (ROOT / "github-credential")
            .read_text()
            .replace("/var/run/github/token", str(self.token))
        )
        self.gh.write_text(
            (ROOT / "gh")
            .read_text()
            .replace("/var/run/github/token", str(self.token))
            .replace("/usr/bin/gh", str(fake_gh))
        )
        self.helper.chmod(0o755)
        self.gh.chmod(0o755)

    def run_script(self, script, *args, input=None):
        return subprocess.run(
            [str(script), *args], input=input, text=True, capture_output=True, check=True
        ).stdout

    def test_scoped_helper_and_rotating_token(self):
        self.token.write_text("first-token")
        query = "protocol=https\nhost=github.com\n\n"
        self.assertEqual(
            self.run_script(self.helper, "get", input=query),
            "username=x-access-token\npassword=first-token\n",
        )
        self.assertEqual(
            self.run_script(
                self.helper, "get", input="protocol=https\nhost=example.com\n\n"
            ),
            "",
        )
        self.assertEqual(self.run_script(self.helper, "store", input=query), "")
        self.assertEqual(self.run_script(self.gh, "api", "user"), "first-token api user\n")
        self.token.write_text("rotated-token")
        self.assertIn("password=rotated-token", self.run_script(self.helper, "get", input=query))
        self.assertEqual(self.run_script(self.gh, "api", "user"), "rotated-token api user\n")


if __name__ == "__main__":
    unittest.main()
