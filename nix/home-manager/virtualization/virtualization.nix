{ config, pkgs, ... }:

# Virtualization & containerization tools.
{
  home = {
    packages = with pkgs; [
      bubblewrap
      docker
      docker-compose
      podman
      qemu_full
      skopeo
      vagrant
    ];

    shellAliases = {
      d = "docker";
      p = "podman";
    };

    sessionVariables = {
      DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    };
  };

  local = {
    merge-config = {
      file = {
        # Allow docker to add creds to the file.
        "${config.xdg.configHome}/docker/config.json" = {
          mode = "dict";
          source = (pkgs.formats.json { }).generate "docker-config.json" { detachKeys = "ctrl-z"; };
        };
      };
    };
  };
}
