# shellcheck shell=bash

if [[ $# -gt 1 || $# == 1 && $1 != --sync-keys ]]; then
  echo "Usage: fabro-setup [--sync-keys]" >&2
  exit 2
fi

bind=127.0.0.1:32276
if ! fabro server status --json | jq -e --arg bind "$bind" '.bind == $bind' >/dev/null; then
  echo "Expected a local Fabro server on $bind. Run 'fabro install' once or 'fabro server start' if installed." >&2
  exit 1
fi

set_secret() {
  fabro secret --server "http://$bind" set "$1" --value-stdin
}

: "${OPENROUTER_API_KEY:?}" "${DEEPSEEK_API_KEY:?}" "${BRAVE_SEARCH_API_KEY:?}"
token=$(<"${XDG_STATE_HOME:-$HOME/.local/state}/mcp-bridge/token")
: "${token:?Start mcp-bridge.service first}"
export NO_PROXY=127.0.0.1 no_proxy=127.0.0.1
for key in OPENROUTER_API_KEY DEEPSEEK_API_KEY BRAVE_SEARCH_API_KEY; do
  printf '%s' "${!key}" | set_secret "$key"
done
printf 'Bearer %s' "$token" | set_secret MCP_BRIDGE_AUTHORIZATION
