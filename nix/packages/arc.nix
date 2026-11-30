{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
  corp,
}:

let
  info = corp.pkgs-info.arc;
in
stdenv.mkDerivation {
  pname = "arc";
  inherit (info) version;

  src = fetchurl {
    inherit (info) url;
    hash = info.hash_unencrypted;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  # The URL has no file extension, so `fetchurl` cannot detect the archive type on its own.
  # `src` is a plain gzip tarball with a single `arc` binary inside, no top-level directory to strip.
  unpackPhase = ''
    tar xzf $src
  '';

  installPhase = ''
    mkdir -p $out/libexec/arc-bin
    cp arc $out/libexec/.arc-wrapped
    ln -s /run/wrappers/bin/fusermount3 $out/libexec/arc-bin/fusermount
  '';

  postFixup = ''
    makeWrapper $out/libexec/.arc-wrapped $out/bin/arc \
      --prefix PATH : $out/libexec/arc-bin
  '';

  meta = {
    description = "Arc — Yandex Arcadia monorepo VCS client.";
    homepage = "https://habr.com/ru/companies/yandex/articles/482926/";
    # license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "arc";
  };
}
