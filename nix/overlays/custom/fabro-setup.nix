final: _prev:

# Fabro's server reads provider keys only from its vault, and the interactive installer ignores environment keys.
# Run fabro-setup after fabro install and again after key rotation.
# Review this workaround on every Fabro upgrade and remove it once Fabro supports declarative credentials.
final.writeShellApplication {
  name = "fabro-setup";
  runtimeInputs = [
    final.custom.fabro
    final.jq
  ];
  text = builtins.readFile ./scripts/fabro-setup.sh;
}
