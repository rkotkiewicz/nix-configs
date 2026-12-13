import urllib.request
import urllib.parse
import json

class PrometheusFeature:
    def get_tool_definition(self, service, name):
        return {
            "name": f"query_prometheus_metrics_{name}",
            "description": f"Query metrics and time-series data from Prometheus on host '{name}' using PromQL. Use this tool to check resource utilization, health status, CPU, memory, or disk usage.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "query": {
                        "type": "string",
                        "description": "PromQL query string. Examples:\n- node_memory_MemAvailable_bytes\n- up{job=\"node\"}"
                    }
                },
                "required": ["query"]
            }
        }

    def execute_tool(self, service, name, tool_name, arguments, url):
        if service != "prometheus" or f"query_prometheus_metrics_{name}" not in tool_name:
            raise ValueError(f"Tool not found: {tool_name}")
        
        q = arguments.get("query", "")
        endpoint = f"{url.rstrip('/')}/api/v1/query"
        params = {"query": q}
        url_str = f"{endpoint}?{urllib.parse.urlencode(params)}"
        req = urllib.request.Request(url_str)
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                data = json.loads(resp.read().decode())
                return json.dumps(data.get("data", {}), indent=2)
        except Exception as e:
            return json.dumps({"error": str(e)})
