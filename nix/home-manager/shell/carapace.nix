_: {
  programs.carapace = {
    enable = true;
    environment.CARAPACE_MATCH = true;
    enableBashIntegration = true;
    enableFishIntegration = false;
    enableNushellIntegration = true;
    enableZshIntegration = true;
  };
}
