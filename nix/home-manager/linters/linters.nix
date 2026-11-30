{ pkgs, ... }:

# Formatters & linters.
{
  home.packages = with pkgs; [

    (lib.hiPrio gotools)
    actionlint
    ansible-lint
    beautysh
    black
    buf
    clang-tools
    cmake-lint
    cpplint
    eslint
    ghalint
    gitleaks
    gitlint
    gofumpt
    golangci-lint
    # TODO: use GHC 9.10 until https://github.com/NixOS/nixpkgs/issues/594855 is fixed.
    (haskell.lib.compose.justStaticExecutables haskell.packages.ghc910.hadolint)
    isort
    kdlfmt
    ktlint
    kube-linter
    markdown-toc
    markdownlint-cli2
    mypy
    nixfmt
    packer
    phpPackages.php-cs-fixer
    prettier
    pylint
    python3Packages.flake8
    python3Packages.pydocstyle
    rubocop
    rubyPackages.erb-formatter
    ruff
    shellcheck
    shfmt
    sqlfluff
    statix
    stylua
    ty
    typos
    typstyle
    vscode-extensions.dbaeumer.vscode-eslint
    yamlfmt
    yamllint

  ];
  local = {
    home.file = {
      ".".source = ./configs;
    };
  };

  programs.mypy = {
    enable = true;
    settings = {
      mypy = {
        strict = true;
      };
    };
  };
}
