#!/usr/bin/env bash
# Adds, updates or removes the Karkhana section in the user's Claude Code memory file.
#
#   karkhana-memory.sh status    show whether Karkhana is set up
#   karkhana-memory.sh show      print the exact section that install would write
#   karkhana-memory.sh install   back up the memory file, then add or update the section
#   karkhana-memory.sh remove    back up the memory file, then remove the section
#
# Only the lines between the karkhana:start and karkhana:end markers are ever changed.
# Honours CLAUDE_CONFIG_DIR, like Claude Code itself.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/.." && pwd)"
config="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
memory="$config/CLAUDE.md"
state="$config/karkhana"
setup_json="$state/setup.json"
backups="$state/backups"
block_src="$root/onboarding/memory-block.md"

version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"
start_marker="<!-- karkhana:start v$version (added by /karkhana:setup; remove with /karkhana:setup remove) -->"
end_marker="<!-- karkhana:end -->"

print_block() {
  printf '%s\n' "$start_marker"
  cat "$block_src"
  printf '%s\n' "$end_marker"
}

has_block() {
  [ -f "$memory" ] && grep -Eq '^<!-- karkhana:start v[0-9]' "$memory"
}

# Stops before any write unless every start marker is followed by its own end marker.
# A broken pair would make strip_block remove the user's own text.
check_markers() {
  [ -f "$memory" ] || return 0
  if ! awk '
    /^<!-- karkhana:start v[0-9]/ { if (open) bad = 1; open = 1; next }
    /^<!-- karkhana:end -->\r?$/ { if (!open) bad = 1; open = 0; next }
    END { exit (bad || open) ? 1 : 0 }
  ' "$memory"; then
    echo "The Karkhana markers in $memory are incomplete (a start or end line is missing or doubled)." >&2
    echo "Nothing was changed. Fix them by hand, or restore a copy from $backups." >&2
    exit 1
  fi
}

# Prints the memory file without the Karkhana section and without the one blank line install put before it.
strip_block() {
  awk '
    /^<!-- karkhana:start v[0-9]/ { inside = 1; if (pending && last == "") pending = 0; next }
    inside && /^<!-- karkhana:end -->\r?$/ { inside = 0; next }
    inside { next }
    { if (pending) print last; last = $0; pending = 1 }
    END { if (pending) print last }
  ' "$memory"
}

backup() {
  if [ -f "$memory" ]; then
    mkdir -p "$backups"
    local copy
    copy="$backups/CLAUDE.md.$(date +%Y%m%d-%H%M%S)"
    cp "$memory" "$copy"
    echo "Backup: $copy"
  fi
}

case "${1:-}" in
  status)
    if [ -f "$setup_json" ]; then
      echo "Karkhana is set up."
      echo "Version: $(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$setup_json")"
      echo "Set up on: $(sed -n 's/.*"setup_date": *"\([^"]*\)".*/\1/p' "$setup_json")"
      echo "Plugin version now: $version"
    else
      echo "Karkhana is not set up yet. Run /karkhana:setup in Claude Code."
    fi
    if has_block; then echo "Memory section: present in $memory"; else echo "Memory section: not present"; fi
    ;;

  show)
    print_block
    ;;

  install)
    check_markers
    mkdir -p "$config" "$state"
    created=false
    if [ ! -f "$memory" ]; then
      : > "$memory"
      created=true
      echo "No memory file existed, so a new one was created (nothing to back up)."
    else
      backup
      if [ -f "$setup_json" ] && grep -q '"created_memory_file": true' "$setup_json"; then created=true; fi
    fi
    tmp="$(mktemp)"
    if has_block; then strip_block > "$tmp"; else cat "$memory" > "$tmp"; fi
    if [ -s "$tmp" ]; then
      # Make sure the user's last line ends with a newline, then leave one blank line before the section.
      if [ "$(tail -c 1 "$tmp" | od -An -c | tr -d ' ')" != '\n' ]; then printf '\n' >> "$tmp"; fi
      printf '\n' >> "$tmp"
    fi
    print_block >> "$tmp"
    cat "$tmp" > "$memory"
    rm -f "$tmp"
    cat > "$setup_json" <<JSON
{
  "version": "$version",
  "setup_date": "$(date +%Y-%m-%d)",
  "memory_file": "$(printf '%s' "$memory" | sed 's/\\/\\\\/g; s/"/\\"/g')",
  "created_memory_file": $created
}
JSON
    echo "Karkhana $version saved to $memory"
    ;;

  remove)
    check_markers
    if has_block; then
      backup
      tmp="$(mktemp)"
      strip_block > "$tmp"
      cat "$tmp" > "$memory"
      rm -f "$tmp"
      echo "Removed the Karkhana section from $memory"
      if [ -f "$setup_json" ] && grep -q '"created_memory_file": true' "$setup_json" && ! grep -q '[^[:space:]]' "$memory"; then
        rm -f "$memory"
        echo "Removed $memory (Karkhana had created it and it is now empty)"
      fi
    else
      echo "No Karkhana section found in $memory"
    fi
    rm -f "$setup_json"
    echo "Backups, if any, stay in $backups"
    ;;

  *)
    echo "Usage: $(basename "$0") status | show | install | remove" >&2
    exit 2
    ;;
esac
