# ruff: noqa: INP001

import argparse
import os
import secrets
import tomllib
from collections.abc import Sequence
from copy import deepcopy
from pathlib import Path

from fastmcp import FastMCP
from fastmcp.client.transports import StdioTransport
from fastmcp.server import create_proxy
from fastmcp.server.auth.providers.jwt import StaticTokenVerifier
from fastmcp.server.transforms import Transform
from fastmcp.tools import Tool

CONFIG_HOME = Path(os.getenv("XDG_CONFIG_HOME", Path.home() / ".config"))
STATE_HOME = Path(os.getenv("XDG_STATE_HOME", Path.home() / ".local/state"))
NETWORK_ENV = ("SSL_CERT_FILE", "CURL_CA_BUNDLE", "HTTPS_PROXY", "HTTP_PROXY", "NO_PROXY", "ALL_PROXY")

# Codex rejects lookaround in any tool schema, even when the request never calls that tool.
DURATION = r"^P(?!$)(?:\d+Y|)(?:\d+M|)(?:\d+W|)(?:\d+D|)(?:T(?!$)(?:\d+H|)(?:\d+M|)(?:\d+(?:[.,]\d+|)S|)|)$"
DATE = r"(?:\d+Y)?(?:\d+M)?(?:\d+W)?(?:\d+D)?"
DATE_ONLY = r"(?:\d+Y(?:\d+M)?(?:\d+W)?(?:\d+D)?|\d+M(?:\d+W)?(?:\d+D)?|\d+W(?:\d+D)?|\d+D)"
SECONDS = r"\d+(?:[.,]\d+)?S"
TIME = rf"(?:\d+H(?:\d+M)?(?:{SECONDS})?|\d+M(?:{SECONDS})?|{SECONDS})"


class DurationSchema(Transform):
    async def list_tools(self, tools: Sequence[Tool]) -> Sequence[Tool]:
        result = list(tools)
        for index, tool in enumerate(tools):
            duration = tool.parameters.get("properties", {}).get("duration")
            if isinstance(duration, dict) and duration.get("pattern") == DURATION:
                parameters = deepcopy(tool.parameters)
                parameters["properties"]["duration"]["pattern"] = rf"^P(?:{DATE_ONLY}|{DATE}T{TIME})$"
                result[index] = tool.model_copy(update={"parameters": parameters})
        return result


def bridge_auth() -> StaticTokenVerifier:
    path = STATE_HOME / "mcp-bridge/token"
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("x") as f:
            f.write(secrets.token_urlsafe(32))
    token = path.read_text().strip()
    if not token:
        msg = f"Empty token in {path}"
        raise ValueError(msg)
    return StaticTokenVerifier(tokens={token: {"client_id": "local"}})


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, help="Serve authenticated HTTP on loopback instead of stdio.")
    args = parser.parse_args()
    with (CONFIG_HOME / "mcp-bridge/servers.toml").open("rb") as f:
        servers = tomllib.load(f)["mcp_servers"]

    bridge = FastMCP("MCP Bridge", auth=bridge_auth() if args.port else None)
    network = {key: value for key, value in os.environ.items() if key.upper() in NETWORK_ENV}
    for name, server in servers.items():
        env = {key: os.environ[key] for key in server.get("env_vars", []) if key in os.environ}
        transport = StdioTransport(server["command"], server.get("args", []), env=network | env)
        bridge.mount(create_proxy(transport), namespace=name)

    bridge.add_transform(DurationSchema())
    if args.port:
        bridge.run(transport="http", host="127.0.0.1", port=args.port, stateless_http=True)
    else:
        bridge.run(transport="stdio")


if __name__ == "__main__":
    main()
