#!/usr/bin/env python3
"""PreToolUse guard for Karkhana mobile testers (agent type "karkhana:mobile-tester").
Started by mobile-guard.sh, which denies the call if this script fails.

Every other agent and the main session pass through untouched (no output).
For a mobile tester:
- Bash: allowed only as the exact line
      python3 <plugin>/scripts/mobile/phone.py <UDID> <OUT> <action> [args]
  matched character by character: no shell operators, globs, braces, variables,
  environment prefixes or other interpreters. OUT must be a persona folder of an
  ACTIVE run (the run's .sims lists the UDID and OUT/.tester names the same UDID).
  The first allowed call claims that phone for the tester (its agent_id); a tester
  keeps one phone for good, and a phone claimed by one tester is denied to the others.
  Allowed calls skip the permission prompt.
- Read: allowed only for files inside the tester's own claimed OUT folder and the
  plugin's mobile/brief.md (so testers can look at their screenshots without a prompt).
- Write, Edit, NotebookEdit and anything else that reaches this hook: denied.
Claims: ${CLAUDE_CONFIG_DIR:-~/.claude}/karkhana/mobile-claims.json. Log: <run folder>/.guard.log.
"""
import fcntl, json, os, re, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOL = str(ROOT / "scripts" / "mobile" / "phone.py")
# The skill writes the path from ${CLAUDE_PLUGIN_ROOT}, which may not be the resolved path.
TOOLS = {TOOL, str(Path(__file__).parent.parent / "scripts" / "mobile" / "phone.py")}
if os.environ.get("CLAUDE_PLUGIN_ROOT"):
    TOOLS.add(str(Path(os.environ["CLAUDE_PLUGIN_ROOT"]) / "scripts" / "mobile" / "phone.py"))
BRIEF = (ROOT / "mobile" / "brief.md").resolve()
TESTER_TYPES = {"karkhana:mobile-tester", "mobile-tester"}
CONFIG = Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude")
CLAIMS = CONFIG / "karkhana" / "mobile-claims.json"

UDID = r"[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}"
SAFE_PATH = r"/[A-Za-z0-9._/-]+"
NUM = r"-?[0-9]{1,5}"
ARGS = {
    "see": r" [0-9]{2,3}",
    "tap": rf" {NUM} {NUM}",
    "long-press": rf" {NUM} {NUM}",
    "swipe": rf" {NUM} {NUM} {NUM} {NUM}",
    "scroll": r" (?:up|down)",
    "back": r"(?: right)?", "enter": r"", "relaunch": r"",
    "fold": r" (?:closed|tabletop|open)",
    # Text to type: single quotes (no quote inside), or double quotes without $ ` \ "
    "type": r""" (?:'[^'\n]*'|"[^"$`\\\n]*")""",
}
LINE = re.compile(rf"^python3 (?:{'|'.join(re.escape(t) for t in sorted(TOOLS))}) ({UDID}) ({SAFE_PATH}) "
                  rf"({'|'.join(re.escape(a) for a in ARGS)})(.*)$", re.S)


def decide(kind, reason):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse", "permissionDecision": kind, "permissionDecisionReason": reason}}))
    sys.exit(0)


def log(run_dir, line):
    try:
        with open(Path(run_dir) / ".guard.log", "a") as f:
            f.write(time.strftime("%H:%M:%S ") + line + "\n")
    except OSError:
        pass


def claims_update(agent_id, udid=None, out=None):
    """Returns the claim of agent_id, creating it from udid/out when given and free."""
    CLAIMS.parent.mkdir(parents=True, exist_ok=True)
    with open(CLAIMS, "a+") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        f.seek(0)
        try:
            claims = json.loads(f.read() or "{}")
        except json.JSONDecodeError:
            claims = {}
        mine = claims.get(agent_id)
        if mine is None and udid:
            if any(c["udid"] == udid or c["out"] == out for c in claims.values()):
                return None, "that phone or folder belongs to another tester"
            mine = claims[agent_id] = {"udid": udid, "out": out, "since": int(time.time())}
            # Forget claims older than two days so the file stays small.
            claims = {k: v for k, v in claims.items() if time.time() - v.get("since", 0) < 172800}
            f.seek(0); f.truncate(); f.write(json.dumps(claims))
        return mine, None


def check_bash(cmd, agent_id):
    m = LINE.match(cmd.strip())
    if not m:
        return None, f"only the TOOL line `python3 {TOOL} <UDID> <OUT> <action>` is allowed, exactly as given"
    udid, out, action, rest = m.groups()
    if not re.fullmatch(ARGS[action], rest):
        return None, f"wrong arguments for {action}"
    outp = Path(out)
    run_dir = outp.parent
    if ".." in outp.parts or not (run_dir / ".karkhana-mobile-run").is_file():
        return None, "OUT is not a persona folder of a Karkhana mobile run"
    sims = run_dir / ".sims"
    tester = outp / ".tester"
    if not sims.is_file() or udid not in sims.read_text().split():
        return run_dir, "that phone is not part of an active run"
    if not tester.is_file() or tester.read_text().split()[1:3] != [udid, out]:
        return run_dir, "that folder does not belong to that phone"
    mine, reason = claims_update(agent_id, udid, out)
    if reason:
        return run_dir, reason
    if mine["udid"] != udid or mine["out"] != out:
        return run_dir, "use only your own phone and folder from the TOOL line"
    return run_dir, None


def check_read(path, agent_id):
    if not path:
        return "no file given"
    p = Path(path).resolve()
    if p == BRIEF:
        return None
    mine, _ = claims_update(agent_id)
    if mine and Path(mine["out"]).resolve() in p.parents:
        return None
    return "a tester may read only the brief and its own screenshots"


def main():
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        sys.exit(0)
    agent = str(data.get("agent_type") or "")
    if agent not in TESTER_TYPES:
        sys.exit(0)  # not a mobile tester: no opinion
    agent_id = str(data.get("agent_id") or "")
    if not agent_id:
        decide("deny", "Karkhana mobile tester without an agent id")
    tool = data.get("tool_name", "")
    tin = data.get("tool_input") or {}
    if tool == "Bash":
        cmd = str(tin.get("command", ""))
        run_dir, reason = check_bash(cmd, agent_id)
        if run_dir:
            log(run_dir, f"{agent_id} {'ALLOW' if not reason else 'DENY ' + reason}: {cmd[:160]}")
        if reason:
            decide("deny", "Karkhana mobile tester: " + reason)
        decide("allow", "Karkhana mobile tester tool on its own phone")
    if tool == "Read":
        reason = check_read(str(tin.get("file_path", "")), agent_id)
        if reason:
            decide("deny", "Karkhana mobile tester: " + reason)
        decide("allow", "Karkhana mobile tester reading its own screenshots")
    decide("deny", f"Karkhana mobile tester may not use {tool}; return the report as text")


if __name__ == "__main__":
    main()
