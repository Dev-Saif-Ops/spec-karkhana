#!/usr/bin/env bash
# shellcheck disable=SC2016  # checks are strings run later with eval, so single quotes are intended
# Tests for the setup scripts and the SessionStart hook. Uses a throwaway CLAUDE_CONFIG_DIR, never the real one.
# Run from the repository root: bash tests/scripts-test.sh
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mem="$root/scripts/karkhana-memory.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failures=0
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"

check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; failures=$((failures + 1)); fi; }
use() { export CLAUDE_CONFIG_DIR="$work/$1"; mkdir -p "$CLAUDE_CONFIG_DIR"; f="$CLAUDE_CONFIG_DIR/CLAUDE.md"; }
blocks() { grep -c '^<!-- karkhana:start' "$f"; }

use new
bash "$mem" install > /dev/null
check "install creates a missing memory file with one section" '[ "$(blocks)" = 1 ]'
check "no backup for a new file" '[ ! -d "$CLAUDE_CONFIG_DIR/karkhana/backups" ]'
bash "$mem" remove > /dev/null
check "remove deletes a file that install created" '[ ! -e "$f" ] && [ ! -e "$CLAUDE_CONFIG_DIR/karkhana/setup.json" ]'

use existing
printf '# My rules\n\n- be kind\n' > "$f"; cp "$f" "$work/orig"
bash "$mem" install > /dev/null; bash "$mem" install > /dev/null
check "installing twice keeps one section" '[ "$(blocks)" = 1 ] && [ "$(grep -c "^<!-- karkhana:end" "$f")" = 1 ]'
check "a backup is made of an existing file" '[ -n "$(ls "$CLAUDE_CONFIG_DIR/karkhana/backups")" ]'
check "setup.json has the plugin version" 'grep -q "\"version\": \"$version\"" "$CLAUDE_CONFIG_DIR/karkhana/setup.json"'
bash "$mem" remove > /dev/null
check "remove restores the exact original" 'cmp -s "$f" "$work/orig"'

use nonewline
printf 'one\ntwo' > "$f"
bash "$mem" install > /dev/null
check "a last line without newline stays on its own line" 'grep -q "^two$" "$f"'
bash "$mem" remove > /dev/null
check "content is the same after remove" '[ "$(cat "$f")" = "$(printf "one\ntwo")" ]'

use later
printf 'top\n' > "$f"; bash "$mem" install > /dev/null; printf '\nlater rule\n' >> "$f"
bash "$mem" install > /dev/null
check "reinstall keeps text the user added after the section" '[ "$(blocks)" = 1 ] && grep -q "^later rule$" "$f"'
bash "$mem" remove > /dev/null
check "remove leaves no Karkhana text" '! grep -q karkhana "$f"'

use terminal
printf '\n\n\n\n\nc\n' | bash "$root/scripts/setup.sh" > /dev/null 2>&1
check "terminal setup: Cancel saves nothing" '[ ! -e "$f" ] && [ ! -e "$CLAUDE_CONFIG_DIR/karkhana" ]'
bash "$root/scripts/setup.sh" < /dev/null > /dev/null 2>&1
check "terminal setup: no input saves nothing" '[ ! -e "$f" ]'
printf '\n\n\n\n\na\n' | bash "$root/scripts/setup.sh" > /dev/null 2>&1
check "terminal setup: Allow saves" '[ "$(blocks)" = 1 ]'

use hook
check "hook offers setup before it is done" 'bash "$root/hooks/session-start.sh" | grep -q "not set up yet"'
bash "$mem" install > /dev/null
check "hook is silent after setup" '[ -z "$(bash "$root/hooks/session-start.sh")" ]'
sed -i.bak "s/\"version\": \"$version\"/\"version\": \"0.0.1\"/" "$CLAUDE_CONFIG_DIR/karkhana/setup.json"
check "hook suggests a refresh after an update" 'bash "$root/hooks/session-start.sh" | grep -q "updated from 0.0.1"'

use broken
printf 'top\n' > "$f"; bash "$mem" install > /dev/null
grep -v '^<!-- karkhana:end' "$f" > "$work/cut"; printf 'my important rule\n' >> "$work/cut"; cp "$work/cut" "$f"; cp "$f" "$work/before"
check "remove refuses a section without its end marker" '! bash "$mem" remove > /dev/null 2>&1'
check "the file is unchanged after that refusal" 'cmp -s "$f" "$work/before"'
check "install refuses it too" '! bash "$mem" install > /dev/null 2>&1 && cmp -s "$f" "$work/before"'

use lookalike
printf 'a\n<!-- karkhana:start is how I mark things\nb\n' > "$f"; cp "$f" "$work/before"
bash "$mem" install > /dev/null
check "a look-alike user line is not treated as a marker" 'grep -q "^<!-- karkhana:start is how I mark things$" "$f" && grep -q "^b$" "$f"'
bash "$mem" remove > /dev/null
check "remove then restores that file exactly" 'cmp -s "$f" "$work/before"'

use 'quote"dir'
bash "$mem" install > /dev/null
check "setup.json stays valid JSON with odd folder names" 'python3 -m json.tool "$CLAUDE_CONFIG_DIR/karkhana/setup.json" > /dev/null'

# shellcheck disable=SC2034  # used by the check below, which runs with eval
spec="$root/skills/spec/SKILL.md"
check "the final spec check comes before the approval" 'c="$(grep -n "^[0-9]*\. Final spec check" "$spec" | cut -d: -f1)"; a="$(grep -n "Approve the spec" "$spec" | cut -d: -f1)"; [ -n "$c" ] && [ -n "$a" ] && [ "$c" -lt "$a" ]'

check "doctor ends with READY or MISSING" 'bash "$root/scripts/doctor.sh" | tail -n 1 | grep -Eq "^(READY|MISSING:)"'

echo
if [ "$failures" -eq 0 ]; then echo "All tests passed"; else echo "$failures test(s) failed"; exit 1; fi
