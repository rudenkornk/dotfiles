{ config, pkgs, ... }:

# CLI AI tools.

let
  skills = {
    architect = ./skills/architect;
    ast-grep = "${pkgs.custom.ast-grep-skill}/share/skills/ast-grep";
    ast-grep-outline = "${pkgs.custom.ast-grep-skill}/share/skills/ast-grep-outline";
    commit-message = ./skills/commit-message;
    complex-development = ./skills/complex-development;
    human-in-the-way = ./skills/human-in-the-way;
    playwright-cli = "${pkgs.custom.playwright-cli}/share/skills/playwright-cli";
    teacher = ./skills/teacher;
    writing-style = ./skills/writing-style;
  };
in
{
  home = {
    packages = with pkgs; [
      (locallib.with_secrets { pkg = aider-chat-full; })
      (locallib.with_secrets { pkg = amazon-q-cli; })
      (locallib.with_secrets { pkg = cursor-cli; })
      (locallib.with_secrets { pkg = github-copilot-cli; })
      (locallib.with_secrets { pkg = grok-cli; })
      (locallib.with_secrets { pkg = pi-coding-agent; })
      (locallib.with_secrets {
        pkg = unstable.claude-code;
        extraScript = # bash
          ''
            if [[ -s "$HOME/.claude/mcp-corp.json" ]]; then
              set -- --mcp-config ${./claude.mcp.json} "$HOME/.claude/mcp-corp.json" "$@"
            else
              set -- --mcp-config ${./claude.mcp.json} "$@"
            fi
          '';
      })
      (locallib.with_secrets { pkg = unstable.codex; })
      (locallib.with_secrets {
        pkg = nur.repos.charmbracelet.crush;
        binary = "crush";
      })
      (locallib.with_secrets { pkg = unstable.opencode; })
      (locallib.with_secrets { pkg = custom.omo; })
      (locallib.with_secrets { pkg = qwen-code; })

      mcp-nixos
      custom.playwright-cli
    ];
  };

  local = {
    merge-config.file = {
      "${config.home.homeDirectory}/.codex/config.toml" = {
        mode = "dict";
        source = ./codex.config.toml;
      };
    };

    home.file = {
      ".".source = ./configs;
      ".agents/skills/human-in-the-way" = {
        source = skills.human-in-the-way;
        recursive = false;
      };
    }
    # Claude Code and OpenCode read `~/.claude/skills`, Codex reads `~/.codex/skills`.
    // pkgs.lib.concatMapAttrs (name: source: {
      ".claude/skills/${name}".source = source;
      # Codex ignores symlinked `SKILL.md` files, but follows symlinked skill directories,
      # thus disabling `recursive` here.
      ".codex/skills/${name}" = {
        inherit source;
        recursive = false;
      };
    }) skills;
  };
}
