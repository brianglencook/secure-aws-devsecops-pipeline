"""Small status API used to demonstrate a secured container build.

The app is intentionally simple: the point of this repository is the
pipeline and infrastructure around it, not the application itself.
"""

import os
import platform
from datetime import datetime, timezone

from flask import Flask, jsonify

app = Flask(__name__)

APP_VERSION = os.environ.get("APP_VERSION", "dev")


@app.after_request
def add_security_headers(response):
    """Apply baseline HTTP security headers to every response."""
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Content-Security-Policy"] = "default-src 'none'; frame-ancestors 'none'"
    response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
    response.headers["Cache-Control"] = "no-store"
    return response


@app.get("/health")
def health():
    """Liveness probe used by the container HEALTHCHECK."""
    return jsonify(status="ok")


@app.get("/api/status")
def status():
    """Return non-sensitive build and runtime information."""
    return jsonify(
        service="secure-pipeline-demo",
        version=APP_VERSION,
        python=platform.python_version(),
        time=datetime.now(timezone.utc).isoformat(),
    )


if __name__ == "__main__":
    # Local development only. In the container, gunicorn serves the app.
    app.run(host="127.0.0.1", port=8080, debug=False)

import subprocess

def run(cmd):
    return subprocess.run(cmd, shell=True)  # shell injection risk
