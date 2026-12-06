"""Exercise the launcher in a terminal with fake credentials and no network/server."""
import os
from pathlib import Path
import pty
import subprocess
import tempfile
import unittest


class LauncherTest(unittest.TestCase):
    def test_startup_preserves_literal_budget_and_enabled_model(self):
        launcher = Path(__file__).resolve().parents[1] / "start-openai"
        with tempfile.TemporaryDirectory() as directory:
            for name, body in {
                "lsof": "#!/bin/sh\nexit 1\n",
                "mix": '#!/bin/sh\nprintf "%s\\n" "$AI_PROVIDER:$LLM_MODEL:$*"\n',
            }.items():
                mock = Path(directory) / name
                mock.write_text(body)
                mock.chmod(0o700)
            env = dict(os.environ, PATH=directory + os.pathsep + os.environ["PATH"],
                       OPENAI_API_KEY="synthetic-test-only")
            master, slave = pty.openpty()
            try:
                result = subprocess.run([str(launcher)], stdin=slave,
                                        capture_output=True, text=True, env=env, timeout=10)
            finally:
                os.close(master)
                os.close(slave)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("$5 total reserved allowance", result.stdout)
            self.assertIn("openai:gpt-5.4-mini:phx.server", result.stdout)
            self.assertNotIn(env["OPENAI_API_KEY"], result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
