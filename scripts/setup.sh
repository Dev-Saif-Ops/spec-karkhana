#!/usr/bin/env bash
# Karkhana setup for people who prefer their own terminal.
# Shows the tour, checks the computer, shows exactly what will be saved, then asks: Allow or Cancel.
# Inside Claude Code, /karkhana:setup does the same in the chat.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/.." && pwd)"
tour="$root/onboarding/tour.md"

if [ -t 1 ]; then
  bold="$(printf '\033[1m')"; cyan="$(printf '\033[36m')"; dim="$(printf '\033[2m')"; reset="$(printf '\033[0m')"
else
  bold=""; cyan=""; dim=""; reset=""
fi

rule() { printf '%s%s%s\n' "$dim" "------------------------------------------------------------------------" "$reset"; }

# Prints one screen of the tour: headings in colour, the rest as written.
show_screen() {
  awk -v n="$1" -v b="$bold$cyan" -v r="$reset" '
    /^<!-- screen -->$/ { screen++; next }
    /^<!--/ { comment = 1 }
    comment { if (/-->/) comment = 0; next }
    screen == n {
      if (/^```/) next
      if (/^# /) { sub(/^# /, ""); print b $0 r; next }
      gsub(/\*\*/, ""); gsub(/`/, "")
      print
    }
  ' "$tour"
}

screens=$(( $(grep -c '^<!-- screen -->$' "$tour") + 1 ))

pause() {
  printf '\n%sPress Enter to continue (or type q to quit) %s' "$dim" "$reset"
  local answer=""
  if ! read -r answer; then answer="q"; fi
  if [ "$answer" = "q" ]; then echo; echo "Setup cancelled. Nothing was saved."; exit 0; fi
}

clear_screen() { if [ -t 1 ]; then printf '\033[2J\033[H'; fi; }

i=0
while [ "$i" -lt "$screens" ]; do
  clear_screen
  rule
  printf '%sKarkhana setup%s  %s(%d of %d)%s\n' "$bold" "$reset" "$dim" "$((i + 1))" "$screens" "$reset"
  rule
  show_screen "$i"
  if [ "$i" -eq $((screens - 2)) ]; then
    rule
    bash "$here/doctor.sh" || true
  fi
  if [ "$i" -eq $((screens - 1)) ]; then
    rule
    echo "${bold}This exact text will be added to your memory file:${reset}"
    echo
    bash "$here/karkhana-memory.sh" show
    rule
  else
    pause
  fi
  i=$((i + 1))
done

printf '\n%sReady to continue with Karkhana?%s  [a] Allow   [c] Cancel : ' "$bold" "$reset"
choice=""
read -r choice || choice=""
case "$choice" in
  a|A|allow|Allow|ALLOW)
    echo
    bash "$here/karkhana-memory.sh" install
    echo
    echo "${bold}Done.${reset} Open Claude Code in any folder and type ${bold}/karkhana:start${reset} to build your first project."
    echo "If Claude Code was already open, restart it first."
    ;;
  *)
    echo
    echo "Cancelled. Nothing was saved. Run this script or /karkhana:setup again whenever you like."
    ;;
esac
