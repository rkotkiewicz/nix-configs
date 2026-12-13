#!/usr/bin/env python3
import sys
import json
import os
import urllib.request
import urllib.parse
import urllib.error
import time

SERVICE = os.environ.get("MONITORING_SERVICE", "loki")
URL = os.environ.get("MONITORING_URL", "http://127.0.0.1:3100")
NAME = os.environ.get("MONITORING_TARGET", "pc")

def query_loki(query, limit=50):
    endpoint = f"{URL.rstrip('/')}/loki/api/v1/query_range"
    end = int(time.time() * 1_000_000_000)
    start = end - (600 * 1_000_000_000) # last 10 minutes by default
    params = {
        "query": query,
        "limit": str(limit),
        "start": str(start),
        "end": str(end)
    }
    url = f"{endpoint}?{urllib.parse.urlencode(params)}"
    req = urllib.request.Request(url, headers={"X-Loki-Response-Encoding-Flags": "categorize-labels"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode())
            results = []
            for stream_result in data.get("data", {}).get("result", []):
                stream = stream_result.get("stream", {})
                for val in stream_result.get("values", []):
                    ts, msg = val[0], val[1]
                    meta = val[2] if len(val) > 2 else {}
                    results.append({
                        "timestamp": ts,
                        "stream": stream,
                        "metadata": meta,
                        "message": msg
                    })
            return json.dumps(results, indent=2)
    except Exception as e:
        return json.dumps({"error": str(e)})

def query_prometheus(query):
    endpoint = f"{URL.rstrip('/')}/api/v1/query"
    params = {"query": query}
    url = f"{endpoint}?{urllib.parse.urlencode(params)}"
    req = urllib.request.Request(url)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode())
            return json.dumps(data.get("data", {}), indent=2)
    except Exception as e:
        return json.dumps({"error": str(e)})

def handle_request(req):
    method = req.get("method")
    msg_id = req.get("id")

    if method == "initialize":
        return {
            "jsonrpc": "2.0",
            "id": msg_id,
            "result": {
                "protocolVersion": "2024-11-05",
                "capabilities": {
                    "tools": {}
                },
                "serverInfo": {
                    "name": f"{SERVICE}-{NAME}",
                    "version": "1.0.0"
                }
            }
        }
    elif method == "notifications/initialized":
        return None
    elif method == "tools/list":
        if SERVICE == "loki":
            tool = {
                "name": f"query_loki_logs_{NAME}",
                "description": f"Query logs from Loki on host {NAME} using LogQL. Returns recent log entries matching the query.",
                "inputSchema": {
                    "type": "object",
                    "properties": {
                        "query": {
                            "type": "string",
                            "description": "LogQL query, e.g. {unit=\"home-assistant.service\"} |= \"error\""
                        },
                        "limit": {
                            "type": "integer",
                            "description": "Max number of log lines (default 50)"
                        }
                    },
                    "required": ["query"]
                }
            }
        else:
            tool = {
                "name": f"query_prometheus_metrics_{NAME}",
                "description": f"Query metrics from Prometheus on host {NAME} using PromQL.",
                "inputSchema": {
                    "type": "object",
                    "properties": {
                        "query": {
                            "type": "string",
                            "description": "PromQL query, e.g. node_memory_MemAvailable_bytes"
                        }
                    },
                    "required": ["query"]
                }
            }
        return {
            "jsonrpc": "2.0",
            "id": msg_id,
            "result": {
                "tools": [tool]
            }
        }
    elif method == "tools/call":
        params = req.get("params", {})
        name = params.get("name")
        arguments = params.get("arguments", {})
        
        if SERVICE == "loki" and f"query_loki_logs_{NAME}" in name:
            q = arguments.get("query", "")
            limit = arguments.get("limit", 50)
            res = query_loki(q, limit)
            return {
                "jsonrpc": "2.0",
                "id": msg_id,
                "result": {
                    "content": [{"type": "text", "text": res}]
                }
            }
        elif SERVICE == "prometheus" and f"query_prometheus_metrics_{NAME}" in name:
            q = arguments.get("query", "")
            res = query_prometheus(q)
            return {
                "jsonrpc": "2.0",
                "id": msg_id,
                "result": {
                    "content": [{"type": "text", "text": res}]
                }
            }
        else:
            return {
                "jsonrpc": "2.0",
                "id": msg_id,
                "error": {
                    "code": -32601,
                    "message": f"Tool not found: {name}"
                }
            }
    else:
        if msg_id is not None:
            return {
                "jsonrpc": "2.0",
                "id": msg_id,
                "error": {
                    "code": -32601,
                    "message": f"Method not found: {method}"
                }
            }
        return None

def main():
    while True:
        line = sys.stdin.readline()
        if not line:
            break
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
        except Exception:
            continue
        resp = handle_request(req)
        if resp is not None:
            sys.stdout.write(json.dumps(resp) + "\n")
            sys.stdout.flush()

if __name__ == "__main__":
    main()
