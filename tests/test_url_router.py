import importlib.machinery
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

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


if __name__ == "__main__":
    unittest.main()
