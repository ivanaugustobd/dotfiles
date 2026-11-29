import importlib.machinery
import importlib.util
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

SCRIPT = Path(__file__).parents[1] / "general/.local/bin/url-router"
spec = importlib.util.spec_from_loader("url_router", importlib.machinery.SourceFileLoader("url_router", str(SCRIPT)))
router = importlib.util.module_from_spec(spec)
spec.loader.exec_module(router)


class RouterTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.state = Path(self.temp.name) / "root-state.json"
        self.state.write_text(json.dumps({"workspaces": {"T123": {"id": "T123", "domain": "acme"}}}))
        self.config = {"applications": {"slack": ["slack", "--ozone-platform=wayland"], "brave": ["brave-browser"]}, "slack": {"state_file": str(self.state)}, "fallback": {"name": "web", "application": "brave"}, "rules": [{"name": "slack", "handler": "slack"}]}

    def tearDown(self):
        self.temp.cleanup()

    def test_permalink_and_timestamp(self):
        result = router.route("https://acme.slack.com/archives/C456/p1234567890123456", self.config)
        self.assertEqual(result[1][-1], "slack://channel?team=T123&id=C456&message=1234567890.123456")

    def test_thread_app_link(self):
        result = router.route("https://app.slack.com/client/T123/C456/thread/C456-1234567890.123456", self.config)
        self.assertIn("message=1234567890.123456", result[1][-1])

    def test_slack_scheme_and_fallback_and_lookalike(self):
        self.assertEqual(router.route("slack://open", self.config)[0], "slack")
        self.assertEqual(router.route("https://acme.slack.com/help", self.config)[0], "web")
        self.assertEqual(router.route("https://acme.slack.com.evil.test/archives/C/p123456789012", self.config)[0], "web")
        self.assertEqual(router.route("https://example.com/a b", self.config)[1][-1], "https://example.com/a b")

    def test_missing_or_corrupt_state_falls_back(self):
        self.state.write_text("{")
        self.assertEqual(router.route("https://acme.slack.com/archives/C456/p123456789012", self.config)[0], "web")
        self.state.unlink()
        self.assertEqual(router.route("https://acme.slack.com/archives/C456/p123456789012", self.config)[0], "web")

    def test_config_home_expands_in_custom_state_paths(self):
        home = Path(self.temp.name)
        self.config["slack"]["state_file"] = "${XDG_CONFIG_HOME}/custom/slack.json"
        url = "https://acme.slack.com/archives/C456/p123456789012"
        for xdg_config_home in (None, "", str(home / "xdg")):
            with self.subTest(xdg_config_home=xdg_config_home):
                config_home = Path(xdg_config_home) if xdg_config_home else home / ".config"
                state_file = config_home / "custom/slack.json"
                state_file.parent.mkdir(parents=True, exist_ok=True)
                state_file.write_text(self.state.read_text())
                environment = {"HOME": str(home)}
                if xdg_config_home is not None:
                    environment["XDG_CONFIG_HOME"] = xdg_config_home
                with patch.dict(os.environ, environment, clear=True):
                    self.assertEqual(router.config_path(), config_home / "url-router/config.toml")
                    self.assertEqual(router.route(url, self.config)[0], "slack")


if __name__ == "__main__":
    unittest.main()
