"""Expose per-pod HTTP metrics for Prometheus."""

from django.http import HttpResponse
from prometheus_client import CONTENT_TYPE_LATEST, Counter, generate_latest

HTTP_REQUESTS = Counter(
    "django_http_requests",
    "Number of Django HTTP responses.",
    ["method", "status"],
)


def collect_http_metrics(get_response):
    def middleware(request):
        response = get_response(request)
        if request.path != "/metrics":
            HTTP_REQUESTS.labels(request.method, str(response.status_code)).inc()
        return response

    return middleware


def metrics(request):
    return HttpResponse(generate_latest(), content_type=CONTENT_TYPE_LATEST)
