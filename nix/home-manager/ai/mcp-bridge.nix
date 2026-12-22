{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.mcp-bridge;
in
{
  options.local.mcp-bridge = {
    port = lib.mkOption {
      type = lib.types.port;
      default = 32277;
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.custom.mcp-bridge;
    };
  };

  config = {
    home.packages = [ cfg.package ];
    systemd.user.services.mcp-bridge = {
      Unit.Description = "Serve local MCP tools over authenticated loopback HTTP";
      Install.WantedBy = [ "default.target" ];
      Service = {
        ExecStart = "${lib.getExe cfg.package} --port ${toString cfg.port}";
        Restart = "on-failure";
      };
    };
  };
}
