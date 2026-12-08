final: _prev:

let
  script = final.replaceVars ./scripts/tmux-russian-keymaps.py {
    langmap = "${../../keyboard/langmap.json}";
  };
in
final.writeShellApplication {
  name = "tmux-russian-keymaps";
  runtimeInputs = [
    final.python313
    final.tmux
  ];
  text = ''
    exec python3 ${script} "$@"
  '';
}
