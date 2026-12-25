#!/usr/bin/env bash
# Karkhana mobile test: iOS Simulators for a test run. Parallel safe: one dedicated
# simulator per persona, named Karkhana-<persona>; the Mac's own Simulator settings are not touched.
#
#   sim.sh check-app <App.app> [prod host ...]
#       Prints BUNDLE=, FAMILY= (iphone, ipad or both), HOSTS= (web hosts found in the app)
#       and PROD= (prod hosts found). Exit 3 if a prod host is found. A prod host may be given as
#       a URL; anything that is not a host stops with an error. It finds hosts stored as text: not a
#       host built from parts, encoded, fetched at run time, or (Swift) short enough to sit in the code.
#   sim.sh prepare <run folder> <App.app> <personas.json> <persona id> ...
#       Creates the run folder, one simulator per persona (language, theme, text size,
#       contrast), installs and opens the app. Prints one line per tester: <id> <UDID> <OUT> <device>
#   sim.sh cleanup <run folder>     deletes that run's simulators
#   sim.sh device-type <name>       the device type a persona's device gets on this Mac
#   sim.sh slots                    how many phones this Mac runs at once (memory / 5 GB, 2 to 6)
#   sim.sh cleanup-all              deletes every Karkhana-* simulator, also those of another running test
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

# One plain host from what the owner typed: no scheme, path, port, spaces or commas. Fails if none is left.
host_of() {
  python3 -c '
import re,sys
h=sys.argv[1].strip(" \t\r\n,;\"\x27").lower()
h=re.split(r"[/?#]", re.sub(r"^[a-z][a-z0-9+.-]*://", "", h))[0].split("@")[-1]
h=re.sub(r":[0-9]+$", "", h).rstrip(".")
if not re.fullmatch(r"([a-z0-9_]([a-z0-9_-]*[a-z0-9])?\.)+[a-z0-9]([a-z0-9-]*[a-z0-9])?", h): sys.exit(1)
print(h)' "$1"
}

app_info() { /usr/libexec/PlistBuddy -c "Print :$2" "$1/Info.plist" 2>/dev/null || true; }

check_app() {
  local app="$1"; shift
  if [ ! -f "$app/Info.plist" ]; then die "Not an app bundle: $app"; fi
  app="$(CDPATH="" cd -- "$app" && pwd -P)"   # find and grep do not follow a symlink given as the path
  # A link that leaves the app points to files the search below would miss. Links inside it are fine.
  python3 -c '
import os,sys
root=sys.argv[1]
for d,dirs,files in os.walk(root):
    for n in dirs+files:
        p=os.path.join(d,n)
        if os.path.islink(p) and not os.path.realpath(p).startswith(root+os.sep): sys.exit(p)' "$app" \
    || die "The app has a link to files outside it (shown above), so the production check is not complete."
  local bundle family fam raw host
  local prod_hosts=()
  for raw in "$@"; do
    host="$(host_of "$raw")" || die "Not a host name: '$raw'. Give hosts such as api.example.com, separated by spaces."
    prod_hosts+=("$host")
  done
  bundle="$(app_info "$app" CFBundleIdentifier)"
  fam="$(app_info "$app" UIDeviceFamily | tr -d ' ' | { grep -E '^[12]$' || true; } | sort -u | tr '\n' ' ')"
  case "$fam" in
    "1 2 ") family=both ;; "2 ") family=ipad ;; *) family=iphone ;;
  esac
  # Web hosts compiled into the app (JS bundle, plists, binaries): enough to catch a prod API URL.
  local text hosts
  text="$(mktemp)"
  # Hosts the app contains (for the owner to look at). The prod check below does not rely on this list.
  find "$app" -type f -print0 | xargs -0 strings -n 8 2>/dev/null \
    | { grep -Eoi '[a-z]+:(\\?/){2}[a-z0-9._-]+' || true; } | sed -E 's#^[A-Za-z]+:(\\?/){2}##' | awk '{print tolower($0)}' | sort -u > "$text" \
    || { rm -f "$text"; die "Could not read every file of $app, so the production check is not complete."; }
  hosts="$(tr '\n' ' ' < "$text")"
  rm -f "$text"
  echo "BUNDLE=$bundle"
  echo "FAMILY=$family"
  echo "HOSTS=$hosts"
  # Prod check: each prod host is searched as plain text, any case, in every file of the app,
  # whatever its size or type (JS bundles, binaries, Flutter kernel_blob.bin, configs).
  local prod="" p rc
  for p in ${prod_hosts[@]+"${prod_hosts[@]}"}; do
    rc=0; grep -rqiaF -- "$p" "$app" || rc=$?
    case "$rc" in 0) prod="$prod $p" ;; 1) ;; *) die "Could not read every file of $app, so the production check is not complete." ;; esac
  done
  echo "PROD=${prod# }"
  [ -z "$prod" ] || exit 3
}

runtime() {
  xcrun simctl list -j runtimes | python3 -c '
import json,sys
r=[x for x in json.load(sys.stdin)["runtimes"] if x.get("isAvailable") and ".SimRuntime.iOS" in x["identifier"]]
r.sort(key=lambda x:[int(v) for v in x["version"].split(".")])
print(r[-1]["identifier"] if r else "")'
}

# Picks the wanted device type if the iOS runtime supports it, else the supported iPhone or iPad with
# the closest name (simctl lists the newest first, so the newest wins a tie). A foldable (iPhone Duo) never falls back: prints nothing instead.
device_type() {
  xcrun simctl list -j runtimes | python3 -c '
import json,os,sys
want,rt=sys.argv[1],sys.argv[2]
r=[x for x in json.load(sys.stdin)["runtimes"] if x["identifier"]==rt]
types=[t for t in (r[0]["supportedDeviceTypes"] if r else []) if t["name"].startswith(("iPhone","iPad"))]
exact=[t for t in types if t["name"]==want]
same=[t for t in types if t["name"].startswith("iPad" if want.startswith("iPad") else "iPhone") and "Duo" not in t["name"]]
pick=exact or ([] if "Duo" in want else same)
if pick:
    best=max(pick, key=lambda t: len(os.path.commonprefix([t["name"], want])))
    print(best["identifier"]+"\t"+best["name"])' "$1" "$2"
}

# How many phones run at once: about one per 5 GB of memory, 2 to 6.
slots() { local gb; gb=$(( $(sysctl -n hw.memsize) / 1073741824 )); local n=$(( gb / 5 )); [ "$n" -lt 2 ] && n=2; [ "$n" -gt 6 ] && n=6; echo "$n"; }

persona_field() { python3 -c '
import json,sys
d=json.load(open(sys.argv[1])); p=[x for x in d["personas"] if x["id"]==sys.argv[2]]
if not p: sys.exit("unknown persona "+sys.argv[2])
v=p[0].get(sys.argv[3], "")
print(str(v).lower() if isinstance(v,bool) else v)' "$1" "$2" "$3"; }

prepare_one() {
  local run="$1" app="$2" personas="$3" id="$4" family="$5" bundle="$6"
  local lang theme size contrast device fallback posture rt dt udid out
  lang="$(persona_field "$personas" "$id" lang)"
  theme="$(persona_field "$personas" "$id" theme)"
  size="$(persona_field "$personas" "$id" text_size)"
  contrast="$(persona_field "$personas" "$id" contrast)"
  device="$(persona_field "$personas" "$id" device)"
  fallback="$(persona_field "$personas" "$id" iphone_fallback)"
  posture="$(persona_field "$personas" "$id" posture)"
  # An iPhone-only app runs in compatibility mode on iPad, where taps do not line up.
  if [ "$family" = iphone ] && [[ "$device" == iPad* ]]; then device="${fallback:-iPhone 17}"; fi
  rt="$(runtime)"; [ -n "$rt" ] || die "No iOS Simulator runtime is installed (Xcode > Settings > Components)."
  dt="$(device_type "$device" "$rt")"
  if [ -z "$dt" ]; then
    echo "$device is not supported by the installed iOS runtime; install a newer one in Xcode > Settings > Components" > "$run/.skipped-$id"
    return 0
  fi
  udid="$(xcrun simctl create "Karkhana-$id" "${dt%%$'\t'*}" "$rt")"
  echo "$udid" >> "$run/.sims"
  xcrun simctl boot "$udid"; xcrun simctl bootstatus "$udid" -b >/dev/null
  # Language is read at boot: write it, then reboot. Keyboard settings stay inside this simulator.
  xcrun simctl spawn "$udid" defaults write -g AppleLanguages -array "$lang"
  xcrun simctl spawn "$udid" defaults write -g AppleLocale -string "${lang/-/_}"
  # English keyboard first, the persona's own second (as most people have): the tester types Latin
  # text as key presses, which an Arabic or Urdu keyboard turns into letters a password field rejects.
  local kb="en_US@sw=QWERTY;hw=Automatic"
  case "${lang%%-*}" in
    ar) kb="$kb ar@sw=Arabic;hw=Automatic" ;; ur) kb="$kb ur@sw=Urdu;hw=Automatic" ;;
    hi) kb="$kb hi@sw=Hindi;hw=Automatic" ;; de) kb="$kb de_DE@sw=QWERTZ;hw=Automatic" ;;
    tr) kb="$kb tr_TR@sw=Turkish-Q;hw=Automatic" ;; zh) kb="$kb zh_Hans-Pinyin@sw=Pinyin10;hw=Automatic" ;;
  esac
  # shellcheck disable=SC2086
  xcrun simctl spawn "$udid" defaults write -g AppleKeyboards -array $kb
  xcrun simctl spawn "$udid" defaults write -g AppleKeyboardsExpanded -int 1
  for k in KeyboardAutocorrection KeyboardAutocapitalization KeyboardPrediction KeyboardCheckSpelling; do
    xcrun simctl spawn "$udid" defaults write com.apple.Preferences "$k" -bool NO
  done
  xcrun simctl shutdown "$udid"; xcrun simctl boot "$udid"; xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl ui "$udid" appearance "$theme"
  xcrun simctl ui "$udid" content_size "$size"
  if [ "$contrast" = true ]; then xcrun simctl ui "$udid" increase_contrast enabled >/dev/null 2>&1 || true; fi
  if [ -n "$posture" ]; then axe hinge set "$posture" --udid "$udid" >/dev/null; fi
  xcrun simctl install "$udid" "$app"
  xcrun simctl launch "$udid" "$bundle" >/dev/null
  out="$run/$id"; mkdir -p "$out"; echo "$bundle" > "$out/.bundle"
  sleep "${KARKHANA_WAIT:-6}"
  if ! readable "$udid"; then
    echo "AXe cannot read the phone: restarting it once"
    xcrun simctl shutdown "$udid"; xcrun simctl boot "$udid"; xcrun simctl bootstatus "$udid" -b >/dev/null
    xcrun simctl launch "$udid" "$bundle" >/dev/null
    sleep "${KARKHANA_WAIT:-6}"
    if [ -n "$posture" ]; then axe hinge set "$posture" --udid "$udid" >/dev/null; fi
    readable "$udid" || die "AXe still cannot read the phone after a restart"
  fi
  printf '%s %s %s %s\n' "$id" "$udid" "$out" "${dt#*$'\t'}" > "$out/.tester"
}

# Waits until AXe can read the open app. Reading a phone too early can break it until a reboot.
readable() {
  local udid="$1" ui end=$((SECONDS + 100))   # one AXe call on a stuck phone can take 20 s
  for _ in $(seq 1 20); do
    [ "$SECONDS" -lt "$end" ] || return 1
    if axe displays --udid "$udid" >/dev/null 2>&1; then
      ui="$(axe describe-ui --udid "$udid" 2>/dev/null || true)"
      case "$ui" in *'"frame"'*) return 0 ;; esac
    fi
    sleep "${KARKHANA_WAIT:-3}"
  done
  return 1
}

case "${1:-}" in
  check-app) shift; check_app "$@" ;;
  slots) slots ;;
  device-type) device_type "$2" "$(runtime)" ;;
  prepare)
    run="$2" app="$3" personas="$4"; shift 4
    [ "$#" -gt 0 ] || die "No personas given"
    command -v axe >/dev/null || die "AXe is missing: brew install cameroncooke/axe/axe"
    mkdir -p "$run"; touch "$run/.karkhana-mobile-run"
    info="$(check_app "$app")" || true
    bundle="$(sed -n 's/^BUNDLE=//p' <<<"$info")"; family="$(sed -n 's/^FAMILY=//p' <<<"$info")"
    [ -n "$bundle" ] || die "Could not read the bundle id of $app"
    pids=()
    for id in "$@"; do
      prepare_one "$run" "$app" "$personas" "$id" "$family" "$bundle" > "$run/.prepare-$id.log" 2>&1 & pids+=("$!")
    done
    fail=0
    for p in "${pids[@]}"; do wait "$p" || fail=1; done
    for id in "$@"; do
      if [ -f "$run/$id/.tester" ]; then cat "$run/$id/.tester"
      elif [ -f "$run/.skipped-$id" ]; then echo "SKIPPED $id: $(cat "$run/.skipped-$id")"
      else echo "FAILED $id (see $run/.prepare-$id.log)"; fi
    done
    [ "$fail" = 0 ] || exit 1
    ;;
  cleanup)
    [ -f "$2/.sims" ] || { echo "No simulators recorded for $2"; exit 0; }
    left=""
    while read -r u; do
      xcrun simctl shutdown "$u" >/dev/null 2>&1 || true
      if xcrun simctl delete "$u" >/dev/null 2>&1; then echo "deleted $u"
      else
        known="$(xcrun simctl list devices 2>/dev/null || echo "$u")"   # cannot tell: keep it on the list
        case "$known" in *"$u"*) left="$left$u"$'\n' ;; *) echo "already gone $u" ;; esac
      fi
    done < "$2/.sims"
    if [ -n "$left" ]; then printf '%s' "$left" > "$2/.sims"; die "Could not delete: ${left//$'\n'/ }. Run cleanup again."; fi
    rm -f "$2/.sims"
    ;;
  cleanup-all)
    xcrun simctl list -j devices | python3 -c '
import json,sys
for devs in json.load(sys.stdin)["devices"].values():
    for d in devs:
        if d["name"].startswith("Karkhana-"): print(d["udid"])' | while read -r u; do
      xcrun simctl shutdown "$u" >/dev/null 2>&1 || true; xcrun simctl delete "$u" && echo "deleted $u"
    done
    ;;
  *) sed -n '2,18p' "$0"; exit 2 ;;
esac
