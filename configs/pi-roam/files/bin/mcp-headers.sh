#!/bin/sh
# --header-command for mcp-remote, Pi Roam's stdio bridge to bearer MCP servers
# (github, huggingface): prints "Authorization: Bearer <token>" for the named
# variable, so the token stays out of This Pi's mcp.json and the process
# arguments. Tokens resolve through mcp-bearer.sh, the same env -> keychain
# dot-mcp-<VAR> -> OpenCode daemon env lookup the pi and Claude Code packages use.
set -eu
dir="$(cd "$(dirname "$0")" && pwd)"
var="${1:?usage: mcp-headers.sh <VAR>}"
printf 'Authorization: %s\n' "$("$dir/mcp-bearer.sh" "$var")"
