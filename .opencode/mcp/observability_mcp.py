#!/usr/bin/env python3
import os
import sys

# Ensure current directory is in sys.path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from common.rpc import MCPTransport
from loki.tool import LokiFeature
from prometheus.tool import PrometheusFeature

SERVICE = os.environ.get("MONITORING_SERVICE", "loki")
URL = os.environ.get("MONITORING_URL", "http://127.0.0.1:3100")
NAME = os.environ.get("MONITORING_TARGET", "pc")

if __name__ == "__main__":
    transport = MCPTransport(SERVICE, URL, NAME)
    if SERVICE == "loki":
        transport.register_handler(LokiFeature())
    elif SERVICE == "prometheus":
        transport.register_handler(PrometheusFeature())
    else:
        print(f"Unknown service: {SERVICE}", file=sys.stderr)
        sys.exit(1)
    
    transport.run()
