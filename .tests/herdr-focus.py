import asyncio
import json
from pathlib import Path
import runpy
import tempfile
import unittest
from unittest.mock import AsyncMock, Mock, patch

notifier = runpy.run_path(str(Path(__file__).resolve().parents[1] / "bin/herdr-remote-notify"))


class FocusTest(unittest.IsolatedAsyncioTestCase):
    async def test_click_brings_running_gui_forward_and_targets_its_pane(self):
        show = notifier["show_view"]
        clients = [{"pid": 42, "idle_time": {"secs": 0, "nanos": 0}}]
        command = Mock(return_value=json.dumps(clients))
        with tempfile.TemporaryDirectory() as tmp, patch.dict(show.__globals__, QUEUE=Path(tmp), command=command), \
                patch("shutil.which", return_value="/bin/herdr"):
            await show({"target": "box", "workspace": "remote"}, "w1:p2")
            command.assert_any_call("/usr/bin/osascript", "-l", "JavaScript", str(notifier["HOME"] / "bin/herdr-activate-wezterm.js"), "42")
            self.assertNotIn("/usr/bin/open", [call.args[0] for call in command.call_args_list])
            request = json.loads((Path(tmp) / "42.json").read_text())
            self.assertEqual(request["agent_pane_id"], "w1:p2")

    async def test_focus_has_an_open_channel_before_click(self):
        accepted = asyncio.Queue()
        requests = asyncio.Queue()

        async def serve(reader, writer):
            await accepted.put(None)
            try:
                line = await reader.readline()
                if line:
                    request = json.loads(line)
                    await requests.put(request)
                    writer.write(b'{"result":{}}\n')
                    await writer.drain()
            finally:
                writer.close()
                await writer.wait_closed()

        with tempfile.TemporaryDirectory(dir="/tmp") as tmp:
            path = str(Path(tmp) / "api.sock")
            async with await asyncio.start_unix_server(serve, path):
                async with notifier["focus_channel"](path) as select:
                    await asyncio.wait_for(accepted.get(), 1)
                    await select("w1:p2")
                    request = requests.get_nowait()
                    self.assertEqual(request["method"], "agent.focus")
                    self.assertEqual(request["params"], {"target": "w1:p2"})
                    await asyncio.wait_for(accepted.get(), 1)

    async def test_click_endpoint_only_accepts_known_panes_and_verbs(self):
        from contextlib import asynccontextmanager

        select = AsyncMock()
        show = AsyncMock(return_value=None)

        @asynccontextmanager
        async def channel(_):
            yield select

        config = {"target": "test-box", "workspace": "test-workspace"}
        listener = notifier["click_listener"]
        with tempfile.TemporaryDirectory(dir="/tmp") as tmp, patch.dict(listener.__wrapped__.__globals__, {
                "QUEUE": Path(tmp), "focus_channel": channel, "show_view": show}):
            endpoint = notifier["click_socket"](config)
            async with listener(config, "", {"w1:p2"}):
                for line, reply in [(b"focus gone\n", b""), (b"focus w1:p2 extra\n", b""),
                                    (b"exec w1:p2\n", b""), (b"focus w1:p2\n", b"ok\n"),
                                    (b"select w1:p2\n", b"ok\n")]:
                    reader, writer = await asyncio.open_unix_connection(endpoint)
                    writer.write(line)
                    await writer.drain()
                    self.assertEqual(await asyncio.wait_for(reader.readline(), 1), reply)
                    writer.close()
                    await writer.wait_closed()
            self.assertFalse(endpoint.exists())
            show.assert_awaited_once_with(config, "w1:p2")
            self.assertEqual(select.await_count, 2)
            Path(tmp).chmod(0o755)
            with self.assertRaises(PermissionError):
                async with listener(config, "", {}):
                    self.fail("exposed a click endpoint in a shared directory")


if __name__ == "__main__":
    unittest.main()
