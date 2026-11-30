_: final: prev: {
  noctalia = prev.noctalia.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      (final.locallib.patches + /noctalia-fingerprint-authorization-retry.patch)
      (final.locallib.patches + /noctalia-fingerprint-recovery.patch)
    ];
  });
}
