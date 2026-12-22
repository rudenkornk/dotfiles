{
  config,
  pkgs,
  user,
  ...
}:

{
  home = {
    packages = with pkgs; [
      delta
      gh
      git
      git-lfs
    ];
    shellAliases = {
      g = "git";
    };
  };

  local = {
    home.file = {
      ".".source = ./configs;
    };

    secrets.file = {
      "${config.xdg.configHome}/gh/hosts.yml".source = pkgs.locallib.secrets + /gh-hosts.yml.sops;
    };
  };

  xdg = {
    configFile = {
      "git/user.ini".text = # ini
        ''
          [user]
            name = "${user.name}"
            email = "${user.email}"
        '';
    };
  };
}
