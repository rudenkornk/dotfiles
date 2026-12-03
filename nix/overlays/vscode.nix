_: final: prev: {
  vscode =
    (prev.vscode.override {
      # TODO: Remove this once VS Code works below 100% on Wayland without the flag.
      # Track the Electron upgrade at https://github.com/microsoft/vscode/issues/338363
      commandLineArgs = "--disable-features=WaylandFractionalScaleV1";
    }).overrideAttrs
      (oldAttrs: {
        # Copilot loads OpenSSL by soname at runtime.
        runtimeDependencies = oldAttrs.runtimeDependencies ++ [ (final.lib.getLib final.openssl) ];
      });
}
