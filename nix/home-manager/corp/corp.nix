{
  user,
  lib,
  config,
  pkgs,
  ...
}:

{
  home = lib.optionalAttrs (user.userkind == "corp") {
    packages = with pkgs; [
      corp.arc-delta
      yandex-cloud
      corp.ldaps
      corp.openconnect-run
      corp.openvpn-run
    ];
    shellAliases = {
      a = "arc";
    };

    sessionVariables = {
      CERT_PATH = "${pkgs.corp.cacert}/etc/ssl/certs/ca-bundle.crt";
      CURL_CA_BUNDLE = "${pkgs.corp.cacert}/etc/ssl/certs/ca-bundle.crt";
      SSL_CERT_FILE = "${pkgs.corp.cacert}/etc/ssl/certs/ca-bundle.crt";
      NODE_EXTRA_CA_CERTS = "${pkgs.corp.ca-bundle}";
    };

    file.".omo/agent/mcp.json".enable = false;
  };

  xdg = lib.optionalAttrs (user.userkind == "corp") {
    configFile = {
      # `local.merge-config` owns the corp target instead of the default Home Manager symlink.
      "opencode/opencode.jsonc".enable = false;
      "mcp-bridge/servers.toml".enable = false;
    };
  };

  programs = lib.optionalAttrs (user.userkind == "corp") {
    firefox.policies.Certificates.Install = [
      "${pkgs.locallib.secrets}/corp/YandexInternalRootCA.crt"
      "${pkgs.locallib.secrets}/corp/YCKZInternalRootCA.crt"
    ];
    bash = {
      initExtra = ''
        source "$(${lib.getExe pkgs.custom.sops-cached} ${pkgs.locallib.secrets + /corp/env.sh.sops})"
        source "$(${lib.getExe pkgs.custom.sops-cached} ${pkgs.locallib.secrets + /corp/tokens.sh.sops})"
        ${builtins.readFile ./bash/functions/g.sh}
      '';
    };
    nushell = {
      shellAliases.g = lib.mkForce "corp-g";
      extraConfig =
        lib.replaceStrings
          [ "@bash@" "@sops_cached@" "@corp_env@" "@corp_tokens@" "@env@" ]
          [
            (lib.getExe pkgs.bash)
            (lib.getExe pkgs.custom.sops-cached)
            "${pkgs.locallib.secrets + /corp/env.sh.sops}"
            "${pkgs.locallib.secrets + /corp/tokens.sh.sops}"
            "${pkgs.coreutils}/bin/env"
          ]
          (builtins.readFile ./nushell/init.nu);
    };
    zsh.initContent = lib.mkMerge [
      # zsh
      ''
        source "$(${lib.getExe pkgs.custom.sops-cached} ${pkgs.locallib.secrets + /corp/env.sh.sops})"
        source "$(${pkgs.lib.getExe pkgs.custom.sops-cached} ${
          pkgs.locallib.secrets + /corp/tokens.sh.sops
        })"
      ''
      (lib.mkOrder 1150 (builtins.readFile ./zsh/functions/g.zsh))
    ];
    fish = {
      functions.g = {
        wraps = "git";
        body = builtins.readFile ./fish/functions/g.fish;
      };
      interactiveShellInit =
        # fish
        ''
          source ${config.xdg.configHome}/fish/functions/g.fish

          source "$(${lib.getExe pkgs.custom.sops-cached} ${pkgs.locallib.secrets + /corp/env.sh.sops})"
          source "$(${pkgs.lib.getExe pkgs.custom.sops-cached} ${
            pkgs.locallib.secrets + /corp/tokens.sh.sops
          })"
        '';
    };
  };

  systemd.user.services = lib.optionalAttrs (user.userkind == "corp") {
    mcp-bridge = {
      Unit.PartOf = [ "merge-mcp-bridge.service" ];
      Service.Environment = [
        "YA_USER=${config.home.sessionVariables.YA_USER}"
        "SSL_CERT_FILE=${config.home.sessionVariables.SSL_CERT_FILE}"
      ];
    };

    ssh-agent-corp-keys =
      let
        skottyConfig = pkgs.locallib.secrets + /corp/skotty.yaml.sops;
        corp_askpass = pkgs.writeShellApplication {
          name = "corp-yubikey-askpass";
          runtimeInputs = [
            pkgs.custom.sops-cached
            pkgs.yq-go
          ];
          text = lib.replaceStrings [ "@skotty_config@" ] [ "${skottyConfig}" ] (
            builtins.readFile ./scripts/ssh_askpass.sh
          );
        };
        client = pkgs.writeShellApplication {
          name = "ssh-client-corp";
          runtimeInputs = [
            corp_askpass
            pkgs.openssh
            pkgs.custom.sops-cached
            pkgs.yq-go
            pkgs.yubikey-manager
          ];
          text =
            lib.replaceStrings
              [ "@skotty_config@" "@pkcs11_provider@" ]
              [ "${skottyConfig}" "${pkgs.yubico-piv-tool}/lib/libykcs11.so" ]
              (builtins.readFile ./scripts/ssh_client.sh);
        };
      in
      {
        Unit = {
          Description = "Load SSH YubiKey keys into the OpenSSH agent";
          Requires = [ "ssh-agent-keys.service" ];
          After = [ "ssh-agent-keys.service" ];
        };
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          Restart = "no";
          ExecStart = lib.getExe client;
        };
      };

    skotty =
      let
        skotty = "${config.home.homeDirectory}/.nix-profile/bin/skotty";
      in
      {
        Unit = {
          Wants = [
            "dbus.socket"
            "merge-skotty-config.service"
          ];
          After = [ "dbus.socket" ];
          ConditionFileIsExecutable = skotty;
        };
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "simple";
          # Do not restart on ordinary errors, which can include a rejected token PIN.
          Restart = "on-abnormal";
          RestartSec = 1;
          ExecStart = "${skotty} start";
        };
      };
  };

  local = lib.optionalAttrs (user.userkind == "corp") {
    reverse-proxy.routes.chatgpt.port = lib.mkForce 32280;

    mcp-bridge = {
      port = 32278;
      package = pkgs.locallib.with_proxy {
        pkg = pkgs.custom.mcp-bridge;
        extraSecrets = [
          (pkgs.locallib.secrets + /corp/env.sh.sops)
          (pkgs.locallib.secrets + /corp/tokens.sh.sops)
        ];
      };
    };

    home.file = {
      ".".source = ./configs;
      ".itsme/allCAs.pem".source = pkgs.corp.ca-bundle;
    };

    merge-config.file = {
      "${config.xdg.configHome}/opencode/opencode.jsonc" = {
        mode = "dict";
        source = [
          ../ai/configs/.config/opencode/opencode.jsonc
          (pkgs.locallib.secrets + /corp/opencode.jsonc.sops)
        ];
        clearTarget = true;
        readOnlyTarget = true;
      };

      "${config.home.homeDirectory}/.codex/config.toml".source = lib.mkForce [
        ../ai/codex.config.toml
        (pkgs.locallib.secrets + /corp/codex.config.toml.sops)
      ];

      "${config.xdg.configHome}/mcp-bridge/servers.toml" = {
        mode = "dict";
        source = [
          ../ai/configs/.config/mcp-bridge/servers.toml
          (pkgs.locallib.secrets + /corp/codex.config.toml.sops)
        ];
        clearTarget = true;
        readOnlyTarget = true;
        service-name = "merge-mcp-bridge";
        before = [ "mcp-bridge.service" ];
        requiredBy = [ "mcp-bridge.service" ];
      };

      "${config.home.homeDirectory}/.skotty/config.yaml" = {
        # After reinstall, run `skotty renew --fetch-only && skotty renew` to restore runtime state.
        mode = "dict";
        source = pkgs.locallib.secrets + /corp/skotty.yaml.sops;
        service-name = "merge-skotty-config";
        before = [ "skotty.service" ];
      };
    };

    secrets.file =
      let
        home = config.home.homeDirectory;
      in
      {
        "${config.xdg.configHome}/git/corp.ini".source = pkgs.locallib.secrets + /corp/git-corp.ini.sops;
        "${config.xdg.configHome}/git/credentials".source =
          pkgs.locallib.secrets + /corp/git-credentials.sops;

        "${home}/.ssh/corp/config".source = pkgs.locallib.secrets + /corp/ssh_config.sops;
        "${home}/.ssh/corp/known_hosts".source = pkgs.locallib.secrets + /corp/ssh_known_hosts.sops;

        "${home}/.ssh/corp/yubikey.pub" = {
          source = pkgs.locallib.secrets + /corp/yubikey.pub.sops;
          service-name = "decrypt-corp-ssh";
          before = [ "ssh-agent-corp-keys.service" ];
          requiredBy = [ "ssh-agent-corp-keys.service" ];
        };
        "${home}/.ssh/corp/yubikey-cert.pub" = {
          source = pkgs.locallib.secrets + /corp/yubikey-cert.pub.sops;
          service-name = "decrypt-corp-ssh";
          before = [ "ssh-agent-corp-keys.service" ];
          requiredBy = [ "ssh-agent-corp-keys.service" ];
        };

        "${config.xdg.dataHome}/atuin/key".source = lib.mkForce (
          pkgs.locallib.secrets + /corp/atuin_key.sops
        );
        "${home}/.atuin/data/key".source = lib.mkForce (pkgs.locallib.secrets + /corp/atuin_key.sops);

        "${home}/.mcp/token".source = pkgs.locallib.secrets + /corp/mcp_token.sops;

        "${home}/.claude/mcp-corp.json".source = pkgs.locallib.secrets + /corp/claude.mcp.json.sops;

        "${home}/.omo/agent/mcp.json".source = pkgs.locallib.secrets + /corp/omo.mcp.json.sops;

        "${config.xdg.configHome}/ycp/config.yaml".source =
          pkgs.locallib.secrets + /corp/ycp.config.yaml.sops;
        "${config.xdg.configHome}/yandex-cloud/config.yaml".source =
          pkgs.locallib.secrets + /corp/yc.config.yaml.sops;

        "${home}/.itsme/config.yaml".source = pkgs.locallib.secrets + /corp/config.yaml.sops;
        "${home}/.itsme/initial_ovpn.conf".source = pkgs.locallib.secrets + /corp/initial_ovpn.conf.sops;
        "${home}/.itsme/openvpn.conf".source = pkgs.locallib.secrets + /corp/openvpn.conf.sops;
        "${home}/.itsme/pins.txt".source = pkgs.locallib.secrets + /corp/pins.txt.sops;
        "${home}/.itsme/rudenkornk.pem".source = pkgs.locallib.secrets + /corp/rudenkornk.pem.sops;
        "${home}/.itsme/tls.key".source = pkgs.locallib.secrets + /corp/tls.key.sops;
      };
  };
}
