import unittest
from app.modules.government_sources.fetcher import FetchPolicy, validate_policy


class FetchPolicyTests(unittest.TestCase):
    def policy(self, **overrides):
        values = dict(
            endpoint_url="https://data.example.go.id/api",
            allowed_host="data.example.go.id",
            enabled=True,
            permission_status="approved",
        )
        values.update(overrides)
        return FetchPolicy(**values)

    def test_allows_explicitly_approved_https_endpoint(self):
        validate_policy(self.policy())

    def test_rejects_http(self):
        with self.assertRaises(ValueError):
            validate_policy(self.policy(endpoint_url="http://data.example.go.id/api"))

    def test_rejects_host_mismatch(self):
        with self.assertRaises(ValueError):
            validate_policy(self.policy(endpoint_url="https://evil.example/api"))

    def test_rejects_disabled_endpoint(self):
        with self.assertRaises(PermissionError):
            validate_policy(self.policy(enabled=False))

    def test_rejects_pending_permission(self):
        with self.assertRaises(PermissionError):
            validate_policy(self.policy(permission_status="pending"))

    def test_rejects_embedded_credentials(self):
        with self.assertRaises(ValueError):
            validate_policy(self.policy(endpoint_url="https://user:pass@data.example.go.id/api"))


if __name__ == "__main__":
    unittest.main()
