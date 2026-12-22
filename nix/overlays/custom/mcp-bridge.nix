final: _prev:

let
  # Match mcp-nixos until FastMCP supports the MCP v2 SDK.
  python = final.python3.withPackages (ps: [
    (ps.overrideScope (self: _: { mcp = self.mcp_1; })).fastmcp
  ]);
in
final.writeShellApplication {
  name = "mcp-bridge";
  text = ''
    umask 077
    exec ${python}/bin/python3 -I ${./scripts/mcp-bridge.py} "$@"
  '';
}
