import time
from collections.abc import Awaitable, Callable

from fastapi import Request, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from starlette.routing import Match

REQUESTS = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "path", "status"],
)

LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request duration in seconds",
    ["method", "path"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0),
)

# Probes and scrapes run constantly; counting them would drown real traffic
EXCLUDED_PATHS = {"/metrics", "/healthz", "/readyz"}


def route_template(request: Request) -> str:
    """Return the route pattern (/api/tasks/{task_id}), not the raw URL (/api/tasks/42)."""
    for route in request.app.routes:
        match, _ = route.matches(request.scope)
        if match == Match.FULL:
            return route.path
    return "unmatched"


async def metrics_middleware(
    request: Request, call_next: Callable[[Request], Awaitable[Response]]
) -> Response:
    start = time.perf_counter()
    status = 500  # if the handler crashes, count it as a server error
    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        path = route_template(request)
        if path not in EXCLUDED_PATHS:
            REQUESTS.labels(request.method, path, str(status)).inc()
            LATENCY.labels(request.method, path).observe(time.perf_counter() - start)


def metrics_endpoint() -> Response:
    """Serve all metrics in Prometheus text format."""
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
