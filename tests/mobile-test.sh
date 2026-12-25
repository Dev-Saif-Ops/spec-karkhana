#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2034,SC2317,SC2329
# (checks are strings run with eval, so variables and functions look unused to shellcheck)
# Offline tests for Karkhana mobile testing: the guard hook, the summary and the app check.
# Needs no simulator. Run: bash tests/mobile-test.sh
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
check() { if eval "$2"; then echo "PASS $1"; pass=$((pass + 1)); else echo "FAIL $1"; fail=$((fail + 1)); fi; }

export CLAUDE_CONFIG_DIR="$tmp/config"
run="$tmp/run"; mkdir -p "$run/layla" "$run/sam" "$run/omar"; touch "$run/.karkhana-mobile-run"
old="$tmp/old"; mkdir -p "$old/x"; touch "$old/.karkhana-mobile-run"
tool="$root/scripts/mobile/phone.py"
U1="11111111-2222-3333-4444-555555555555"; U2="AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE"; U3="99999999-8888-7777-6666-555555555555"
printf '%s\n%s\n%s\n' "$U1" "$U2" "$U3" > "$run/.sims"
echo "layla $U1 $run/layla iPhone 17" > "$run/layla/.tester"
echo "sam $U2 $run/sam iPhone 17e" > "$run/sam/.tester"
echo "omar $U3 $run/omar iPhone 17e" > "$run/omar/.tester"
echo "x $U2 $old/x iPhone 17" > "$old/x/.tester"   # an old run: no .sims, so not active
touch "$run/layla/01.png" "$run/sam/01.png"

guard() { # guard <agent_type> <agent_id> <tool> <command or file>
  python3 -c 'import json,sys; print(json.dumps({"agent_type":sys.argv[1],"agent_id":sys.argv[2],"tool_name":sys.argv[3],"tool_input":{"command":sys.argv[4],"file_path":sys.argv[4]}}))' "$1" "$2" "$3" "$4" \
    | bash "$root/hooks/mobile-guard.sh"
}
decision() { guard "$@" | python3 -c 'import json,sys; t=sys.stdin.read().strip(); print(json.loads(t)["hookSpecificOutput"]["permissionDecision"] if t else "none")'; }
T="karkhana:mobile-tester"
SQ="python3 $tool $U1 $run/layla type 'a; b * c'"

check "guard ignores the main session"          '[ "$(decision "" main Bash "rm -rf /tmp/x")" = none ]'
check "guard ignores other agents"              '[ "$(decision Explore a0 Bash "ls")" = none ]'
check "guard ignores look-alike agent names"    '[ "$(decision my-mobile-tester a0 Bash "ls")" = none ]'
check "tester may see its phone (claims it)"    '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla see 01")" = allow ]'
check "tester may tap its own phone"            '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla tap 10 20")" = allow ]'
check "tester may type text in double quotes"   '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla type \"Riyadh to Jeddah\"")" = allow ]'
check "tester may type text in single quotes"   '[ "$(decision $T a1 Bash "$SQ")" = allow ]'
check "tester may read its own screenshot"      '[ "$(decision $T a1 Read "$run/layla/01.png")" = allow ]'
check "tester may read the brief"               '[ "$(decision $T a1 Read "$root/mobile/brief.md")" = allow ]'
check "tester may not read another tester"      '[ "$(decision $T a1 Read "$run/sam/01.png")" = deny ]'
check "tester may not read other files"         '[ "$(decision $T a1 Read "$HOME/.ssh/id_rsa")" = deny ]'
check "tester may not switch phone"             '[ "$(decision $T a1 Bash "python3 $tool $U2 $run/sam see 02")" = deny ]'
check "tester may not use a mismatched folder"  '[ "$(decision $T a9 Bash "python3 $tool $U2 $run/omar see 01")" = deny ]'
check "second tester may not take a used phone" '[ "$(decision $T a2 Bash "python3 $tool $U1 $run/layla see 01")" = deny ]'
check "second tester gets its own phone"        '[ "$(decision $T a2 Bash "python3 $tool $U2 $run/sam see 01")" = allow ]'
check "old run folder is refused"               '[ "$(decision $T a5 Bash "python3 $tool $U2 $old/x see 01")" = deny ]'
check "glob in folder is refused"               '[ "$(decision $T a3 Bash "python3 $tool $U3 $run/o[m]ar see 01")" = deny ]'
check "globbed interpreter is refused"          '[ "$(decision $T a3 Bash "/usr/*/python3 $tool $U3 $run/omar see 01")" = deny ]'
BR="python3 $tool $U3 $run/omar see {01,02}"
check "brace expansion is refused"              '[ "$(decision $T a8 Bash "$BR")" = deny ]'
check "env prefix is refused"                   '[ "$(decision $T a3 Bash "PYTHONPATH=/tmp python3 $tool $U3 $run/omar see 01")" = deny ]'
check "tilde path is refused"                   '[ "$(decision $T a3 Bash "python3 $tool $U3 ~/x/omar see 01")" = deny ]'
check "tester may not run other commands"       '[ "$(decision $T a1 Bash "ls $run")" = deny ]'
check "tester may not chain commands"           '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla see 03; rm -rf $run")" = deny ]'
check "tester may not break out of typed text"  '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla type \"a\"; rm x")" = deny ]'
check "tester may not use substitution"         '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla type \"\$(whoami)\"")" = deny ]'
check "tester may not use a wrapper script"     '[ "$(decision $T a1 Bash "bash /tmp/p.sh see 04")" = deny ]'
check "tester may not add arguments"            '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla tap 10 20 30")" = deny ]'
check "tester may fold its phone"               '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla fold tabletop")" = allow ]'
check "fold takes only known postures"          '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla fold 45")" = deny ]'
check "tester may not write files"              '[ "$(decision $T a1 Write "$run/layla/x")" = deny ]'
check "tester may not edit files"               '[ "$(decision $T a1 Edit "$run/layla/x")" = deny ]'
check "tester may not use other tools"          '[ "$(decision $T a1 Glob "**")" = deny ]'
check "guard logs its decisions"                'grep -q ALLOW "$run/.guard.log" && grep -q DENY "$run/.guard.log"'
check "claims are kept per tester"              'python3 -c "import json,os;d=json.load(open(os.environ[\"CLAUDE_CONFIG_DIR\"]+\"/karkhana/mobile-claims.json\"));assert len(d)==2, d"'

check "tester may go back in a mirrored app"    '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla back right")" = allow ]'
check "back takes no other argument"            '[ "$(decision $T a1 Bash "python3 $tool $U1 $run/layla back left")" = deny ]'

# The hook runs before every tool call of every user, so it must not need python3 unless it is a tester.
nopy="$tmp/nopy"; mkdir -p "$nopy"
for c in bash cat grep uname dirname; do ln -s "$(command -v "$c")" "$nopy/$c"; done
hook() { printf '%s' "$1" | PATH="$nopy" bash "$root/hooks/mobile-guard.sh" 2>&1; }
TESTER_CALL='{"agent_type":"karkhana:mobile-tester","agent_id":"a1","tool_name":"Bash","tool_input":{"command":"ls"}}'
QUOTED_CALL='{"tool_name":"Write","tool_input":{"content":"{\"agent_type\":\"karkhana:mobile-tester\"}"}}'
check "hook starts through the bash wrapper"    'grep -q "bash .*mobile-guard.sh" "$root/hooks/hooks.json" && ! grep -q "python3" "$root/hooks/hooks.json"'
check "hook is silent without python3"          'out="$(hook "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}")"; [ $? -eq 0 ] && [ -z "$out" ]'
check "hook ignores the name inside a file"     'out="$(hook "$QUOTED_CALL")"; [ $? -eq 0 ] && [ -z "$out" ]'
check "hook denies a tester without python3"    'hook "$TESTER_CALL" | grep -q "\"deny\".*python3 is missing"'
check "hook denies a tester when guard breaks"  'mkdir -p "$tmp/broken/karkhana"; echo "[1]" > "$tmp/broken/karkhana/mobile-claims.json"; [ "$(CLAUDE_CONFIG_DIR="$tmp/broken" decision $T a1 Bash "python3 $tool $U1 $run/layla see 01")" = deny ]'

# Typing: a pretend screen of text fields, so the check-and-complete step runs without a simulator.
cat > "$tmp/typing.py" <<'PY'
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1])
import phone
phone.time.sleep = lambda s: None
D = "\u2022"
bursts = []

def typing(text, fields, at, lose=0, show=lambda t: t, secure=False, limit=99):
    """Types text into field number `at`; the first burst loses its last keys. Returns (note, fields)."""
    raw, others = [""], list(fields)
    bursts.clear()
    def view():
        out = list(others)
        out[at] = D * len(raw[0]) if secure else show(raw[0])
        return out
    def keys(udid, t):
        raw[0] = (raw[0] + t)[:limit]
        bursts.append(t)
    phone.field_values = lambda udid: view()
    phone.axe_stdin = keys
    phone.clear_field = lambda udid: raw.__setitem__(0, "")
    before = view()
    raw[0] = text[:len(text) - lose][:limit]
    note = phone.complete_typing("u", text, before)
    return note, raw[0], view()

phone_format = lambda t: " ".join(x for x in (t[:3], t[3:6], t[6:]) if x)
def ok(name, cond):
    if not cond: sys.exit("typing case failed: " + name)

n, raw, f = typing("member@demo.test", ["", ""], 0, lose=10)
ok("lost keys are completed", raw == "member@demo.test" and n == "typed")
n, raw, f = typing("0501234567", [D * 8, ""], 1, show=phone_format)
ok("formatted field next to a password is left alone", raw == "0501234567" and f[0] == D * 8 and "field shows" in n)
n, raw, f = typing("1000", [D * 2, ""], 1, show=lambda t: f"{int(t):,}" if t else "")
ok("formatted amount is left alone", raw == "1000")
n, raw, f = typing("Secret12", [D * 8, ""], 1, lose=2, secure=True)
ok("second password is completed though the first is full", raw == "Secret12" and n == "typed")
ok("a short password is typed again in full", bursts == ["Secret12"])
n, raw, f = typing("aaaa", ["aa", ""], 1, lose=1)
ok("repeated letters", raw == "aaaa")
n, raw, f = typing("x" * 20, [""], 0, limit=5)
ok("a length limit is reported, not fought", raw == "xxxxx" and "field shows" in n and len(bursts) == 1)
n, raw, f = typing("abc", ["", ""], 0, lose=3)
ok("nothing typed is said", "nothing was typed" in n and raw == "")
PY
check "typing completes only its own field"     'python3 "$tmp/typing.py" "$root/scripts/mobile"'

check "phone.py refuses a folder outside a run" '! python3 "$tool" "$U1" /tmp/x see 01 2>/dev/null'
check "phone.py refuses a bad UDID"             '! python3 "$tool" not-a-udid "$run/layla" see 01 2>/dev/null'

printf 'REPORT\n- iPhone 17, Arabic\n- Issue one\n\nFINDINGS_JSON\n{"score": 5, "issues": [{"title": "Alert in English", "severity": "major", "screen": "Start", "screens": ["01"]}, {"title": "Small link", "severity": "minor", "screen": "Login", "screens": ["05"]}]}\n' > "$run/layla/reply.md"
printf 'REPORT\nno json here\n' > "$run/sam/reply.md"
check "summary builds"                          'python3 "$root/scripts/mobile/summarize.py" "$run" >/dev/null'
check "summary lists majors first"              'grep -n "\*\*major\*\*" "$run/SUMMARY.md" | head -1 | grep -q "Alert in English"'
check "summary splits report and findings"      '[ -f "$run/layla/report.md" ] && python3 -c "import json;assert json.load(open(\"$run/layla/findings.json\"))[\"score\"]==5"'
echo "boom" > "$run/.prepare-omar2.log"
printf 'REPORT\n- x\n\n**FINDINGS_JSON**\n```json\n{"score": 4, "issues": [{"title": "Fenced blocker", "severity": "blocker"}]}\n```\n' > "$run/omar/reply.md"
mkdir -p "$run/nul" "$run/str"
printf 'REPORT\nFINDINGS_JSON\n{"score": 4, "issues": null}\n' > "$run/nul/reply.md"
printf 'REPORT\nFINDINGS_JSON\n{"score": 4, "issues": ["Plain text issue"]}\n' > "$run/str/reply.md"
python3 "$root/scripts/mobile/summarize.py" "$run" >/dev/null
check "summary reads JSON in a code fence"      'grep -q "\*\*blocker\*\*.*Fenced blocker" "$run/SUMMARY.md"'
check "summary survives odd issue lists"        'grep -q "Plain text issue" "$run/SUMMARY.md" && grep -q "^| nul " "$run/SUMMARY.md"'
check "summary lists phones that failed"        'grep -q "omar2: the phone could not be prepared" "$run/SUMMARY.md"'
check "summary flags a reply without JSON"      'grep -q "sam: no FINDINGS_JSON" "$run/SUMMARY.md"'

if [ "$(uname -s)" = Darwin ]; then
app="$tmp/Fake.app"; mkdir -p "$app"
/usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string com.example.fake" -c "Add :UIDeviceFamily array" -c "Add :UIDeviceFamily:0 integer 1" "$app/Info.plist" >/dev/null
printf 'var a="https://api.example.com/v1"; var b="https://dev.example.com";var c="https://prod.example.menu-icon"; d="wss:\\/\\/RT.EXAMPLE.ORG";\n' > "$app/main.jsbundle"
  mkdir -p "$app/flutter_assets"; printf 'zz https://flutter.example.net zz' > "$app/flutter_assets/kernel_blob.bin"
info="$(bash "$root/scripts/mobile/sim.sh" check-app "$app")"
check "check-app reads bundle and family"       'grep -q "^FAMILY=iphone" <<<"$info" && grep -q "^BUNDLE=com.example.fake" <<<"$info"'
check "check-app lists hosts"                   'grep -q "api.example.com" <<<"$info"'
check "check-app stops on a prod host"          'bash "$root/scripts/mobile/sim.sh" check-app "$app" api.example.com >/dev/null; [ $? -eq 3 ]'
check "check-app passes without prod hosts"     'bash "$root/scripts/mobile/sim.sh" check-app "$app" other.example.com >/dev/null'
  check "check-app finds escaped upper-case hosts" 'bash "$root/scripts/mobile/sim.sh" check-app "$app" rt.example.org >/dev/null; [ $? -eq 3 ]'
  check "check-app searches Flutter kernel files" 'bash "$root/scripts/mobile/sim.sh" check-app "$app" flutter.example.net >/dev/null; [ $? -eq 3 ]'
  check "check-app finds a host glued to text"   'bash "$root/scripts/mobile/sim.sh" check-app "$app" prod.example.me >/dev/null; [ $? -eq 3 ]'
  cc() { bash "$root/scripts/mobile/sim.sh" check-app "$app" "$@" >/dev/null 2>&1; echo $?; }
  check "check-app cleans up typed prod hosts"   '[ "$(cc "https://api.example.com/v1/")$(cc "api.example.com/")$(cc " API.example.com ")$(cc "api.example.com,")$(cc "https://api.example.com:443")" = 33333 ]'
  check "check-app refuses what is not a host"   '[ "$(cc "production")$(cc "a.example.com,b.example.com")$(cc "")$(cc "*.example.com")" = 1111 ]'
  ln -s "$app" "$tmp/Link.app"
  check "check-app follows a linked app"         'bash "$root/scripts/mobile/sim.sh" check-app "$tmp/Link.app" api.example.com >/dev/null; [ $? -eq 3 ]'
  out="$tmp/Out.app"; mkdir -p "$out" "$tmp/outside"; cp "$app/Info.plist" "$out/"; cp "$app/main.jsbundle" "$tmp/outside/"; ln -s "$tmp/outside" "$out/js"
  check "check-app stops on links out of the app" '! bash "$root/scripts/mobile/sim.sh" check-app "$out" api.example.com >/dev/null 2>&1'
  sib="$tmp/Sib.app"; mkdir -p "$sib" "$sib-extra"; cp "$app/Info.plist" "$sib/"; ln -s "$sib-extra" "$sib/more"
  check "check-app stops on a link to a sibling" '! bash "$root/scripts/mobile/sim.sh" check-app "$sib" api.example.com >/dev/null 2>&1'
  inn="$tmp/In.app"; mkdir -p "$inn/a"; cp "$app/Info.plist" "$inn/"; ln -s a "$inn/b"
  check "check-app allows links inside the app"  'bash "$root/scripts/mobile/sim.sh" check-app "$inn" api.example.com >/dev/null'
  if [ "$(id -u)" -ne 0 ]; then
    lock="$tmp/Lock.app"; mkdir -p "$lock"; cp "$app/Info.plist" "$lock/"; echo x > "$lock/secret"; chmod 000 "$lock/secret"
    check "check-app stops on unreadable files"  'msg="$(bash "$root/scripts/mobile/sim.sh" check-app "$lock" api.example.com 2>&1)"; grep -q "production check is not complete" <<<"$msg"'
  fi
  bare="$tmp/Bare.app"; mkdir -p "$bare"; cp "$app/Info.plist" "$bare/"; /usr/libexec/PlistBuddy -c "Add :Note string none" "$bare/Info.plist" >/dev/null; plutil -convert binary1 "$bare/Info.plist"
  check "check-app works without any web host"   'bash "$root/scripts/mobile/sim.sh" check-app "$bare" api.example.com | grep -q "^PROD=$"'

  # A pretend xcrun: device choice, cleanup and the demo recorder without a simulator.
  fake="$tmp/fake"; mkdir -p "$fake"
  cat > "$fake/xcrun" <<'SH'
#!/usr/bin/env bash
case "$*" in
  "simctl list -j runtimes") echo '{"runtimes":[{"isAvailable":true,"identifier":"com.apple.CoreSimulator.SimRuntime.iOS-27-0","version":"27.0","supportedDeviceTypes":[{"name":"iPhone 18 Pro","identifier":"i18pro"},{"name":"iPhone 17","identifier":"i17"},{"name":"iPhone SE (3rd generation)","identifier":"se3"},{"name":"iPhone 11","identifier":"i11"},{"name":"iPad mini (A20 Pro)","identifier":"mini"},{"name":"iPad Pro 13-inch (M5)","identifier":"pro13"},{"name":"iPad Pro (12.9-inch) (4th generation)","identifier":"old"}]}]}' ;;
  "simctl list devices") echo "Karkhana-stuck (STUCK-1) (Booted)" ;;
  "simctl create"*) echo "$*" > "$FAKE_LOG"; exit 1 ;;
  "simctl delete"*) [ "$3" = GOOD-1 ] ;;
  *) exit 0 ;;
esac
SH
  printf '#!/bin/sh\nexit 0\n' > "$fake/axe"; chmod +x "$fake/xcrun" "$fake/axe"; export FAKE_LOG="$tmp/create.log"
  dev() { PATH="$fake:$PATH" bash "$root/scripts/mobile/sim.sh" device-type "$1" | cut -f1; }
  check "devices: an exact match wins"           '[ "$(dev "iPhone 17")" = i17 ]'
  check "devices: unknown gets the newest"       '[ "$(dev "iPhone 99")" = i18pro ]'
  check "devices: closest model is preferred"    '[ "$(dev "iPhone SE (4th generation)")$(dev "iPad Pro 13-inch (M9)")" = se3pro13 ]'
  check "devices: a Duo is never swapped"        '[ -z "$(dev "iPhone Duo")" ]'
  mkdir -p "$tmp/cl"; printf 'GOOD-1\nSTUCK-1\nGONE-1\n' > "$tmp/cl/.sims"
  check "cleanup keeps a phone it cannot delete" '! PATH="$fake:$PATH" bash "$root/scripts/mobile/sim.sh" cleanup "$tmp/cl" >/dev/null 2>&1; [ "$(cat "$tmp/cl/.sims")" = STUCK-1 ]'
  # One phone prepared with a pretend AXe that can or cannot read the screen.
  ready="$tmp/ready"; mkdir -p "$ready"; sed 's/; exit 1 ;;/; echo NEW-1 ;;/' "$fake/xcrun" > "$ready/xcrun"
  printf '#!/bin/sh\necho "$1" >> "$FAKE_AXE"\n[ "$AXE_OK" = 1 ] || exit 1\necho "[{\\"frame\\": {}}]"\n' > "$ready/axe"; chmod +x "$ready/xcrun" "$ready/axe"
  prep() { FAKE_AXE="$tmp/axe.log" AXE_OK="$1" KARKHANA_WAIT=0 PATH="$ready:$PATH" bash "$root/scripts/mobile/sim.sh" prepare "$tmp/prep$1" "$app" "$root/mobile/personas.json" sam 2>&1; }
  check "prepare hands over a readable phone"    'prep 1 | grep -q "^sam NEW-1 $tmp/prep1/sam "'
  check "prepare fails a phone AXe cannot read"  'out="$(prep 0)"; grep -q "^FAILED sam" <<<"$out" && [ ! -f "$tmp/prep0/sam/.tester" ]'
  # Readable only after the restart: the pretend xcrun notes the launch that follows it.
  again="$tmp/again"; mkdir -p "$again"; export LAUNCHES="$tmp/launches"; : > "$LAUNCHES"
  sed 's/^case "\$\*" in/[ "$2" = launch ] \&\& echo x >> "$LAUNCHES"\n&/' "$ready/xcrun" > "$again/xcrun"
  printf '#!/bin/sh\n[ "$(grep -c x "$LAUNCHES")" -ge 2 ] || exit 1\necho "[{\\"frame\\": {}}]"\n' > "$again/axe"; chmod +x "$again/xcrun" "$again/axe"
  check "prepare restarts an unreadable phone once" 'KARKHANA_WAIT=0 PATH="$again:$PATH" bash "$root/scripts/mobile/sim.sh" prepare "$tmp/prepa" "$app" "$root/mobile/personas.json" sam 2>&1 | grep -q "^sam NEW-1 " && [ "$(grep -c x "$LAUNCHES")" -eq 2 ]'
  printf '#!/bin/sh\necho broken >&2\nexit 1\n' > "$fake/axe-bad"; mkdir -p "$tmp/bad"; mv "$fake/axe-bad" "$tmp/bad/axe"; chmod +x "$tmp/bad/axe"
  check "phone.py says when the tool failed"     'out="$(PATH="$tmp/bad:$PATH" python3 "$tool" "$U1" "$run/layla" tap 1 2 2>&1)"; [ $? -ne 0 ] && grep -q "not done: tap" <<<"$out"'
  demo() { (cd "$tmp/demo" && PATH="$fake:$PATH" bash "$root/templates/record-mobile-demo.sh" "$app" "$@" 2>&1); }
  mkdir -p "$tmp/demo"
  check "mobile demo needs its steps file"       'out="$(demo)"; grep -q "demo.sh is missing" <<<"$out"'
  mkdir -p "$tmp/demo/mobile/e2e"; touch "$tmp/demo/mobile/e2e/demo.sh"
  check "mobile demo falls back to the newest"   'demo "iPhone 99" >/dev/null; grep -q "Karkhana-demo i18pro " "$FAKE_LOG"'
else
  echo "SKIP app, device and demo checks (macOS only)"
fi
check "personas: every set id exists"           'python3 -c "import json;d=json.load(open(\"$root/mobile/personas.json\"));ids={p[\"id\"] for p in d[\"personas\"]};assert all(i in ids for s in d[\"sets\"].values() for i in s)"'
check "personas: devices set has the iPhone Duo"  'python3 -c "import json;d=json.load(open(\"$root/mobile/personas.json\"));p={x[\"id\"]:x for x in d[\"personas\"]};assert {p[i].get(\"posture\") for i in d[\"sets\"][\"devices\"]}>={\"open\",\"closed\",\"tabletop\"}"'
check "personas: postures are valid"           'python3 -c "import json;d=json.load(open(\"$root/mobile/personas.json\"));assert all(x.get(\"posture\",\"open\") in (\"open\",\"closed\",\"tabletop\") for x in d[\"personas\"])"'
check "summary lists skipped testers"          'mkdir -p "$tmp/sk"; touch "$tmp/sk/.karkhana-mobile-run"; echo "iPhone Duo is not supported" > "$tmp/sk/.skipped-hana"; python3 "$root/scripts/mobile/summarize.py" "$tmp/sk" >/dev/null; grep -q "hana: skipped" "$tmp/sk/SUMMARY.md"'
check "house rules end with the iOS section"   '[ "$(grep "^## " "$root/house-rules.md" | tail -n 1)" = "## Mobile (iOS)" ]'
check "spec skill names the last house section" 'grep -q "ends with \`## Mobile (iOS)\`" "$root/skills/spec/SKILL.md"'
check "spec template has a Mobile App section" 'grep -q "^## Mobile App" "$root/templates/spec.md"'
check "new project copies the mobile demo"     'grep -q "record-mobile-demo.sh" "$root/skills/new/SKILL.md"'
check "mobile demo script is valid bash"       'bash -n "$root/templates/record-mobile-demo.sh"'
# The demo's own typing step, with a pretend field: keys() loses the last LOSE keys of the first burst.
demo_type() ( # demo_type <text> <lose> <plain|format|secure|at> ; prints the field, fails when the demo would stop
  f="$tmp/field"; : > "$f"; LAST_TAP=Email; UDID=x; lose="$2"; mode="$3"
  keys() { local t="$1"; if [ "$lose" -gt 0 ]; then t="${t:0:$((${#t} - lose))}"; lose=0; fi
    if [ "$mode" = at ]; then t="$(printf '%s' "$t" | tr -d @)"; fi; printf '%s' "$t" >> "$f"; }
  axe() { if [ "$1" = key ]; then : > "$f"; fi; }
  pause() { :; }
  field_value() { python3 -c 'import sys
t=open(sys.argv[1]).read(); m=sys.argv[2]
out={"secure":"\u2022"*len(t),"format":" ".join(x for x in (t[:3],t[3:6],t[6:]) if x)}.get(m,t)
sys.stdout.buffer.write(out.encode())' "$f" "$mode"; }
  eval "$(sed -n '/^type_text() {/,/^}/p' "$root/templates/record-mobile-demo.sh")"
  type_text "$1" 2>/dev/null && cat "$f"
)
check "demo typing completes lost keys"        '[ "$(demo_type member@demo.test 9 plain)" = member@demo.test ]'
check "demo typing retypes a short password"   '[ "$(demo_type Secret12 2 secure)" = Secret12 ]'
check "demo typing accepts a formatted number" '[ "$(demo_type 0501234567 0 format)" = 0501234567 ]'
check "demo typing stops when a key never comes" '! demo_type member@demo.test 0 at >/dev/null'
check "demo has the sheet helper"              'grep -q "^close_system_sheet()" "$root/templates/record-mobile-demo.sh"'
check "mobile demo refuses a wrong app path"   'out=$(cd "$tmp" && bash "$root/templates/record-mobile-demo.sh" "$tmp" 2>&1); echo "$out" | grep -q "Not an app bundle"'
check "critic checks the mobile summary"       'grep -q "mobile-tests/\*/SUMMARY.md" "$root/agents/critic.md"'
check "mobile doctor ends with READY or MISSING" 'bash "$root/scripts/mobile/doctor.sh" | tail -n 1 | grep -Eq "^(READY|MISSING:)"'

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
