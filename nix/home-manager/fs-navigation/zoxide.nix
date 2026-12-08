{ pkgs, lib, ... }:
let
  langmap = builtins.fromJSON (builtins.readFile ../../keyboard/langmap.json);
  translate = "${lib.getExe pkgs.gawk} -v english=${langmap.english} -v russian=${langmap.russian} -f ${./cyrillic-query.awk} --";
  readFunction =
    path:
    builtins.replaceStrings [ "@cyrillicQuery@" "@cyrillicKeys@" ] [ translate langmap.russian ] (
      builtins.readFile path
    );
in
{
  home.shellAliases."с" = "c";

  programs = {
    zoxide = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
    };
    fish = {
      functions = {
        __c_z = builtins.readFile ./fish/functions/__c_z.fish;
        c = {
          wraps = "z";
          body = readFunction ./fish/functions/c.fish;
        };
      };
    };
    zsh = {
      initContent = readFunction ./zsh/functions/c.zsh;
    };
    bash = {
      initExtra = readFunction ./bash/functions/c.sh;
    };
    nushell = {
      extraConfig = readFunction ./nushell/functions/c.nu;
    };
  };
}
