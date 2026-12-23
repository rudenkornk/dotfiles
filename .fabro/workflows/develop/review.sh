#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "$*" >&2
  exit 1
}

clean() {
  local changes
  changes=$(git status --porcelain)
  [[ -z $changes ]] || fail "Uncommitted changes in the run workspace: $changes"
}

case $1 in
start)
  [[ $2 =~ ^[a-z0-9][a-z0-9-]*$ ]] || fail "Expected a lowercase task slug."
  [[ ! -e doc/specs/$2.md ]] || fail "Spec already exists: doc/specs/$2.md"
  [[ $3 = /* && ! $3 -ef . ]] || fail "Expected the absolute path of the source checkout."
  [[ $(git -C "$3" rev-parse HEAD) = "$(git rev-parse HEAD)" ]] || fail "Source HEAD differs from the run."
  if git -C "$3" show-ref --verify --quiet "refs/heads/fabro/$2"; then
    fail "Result branch already exists: fabro/$2"
  fi
  git update-ref refs/fabro/base HEAD
  mkdir -p .git/fabro __artifacts/fabro
  printf '%s\n' '/__artifacts/fabro/' '/.fabro/workflows/develop/__pycache__/' >>.git/info/exclude
  echo "doc/specs/$2.md" >.git/fabro/spec
  echo '{}' >.git/fabro/handoff.json
  ;;
approve)
  clean
  spec=doc/specs/$2.md
  mkdir -p doc/specs
  cat >.git/fabro/proposal
  echo '{}' >.git/fabro/handoff.json
  budget=$(sed -n '/^# /q; /^Node budget: /p' .git/fabro/proposal | tail -1)
  if [[ ! $budget =~ ^Node\ budget:\ ([1-9][0-9]*)-([1-9][0-9]*)$ ]] || ((BASH_REMATCH[1] > BASH_REMATCH[2])); then
    echo '{"validation":"Expected Node budget: MIN-MAX before the spec."}' >.git/fabro/handoff.json
    echo '{"preferred_next_label":"Revise"}'
    exit 0
  fi
  echo "[${BASH_REMATCH[1]}, ${BASH_REMATCH[2]}]" >.git/fabro/budget
  sed -n '/^# /q; s/^Checks: //p' .git/fabro/proposal >.git/fabro/checks.json
  sed -n '/^# /,$p' .git/fabro/proposal >"$spec"
  [[ -s $spec ]] || fail "The approved response contains no spec heading."
  git add -- "$spec"
  head=$(git rev-parse HEAD)
  candidate=$head
  if ! git diff --cached --quiet; then
    candidate=$(git commit-tree "$(git write-tree)" -p HEAD -m "docs(specs): agree on $2")
  fi
  if ! python3 .fabro/workflows/develop/gate.py spec "$candidate" 2>.git/fabro/validation.log; then
    git restore --staged --worktree -- "$spec"
    echo '{"validation":"Check the Checks line and .git/fabro/validation.log."}' >.git/fabro/handoff.json
    echo '{"preferred_next_label":"Revise"}'
    exit 0
  fi
  if [[ $candidate != "$head" ]]; then
    git commit -qm "docs(specs): agree on $2" -- "$spec"
    git rev-parse "HEAD:$spec" >>.git/fabro/approvals
  fi
  git update-ref refs/fabro/approved HEAD
  rm -f .git/fabro/{spec.reply,design.reply,findings,stage,discussion}
  echo '{"preferred_next_label":"Plan","context_updates":{"validation":"","review_feedback":"","developer_request":"","counterargument":"","architect_guidance":""}}'
  ;;
deliver)
  python3 .fabro/workflows/develop/gate.py verify
  head=$(git rev-parse HEAD)
  git -C "$3" fetch --no-tags --no-write-fetch-head "$PWD" "$head"
  git -C "$3" branch "fabro/$2" "$head"
  echo "fabro/$2: $head"
  ;;
*) fail "Unknown review step: $1" ;;
esac
