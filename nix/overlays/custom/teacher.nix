final: _prev:

final.runCommand "teacher" { } ''
  mkdir -p "$out/share/skills"
  cp -r ${./scripts/teacher} "$out/share/skills/teacher"
''
