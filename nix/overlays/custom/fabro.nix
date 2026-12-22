final: _:

final.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fabro";
  # On each update, review both defaults in fabro.settings.toml against Fabro's ChatGPT subscription catalog.
  # Prefer the latest verified same-tier OpenAI successor on openai-codex, or keep the current model.
  # Review fabro-setup too, and replace it with declarative credentials once Fabro supports them.
  version = "0.451.0-nightly.1";

  src = final.fetchurl {
    url = "https://github.com/fabro-sh/fabro/releases/download/v${finalAttrs.version}/fabro-x86_64-unknown-linux-musl.tar.gz";
    hash = "sha256-nk+vZ+kZZe7NLaj2A3p8Uu0Y/qyC4CbG8n9oF54AB+Y=";
  };

  dontConfigure = true;
  dontBuild = true;
  nativeBuildInputs = [ final.makeWrapper ];

  # The host sandbox's process monitor hardcodes three paths missing on NixOS.
  # Remove the Bubblewrap wrapper when Fabro ships a fix for https://github.com/fabro-sh/fabro/issues/1169
  installPhase = ''
    runHook preInstall
    install -Dm755 fabro "$out/libexec/fabro"
    makeWrapper ${final.bubblewrap}/bin/bwrap "$out/bin/fabro" \
      --add-flags "--dev-bind / /" \
      --add-flags "--tmpfs /bin" \
      --add-flags "--ro-bind /bin/sh /bin/sh" \
      --add-flags "--ro-bind ${final.uutils-coreutils-noprefix}/bin/mv /bin/mv" \
      --add-flags "--ro-bind ${final.uutils-coreutils-noprefix}/bin/sleep /bin/sleep" \
      --add-flags "--tmpfs /usr/bin" \
      --add-flags "--ro-bind /usr/bin/env /usr/bin/env" \
      --add-flags "--ro-bind ${final.uutils-procps}/bin/pgrep /usr/bin/pgrep" \
      --add-flags "-- $out/libexec/fabro"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/libexec/fabro" --version
    runHook postInstallCheck
  '';

  meta = {
    description = "Graph-based workflow engine for AI coding agents";
    homepage = "https://fabro.sh";
    license = final.lib.licenses.mit;
    sourceProvenance = [ final.lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "fabro";
  };
})
