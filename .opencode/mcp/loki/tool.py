import urllib.request
import urllib.parse
import json
import time

class LokiFeature:
    def get_tool_definition(self, service, name):
        return {
            "name": f"query_loki_logs_{name}",
            "description": f"Query application and system logs from Loki on host '{name}' using LogQL. Use this tool when troubleshooting errors, checking service logs, or auditing system events.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "query": {
                        "type": "string",
                        "description": "LogQL query string. Examples:\n- {unit=\"home-assistant.service\"} |= \"error\"\n- {job=\"vector\"} | json | level=\"error\""
                    },
                    "limit": {
                        "type": "integer",
                        "description": "Maximum number of log lines to return (default: 50, max recommended: 200)."
                    },
                    "minutes": {
                        "type": "integer",
                        "description": "Time window in minutes to look back from now (default: 5 minutes. E.g., use 30 for the last half hour)."
                    }
                },
                "required": ["query"]
            }
        }

    def execute_tool(self, service, name, tool_name, arguments, url):
        if service != "loki" or f"query_loki_logs_{name}" not in tool_name:
            raise ValueError(f"Tool not found: {tool_name}")
        
        q = arguments.get("query", "")
        limit = arguments.get("limit", 50)
        minutes = arguments.get("minutes", 5)
        
        endpoint = f"{url.rstrip('/')}/loki/api/v1/query_range"
        end = int(time.time() * 1_000_000_000)
        start = end - (minutes * 60 * 1_000_000_000)
        params = {
            "query": q,
            "limit": str(limit),
            "start": str(start),
            "end": str(end)
        }
        url_str = f"{endpoint}?{urllib.parse.urlencode(params)}"
        req = urllib.request.Request(url_str, headers={"X-Loki-Response-Encoding-Flags": "categorize-labels"})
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
