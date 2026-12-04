#!/usr/bin/env bash
set -euo pipefail

root=$(arc rev-parse --show-toplevel)
prefix=$(arc rev-parse --show-prefix)

# Delta expects Git's pager convention: repository-root cwd and the original directory in GIT_PREFIX.
cd "$root"
export GIT_PREFIX="$prefix"

# Delta expects quoted paths to end at the closing quote, without Arc's revision suffix.
sed -E '
  /^(\x1b\[[0-9;]*m)*arc diff [[:xdigit:]]{40} [[:xdigit:]]{40} ".*"(\x1b\[[0-9;]*m)*$/d
  /^diff --git /,/^(\+\+\+ |@@)/ {
    s/^(--- "a\/.*"|\+\+\+ "b\/.*") \([[:xdigit:]]{40}\)$/\1/
  }
' | delta "$@"
