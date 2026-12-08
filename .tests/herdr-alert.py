import json
from io import StringIO
from pathlib import Path
import runpy
import unittest
from unittest.mock import patch

alert = runpy.run_path(str(Path(__file__).resolve().parents[1] / "bin/herdr-alert"))["main"]


class RemoteBannerTest(unittest.TestCase):
    def test_remote_context_stays_out_of_notification_center(self):
        args = ["herdr-alert", "--remote", "--group", "group",
                "--execute", "callback"]
        event = {"pane_id": "w1:p1", "agent_status": "blocked", "title": "private-task"}
        with patch("sys.argv", args), patch("sys.stdin", StringIO(json.dumps({"workspace": "private-workspace", "data": event}))), \
                patch.dict(alert.__globals__, herdr_get=lambda *_: {}, artwork=lambda *_: Path("/unused")), \
                patch("subprocess.run") as run:
            alert()
        rendered = str(run.call_args.args[0])
        self.assertNotIn("private-workspace", rendered)
        self.assertNotIn("private-task", rendered)


if __name__ == "__main__":
    unittest.main()
