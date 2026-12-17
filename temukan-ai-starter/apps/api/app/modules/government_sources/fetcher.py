"""Safe, opt-in HTTP fetcher for explicitly approved public source endpoints.

This module deliberately does not crawl websites, follow redirects, bypass access
controls, solve CAPTCHAs, or access authenticated/personal recipient records.
"""
from __future__ import annotations

from dataclasses import dataclass
from urllib.parse import urlparse

import httpx


@dataclass(frozen=True)
class FetchPolicy:
    endpoint_url: str
    allowed_host: str
    enabled: bool
    permission_status: str
    max_response_bytes: int = 5_000_000
    allowed_content_types: tuple[str, ...] = (
        "text/html", "application/json", "application/xml", "text/xml",
    )
    timeout_seconds: float = 12.0


@dataclass(frozen=True)
class FetchResult:
    url: str
    status_code: int
    content_type: str
    body: bytes


def validate_policy(policy: FetchPolicy) -> None:
    parsed = urlparse(policy.endpoint_url)
    if parsed.scheme != "https":
        raise ValueError("Only HTTPS endpoints are allowed")
    if not parsed.hostname or parsed.hostname.lower() != policy.allowed_host.lower():
        raise ValueError("Endpoint host does not match the registered allowlist")
    if parsed.username or parsed.password:
        raise ValueError("Credentials in endpoint URLs are not allowed")
    if not policy.enabled:
        raise PermissionError("Endpoint is disabled")
    if policy.permission_status not in {"approved", "not_required"}:
        raise PermissionError("Endpoint access has not been approved")
    if not 1024 <= policy.max_response_bytes <= 50_000_000:
        raise ValueError("Configured response size is outside the safe range")


async def fetch_public_endpoint(policy: FetchPolicy) -> FetchResult:
    """Fetch one explicitly approved endpoint; caller is responsible for scheduling/rate limits."""
    validate_policy(policy)
    headers = {
        "User-Agent": "TEMUKAN-AI-SourceRegistry/0.1",
        "Accept": ", ".join(policy.allowed_content_types),
    }
    timeout = httpx.Timeout(policy.timeout_seconds, connect=5.0)
    async with httpx.AsyncClient(timeout=timeout, follow_redirects=False, headers=headers) as client:
        async with client.stream("GET", policy.endpoint_url) as response:
            if response.is_redirect:
                raise RuntimeError("Redirects are disabled; review and register the destination explicitly")
            response.raise_for_status()
            content_type = response.headers.get("content-type", "").split(";", 1)[0].strip().lower()
            if content_type not in policy.allowed_content_types:
                raise ValueError(f"Unexpected content type: {content_type or 'missing'}")
            declared_size = response.headers.get("content-length")
            if declared_size and int(declared_size) > policy.max_response_bytes:
                raise ValueError("Response exceeds configured size limit")
            chunks: list[bytes] = []
            total = 0
            async for chunk in response.aiter_bytes():
                total += len(chunk)
                if total > policy.max_response_bytes:
                    raise ValueError("Response exceeded configured size limit while streaming")
                chunks.append(chunk)
            return FetchResult(
                url=str(response.url), status_code=response.status_code,
                content_type=content_type, body=b"".join(chunks),
            )
