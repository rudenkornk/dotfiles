{ config, pkgs, ... }:

{
  programs.atuin = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableNushellIntegration = true;
    enableZshIntegration = true;
    flags = [
      "--disable-up-arrow" # Annoying behaviour, especially with invert=true.
    ];
  };

  local = {
    secrets.file = {
      "${config.xdg.dataHome}/atuin/key".source = pkgs.locallib.secrets + /atuin_key.sops;
      "${config.home.homeDirectory}/.atuin/data/key".source = pkgs.locallib.secrets + /atuin_key.sops;
    };
  };
}
