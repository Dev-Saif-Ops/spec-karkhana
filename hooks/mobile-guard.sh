#!/usr/bin/env bash
# PreToolUse hook. It runs before every tool call, so it needs nothing but bash and grep and stays
# silent for everyone except a Karkhana mobile tester. Only then does it run mobile-guard.py, and
# if that cannot give an answer (no python3, an error) the call is denied.
input="$(cat)"
# The agent type is a plain field. The same text inside a command or a file has escaped quotes, so it does not match.
printf '%s' "$input" | LC_ALL=C grep -E '"agent_type"[[:space:]]*:[[:space:]]*"(karkhana:)?mobile-tester"' >/dev/null || exit 0

deny() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Karkhana mobile tester: %s"}}\n' "$1"
  exit 0
}
py="$(command -v python3)" || deny "python3 is missing, so the guard cannot check this call"
# On a Mac without the Command Line Tools, /usr/bin/python3 only opens an install window.
if [ "$py" = /usr/bin/python3 ] && [ "$(uname -s)" = Darwin ] && ! xcode-select -p >/dev/null 2>&1; then
  deny "python3 needs Apple's Command Line Tools (xcode-select --install)"
fi
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
answer="$(printf '%s' "$input" | python3 "$root/hooks/mobile-guard.py" 2>/dev/null)" || deny "the guard failed, so this call is blocked"
[ -n "$answer" ] || deny "the guard gave no answer, so this call is blocked"
printf '%s\n' "$answer"
