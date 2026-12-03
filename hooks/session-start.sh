#!/usr/bin/env bash
# SessionStart hook. Prints one line of context for Claude, or nothing.
# It only reads two small files; it never writes anything.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
setup_json="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/karkhana/setup.json"
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"

if [ ! -f "$setup_json" ]; then
  echo "The Karkhana plugin is installed but not set up yet. In your first reply of this session, add one short line telling the user they can type /karkhana:setup for a short tour and setup (a few minutes). Do not run it yourself and do not let it interrupt what the user asked."
  exit 0
fi

saved="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$setup_json" | head -n 1)"
if [ -n "$version" ] && [ "$saved" != "$version" ]; then
  echo "Karkhana was updated from $saved to $version. In your first reply of this session, add one short line suggesting /karkhana:setup to refresh the Karkhana section of the user's memory."
fi
exit 0
