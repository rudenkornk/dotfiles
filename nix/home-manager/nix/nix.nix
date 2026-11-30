{ pkgs, ... }:

# Nix-related tools.
{
  home = {
    packages = with pkgs; [
      cachix
      dconf2nix
      home-manager
      nix-diff
      nix-index
      nix-melt
      nix-output-monitor
      nix-top
      nix-tree
      nixos-facter
    ];

    sessionVariables = {
      NH_SHOW_ACTIVATION_LOGS = "true";
    };
  };

  programs = {
    nh = {
      enable = true;
    };

    nix-search-tv = {
      enable = true;
      settings = {
        indexes = [
          "home-manager"
          "nixos"
          "nixpkgs"
          "noogle"
          "nur"
        ];
        experimental.render_docs_indexes = {
          "home-manager-26.11" = "https://home-manager.dev/manual/26.11/options.xhtml";
          "nixos-26.11" =
            "https://hydra.nixos.org/job/nixos/release-26.11/nixos.manual.x86_64-linux/latest/download-by-type/doc/manual/options.html";
        };
      };
    };
  };
}
