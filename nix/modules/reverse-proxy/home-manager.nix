{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.local.reverse-proxy) routes;
  caddy = pkgs.locallib.with_proxy { pkg = pkgs.caddy; };
  caddyfile = pkgs.writeText "Caddyfile" ''
    {
      admin off
      persist_config off
    }

    ${lib.concatMapStringsSep "\n" (route: ''
      http://127.0.0.1:${toString route.port} {
        bind 127.0.0.1
        reverse_proxy ${route.upstream}
      }
    '') (lib.attrValues routes)}
  '';
in
{
  options.local.reverse-proxy.routes = lib.mkOption {
    default = { };
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          port = lib.mkOption { type = lib.types.port; };
          upstream = lib.mkOption { type = lib.types.strMatching "https?://[^/[:space:]]+"; };
        };
      }
    );
  };

  config = lib.mkIf (routes != { }) {
    systemd.user.services.reverse-proxy = {
      Unit.Description = "Forward loopback HTTP requests through the user proxy";
      Install.WantedBy = [ "default.target" ];
      Service = {
        ExecStart = "${lib.getExe caddy} run --adapter caddyfile --config ${caddyfile}";
        Restart = "on-failure";
      };
    };
  };
}
