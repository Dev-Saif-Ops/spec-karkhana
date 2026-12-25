#!/usr/bin/env bash
# Checks what Karkhana mobile testing needs on this Mac. Changes nothing, installs nothing.
# Last line: READY or MISSING: <items>
set -uo pipefail
missing=""
row() { printf '%-14s %-8s %s\n' "$1" "$2" "$3"; }
echo "Karkhana mobile test check (iOS Simulator, on this Mac)"
echo
row "ITEM" "STATUS" "DETAILS"
if [ "$(uname -s)" != Darwin ]; then
  row "macOS" "MISSING" "iOS Simulators run only on a Mac"; echo; echo "MISSING: macos"; exit 0
fi
if xcrun simctl help >/dev/null 2>&1; then
  row "Xcode" "OK" "$(xcodebuild -version 2>/dev/null | head -n 1)"
  rt="$(xcrun simctl list runtimes 2>/dev/null | grep -c '^iOS')"
  if [ "$rt" -gt 0 ]; then row "iOS runtime" "OK" "$(xcrun simctl list runtimes | grep '^iOS' | tail -n 1 | cut -d' ' -f1-2)"
  else row "iOS runtime" "MISSING" "Xcode > Settings > Components: add an iOS Simulator"; missing="$missing ios-runtime"; fi
  # CocoaPods: needed only to build React Native or Expo apps from source, not to test a ready .app.
  if command -v pod >/dev/null; then row "CocoaPods" "OK" "$(pod --version 2>/dev/null)"
  else row "CocoaPods" "NO" "only for building React Native or Expo apps: brew install cocoapods"; fi
  # The foldable iPhone Duo is optional: only its testers are skipped when the runtime lacks it.
  if xcrun simctl list -j runtimes 2>/dev/null | python3 -c 'import json,sys; sys.exit(0 if any(t["name"]=="iPhone Duo" for r in json.load(sys.stdin)["runtimes"] if r.get("isAvailable") for t in r.get("supportedDeviceTypes",[])) else 1)'; then
    row "iPhone Duo" "OK" "foldable testers can run"
  else row "iPhone Duo" "NO" "optional: Duo testers are skipped; a newer iOS runtime in Xcode > Settings > Components adds it"; fi
else
  row "Xcode" "MISSING" "Install Xcode from the App Store, open it once, then: sudo xcodebuild -runFirstLaunch"
  missing="$missing xcode"
fi
if command -v axe >/dev/null 2>&1; then row "AXe" "OK" "$(axe --version 2>/dev/null)"
else row "AXe" "MISSING" "brew install cameroncooke/axe/axe   (reads and taps the simulator screen; GPL-3.0, installed by you)"; missing="$missing axe"; fi
if command -v python3 >/dev/null 2>&1; then row "python3" "OK" "$(python3 --version 2>&1)"
else row "python3" "MISSING" "xcode-select --install"; missing="$missing python3"; fi
free_gb="$(df -g "$HOME" | awk 'NR==2 {print $4}')"
if [ "${free_gb:-0}" -ge 15 ]; then row "Disk" "OK" "${free_gb} GB free"
elif [ "${free_gb:-0}" -ge 6 ]; then row "Disk" "LOW" "${free_gb} GB free: enough for 3 simulators with an app that is already built; a new build needs about 15 GB"
else row "Disk" "MISSING" "${free_gb} GB free; at least 6 GB is needed"; missing="$missing disk"; fi
echo
if [ -z "$missing" ]; then echo "READY"; else echo "MISSING:$missing"; fi
