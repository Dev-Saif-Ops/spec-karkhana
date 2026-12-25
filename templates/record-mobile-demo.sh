#!/usr/bin/env bash
# Records the mobile demo and saves it to docs/demo/mobile-demo-<date>.mp4.
# Run from the version folder with the backend up (docker compose up -d). It seeds the demo data itself,
# creates a fresh simulator, installs the Release simulator build, runs the steps in mobile/e2e/demo.sh
# while recording the screen, and deletes the simulator at the end.
# Usage: ./record-mobile-demo.sh <path to App.app> [device name, default iPhone 17]
#
# mobile/e2e/demo.sh is a list of steps using these helpers (labels are accessibility labels):
#   tap "Log in"            waits up to 15 s for the element, taps it, pauses for the viewer
#   type_text "demo@x.test" types into the field tapped last and checks that every key arrived
#   see "Dashboard"         waits up to 15 s until the element is on screen
#   swipe_up                scrolls the content down by about 200 points
#   close_system_sheet [x y] once the screen after a login shows: taps an empty spot (default bottom centre)
#                           to close iOS's "Save Password?" sheet
set -euo pipefail

app="${1:?Usage: ./record-mobile-demo.sh <App.app> [device name]}"
device="${2:-iPhone 17}"
[ -f "$app/Info.plist" ] || { echo "Not an app bundle: $app" >&2; exit 1; }
[ -f mobile/e2e/demo.sh ] || { echo "mobile/e2e/demo.sh is missing" >&2; exit 1; }
command -v axe >/dev/null || { echo "AXe is missing: brew install cameroncooke/axe/axe" >&2; exit 1; }

if [ -f package.json ] && grep -q '"seed"' package.json; then
  if ! curl -sf -o /dev/null http://localhost:3000; then
    echo "Backend is not running on http://localhost:3000. Run: docker compose up -d" >&2
    exit 1
  fi
  echo "Loading demo data (bun run seed)"
  bun run seed
fi

bundle="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")"
rt="$(xcrun simctl list -j runtimes | python3 -c '
import json,sys
r=[x for x in json.load(sys.stdin)["runtimes"] if x.get("isAvailable") and ".SimRuntime.iOS" in x["identifier"]]
r.sort(key=lambda x:[int(v) for v in x["version"].split(".")])
print(r[-1]["identifier"] if r else "")')"
[ -n "$rt" ] || { echo "No iOS Simulator runtime is installed (Xcode > Settings > Components)." >&2; exit 1; }
dt="$(xcrun simctl list -j runtimes | python3 -c '
import json,os,sys
want,rt=sys.argv[1],sys.argv[2]
types=[t for x in json.load(sys.stdin)["runtimes"] if x["identifier"]==rt for t in x["supportedDeviceTypes"]]
exact=[t for t in types if t["name"]==want] or [t for t in types if t["name"].startswith("iPhone") and "Duo" not in t["name"]]
# no exact match: the closest name; simctl lists the newest first, so the newest wins a tie
print(max(exact, key=lambda t: len(os.path.commonprefix([t["name"], want])))["identifier"] if exact else "")' "$device" "$rt")"
[ -n "$dt" ] || { echo "No iPhone device type found" >&2; exit 1; }

UDID="$(xcrun simctl create "Karkhana-demo" "$dt" "$rt")"
rec=""; out=""; ok=0
finish() {
  if [ -n "$rec" ]; then kill -INT "$rec" 2>/dev/null || true; wait "$rec" 2>/dev/null || true; fi
  # A failed run leaves no video behind: a half demo must never pass as the real one.
  if [ "$ok" = 0 ] && [ -n "$out" ]; then rm -f "$out"; echo "Demo failed: no video saved." >&2; fi
  xcrun simctl shutdown "$UDID" >/dev/null 2>&1 || true
  xcrun simctl delete "$UDID" >/dev/null 2>&1 || true
}
trap finish EXIT

xcrun simctl boot "$UDID"; xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance light
# English keyboard only: a second keyboard (such as Hindi on an Indian Mac) brings an intro sheet that eats keys.
xcrun simctl spawn "$UDID" defaults write -g AppleKeyboards -array "en_US@sw=QWERTY;hw=Automatic"
xcrun simctl spawn "$UDID" defaults write -g AppleKeyboardsExpanded -int 1
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 >/dev/null 2>&1 || true
xcrun simctl install "$UDID" "$app"
axe describe-ui --udid "$UDID" >/dev/null 2>&1 || true   # warm-up: the first AXe call can be slow

pause() { sleep "${KARKHANA_DEMO_PAUSE:-1.2}"; }
LAST_TAP=""
tap() { axe tap --label "$1" --wait-timeout 15 --udid "$UDID" >/dev/null; LAST_TAP="$1"; pause; }
see() {
  local _ ui
  for _ in $(seq 1 15); do
    ui="$(axe describe-ui --udid "$UDID" 2>/dev/null || true)"   # into a variable: grep -q in a pipe trips pipefail
    if python3 -c '
import json,sys
def walk(n):
    if isinstance(n,list): return any(walk(x) for x in n)
    return isinstance(n,dict) and (n.get("AXLabel")==sys.argv[1] or walk(n.get("children",[])))
try: sys.exit(0 if walk(json.loads(sys.stdin.read())) else 1)
except ValueError: sys.exit(1)' "$1" <<<"$ui"; then pause; return 0; fi
    sleep 1
  done
  echo "Not on screen after 15 s: $1" >&2; return 1
}
field_value() {   # value of the text field with this label, as the screen reader sees it
  axe describe-ui --udid "$UDID" 2>/dev/null | python3 -c '
import json,sys
def walk(n):
    if isinstance(n,list):
        for x in n: walk(x)
    elif isinstance(n,dict):
        if n.get("AXLabel")==sys.argv[1] and "TextField" in str(n.get("type","")):
            print(n.get("AXValue") or ""); sys.exit(0)
        walk(n.get("children",[]))
try: walk(json.loads(sys.stdin.read()))
except ValueError: pass' "$1"
}
keys() {   # text goes in on stdin, so a value starting with "-" is not read as an option
  printf '%s' "$1" | axe type --stdin --layout us --udid "$UDID" >/dev/null
  sleep "$(python3 -c 'import sys; print(0.5 + 0.03 * len(sys.argv[1]))' "$1")"   # axe returns before iOS has taken every key
}
type_text() {   # types into the field tapped last, then checks it: iOS can drop keys of a fast burst
  local _ rest now="" before
  keys "$1"
  for _ in 1 2 3 4; do
    before="$now"; now="$(field_value "$LAST_TAP")"
    # Prints OK, the missing end of the text, or RESET (a password that lost keys, or other text).
    # Spaces or signs the app added are fine (0501234567 shown as 050 123 4567); a lost key never is.
    rest="$(python3 -c '
import sys
want, got = sys.argv[1], sys.argv[2]
plain = lambda t: "".join(c for c in t if c.isalnum())
left = iter(got)
kept = all(c in left for c in want if not c.isspace())   # every typed character is there, in order
dots = got != "" and set(got) == {"\u2022"}
if got == want or (dots and len(got) == len(want)) or (kept and plain(want) and plain(got) == plain(want)): print("OK")
elif got and not dots and want.startswith(got): print(want[len(got):])
else: print("RESET")' "$1" "$now")"
    if [ "$rest" = OK ]; then pause; return 0; fi
    if [ -n "$now" ] && [ "$now" = "$before" ]; then break; fi   # typing again changed nothing
    if [ "$rest" = RESET ]; then
      axe key-combo --modifiers 227 --key 4 --udid "$UDID" >/dev/null; axe key 42 --udid "$UDID" >/dev/null; keys "$1"
    else keys "$rest"; fi
  done
  echo "Could not type into $LAST_TAP: it shows \"$now\"" >&2; return 1
}
close_system_sheet() {   # iOS's "Save Password?" sheet after a login takes the next tap and is not in the element list
  local x y
  sleep 2   # the sheet slides in a moment after the next screen
  read -r x y < <(axe describe-ui --udid "$UDID" | python3 -c '
import json,sys
t=json.load(sys.stdin); t=t[0] if isinstance(t,list) else t; f=t["frame"]
print(int(f["width"]/2), int(f["height"]-60))')
  axe tap -x "${1:-$x}" -y "${2:-$y}" --udid "$UDID" >/dev/null; pause   # an empty spot: closes the sheet, or does nothing
}
swipe_up() { axe gesture scroll-down --udid "$UDID" >/dev/null 2>&1 || axe swipe --start-x 200 --start-y 600 --end-x 200 --end-y 250 --udid "$UDID" >/dev/null; pause; }

mkdir -p docs/demo
out="docs/demo/mobile-demo-$(date +%Y-%m-%d-%H%M).mp4"
xcrun simctl io "$UDID" recordVideo --codec=h264 --force "$out" 2>/dev/null & rec=$!
sleep 2
xcrun simctl launch "$UDID" "$bundle" >/dev/null
sleep 3
export UDID KARKHANA_DEMO=1
# shellcheck source=/dev/null
source mobile/e2e/demo.sh
sleep 2
kill -INT "$rec"; wait "$rec" || true; rec=""
[ -s "$out" ] || { echo "No video produced." >&2; exit 1; }
ok=1
echo "Saved $out ($(du -h "$out" | cut -f1))"
