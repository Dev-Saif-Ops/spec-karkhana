#!/usr/bin/env python3
# The screen reading below (walk() and the element list in see()) is adapted from
# scripts/ios/screen.py of mobile-agent-testers, Copyright (c) 2026 Pierre Raffalli,
# MIT License, https://github.com/pierridotite/mobile-agent-testers (full text in THIRD-PARTY.md)
"""Karkhana mobile tester tool: one iOS Simulator, one results folder.

Parallel safe: every call names its simulator (UDID) and its own results folder (OUT).
The screen size is kept in OUT/.size; temp files are unique per call. Python standard
library only; images are resized with macOS `sips`, the screen is read with `axe`.

  phone.py UDID OUT see NN
  phone.py UDID OUT tap X Y | long-press X Y | swipe X1 Y1 X2 Y2 | scroll down|up
  phone.py UDID OUT back [right] | enter | type "text" | relaunch | fold closed|tabletop|open (iPhone Duo)
"""
import json, os, re, subprocess, sys, tempfile, time
from pathlib import Path

UDID_RE = re.compile(r"^[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}$")


def run(*a, data=None, timeout=90):
    try:
        return subprocess.run(list(a), capture_output=True, text=True, input=data, timeout=timeout)
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(a, 124, "", "timed out")


FAILED = []  # AXe calls that failed, so the last line never says "done" for them


def axe(udid, *a):
    r = run("axe", *a, "--udid", udid)
    if r.returncode and "automation session" in (r.stderr + r.stdout):
        time.sleep(3)  # the first AXe call on a fresh simulator can time out: retry once
        r = run("axe", *a, "--udid", udid)
    if r.returncode:
        FAILED.append(a[0])
        print("failed: " + (r.stderr or r.stdout)[-300:])
    return r


def axe_stdin(udid, text):
    # Text goes in on stdin: an argument starting with "-" would be read as an option.
    r = run("axe", "type", "--stdin", "--layout", "us", "--udid", udid, data=text)
    if r.returncode:
        print("failed: " + (r.stderr or r.stdout)[-300:])
    return r


def field_values(udid):
    """The value of every text field on screen, always in the same order."""
    r = run("axe", "describe-ui", "--udid", udid)
    try:
        tree = json.loads(r.stdout)
    except ValueError:
        return []
    out, stack = [], list(tree if isinstance(tree, list) else [tree])
    while stack:
        n = stack.pop()
        if isinstance(n, dict):
            kind = str(n.get("type") or "")
            if "Field" in kind or kind in ("TextArea", "TextView") or n.get("role") == "AXTextField":
                out.append(str(n.get("AXValue") or ""))
            stack.extend(n.get("children") or [])
    return out


def clear_field(udid):
    axe(udid, "key-combo", "--modifiers", "227", "--key", "4")   # select all
    axe(udid, "key", "42")                                       # delete


def complete_typing(udid, text, before):
    """iOS sometimes drops keys of a fast burst: check the field and type what is missing.

    Only the one field that changed since `before` is looked at, never another field on the screen.
    Returns a note for the tester. When the field holds something else (the app formats a phone
    number, say) nothing more is typed, so the tool never spoils a correct value.
    """
    now = field_values(udid)
    changed = [i for i, v in enumerate(now) if v != before[i]] if len(now) == len(before) else []
    if len(now) == len(before) and not changed:
        return "nothing was typed: tap the field first, then type again"
    if len(changed) != 1:
        return "typed, but the tool could not tell which field took it"
    at, last = changed[0], None
    for _ in range(3):
        v = now[at]
        dots = bool(v) and set(v) == {"\u2022"}
        if v == text or (dots and len(v) == len(text)):
            return "typed"
        if v == last:
            break  # typing more changed nothing: the app limits or formats this field
        last = v
        if dots and len(v) < len(text):
            # A password: which keys were lost cannot be seen, so type all of it again.
            clear_field(udid)
            missing = text
        elif v and text.startswith(v):
            missing = text[len(v):]
        else:
            break
        axe_stdin(udid, missing)
        time.sleep(0.5 + 0.03 * len(missing))
        now = field_values(udid)
        if len(now) != len(before):
            return "typed, but the screen changed while typing"
    if now[at] == text or (set(now[at]) == {"\u2022"} and len(now[at]) == len(text)):
        return "typed"
    return f'typed, but the field shows "{now[at][:60]}" (formatted or limited by the app, or lost keys)'


def pixels(png):
    out = run("sips", "-g", "pixelWidth", "-g", "pixelHeight", str(png)).stdout
    w = int(re.search(r"pixelWidth: (\d+)", out).group(1))
    h = int(re.search(r"pixelHeight: (\d+)", out).group(1))
    return w, h


def walk(n, acc):
    if isinstance(n, list):
        for c in n:
            walk(c, acc)
        return
    if not isinstance(n, dict):
        return
    f = n.get("frame") or {}
    label = (n.get("AXLabel") or n.get("title") or "").strip()
    value = str(n.get("AXValue") or "").strip()
    kind = (n.get("type") or n.get("role_description") or "").strip()
    if f and (label or value or "Field" in kind or kind in ("Button", "TextArea")):
        acc.append((kind, label, value, f))
    walk(n.get("children") or [], acc)


def see(udid, out, nn):
    if not re.fullmatch(r"[0-9]{2,3}", nn):
        sys.exit("see needs a number such as 01")
    fd, raw = tempfile.mkstemp(prefix=".raw-", suffix=".png", dir=out)
    os.close(fd)
    shot = run("xcrun", "simctl", "io", udid, "screenshot", "--type=png", raw)
    if shot.returncode or os.path.getsize(raw) == 0:
        os.unlink(raw)
        sys.exit("screenshot failed: is the simulator still running? " + (shot.stderr or "")[-200:])
    try:
        tree = json.loads(axe(udid, "describe-ui").stdout or "[]")
    except json.JSONDecodeError:
        tree = []
    pw, ph = pixels(raw)
    root = tree[0] if isinstance(tree, list) and tree else tree
    wpt = int((root.get("frame") or {}).get("width", 0)) if isinstance(root, dict) else 0
    size_file = out / ".size"
    if not (wpt >= 300 and pw % wpt == 0):
        # No app frame (system alert, home screen): reuse the last width, else guess the scale
        # (iPads are 2x, iPhones 3x, except a few older 2x phones).
        wpt = int(size_file.read_text().split()[0]) if size_file.exists() else (pw // 2 if pw >= 1500 else pw // 3)
    scale = pw / wpt
    w, h = round(pw / scale), round(ph / scale)
    size_file.write_text(f"{w} {h}")
    png = out / f"{nn}.png"
    run("sips", "-z", str(h), str(w), raw, "--out", str(png))
    os.unlink(raw)
    print(f"screenshot: {png} ({w}x{h} points; positions on the image are positions to tap)")
    els, seen, small, unnamed = [], set(), [], 0
    walk(tree, els)
    for kind, label, value, f in els:
        if kind in ("Application", "Window", "ScrollBar") or f.get("width", 0) <= 0:
            continue
        cx, cy = round(f["x"] + f["width"] / 2), round(f["y"] + f["height"] / 2)
        if not (0 <= cx <= w and 0 <= cy <= h) or (label, value, cx, cy) in seen:
            continue
        seen.add((label, value, cx, cy))
        is_btn = kind in ("Button", "Link", "Switch", "Cell", "Tab")
        name = "field" if ("Field" in kind or kind == "TextArea") else ("button" if is_btn else "text")
        extra = f' value "{value[:40]}"' if value and value != label else ""
        print(f'- {name} "{(label or value)[:70]}"{extra} centre=({cx},{cy})')
        if is_btn and not label:
            unnamed += 1
        if is_btn and (f["width"] < 44 or f["height"] < 44):
            small.append((label or "?")[:30])
    if unnamed or small:
        print(f"accessibility: {unnamed} control(s) with no name; "
              f"{len(small)} touch target(s) under 44 pt: {', '.join(small[:6])}")
    bundle = (out / ".bundle").read_text().strip() if (out / ".bundle").exists() else ""
    if bundle and bundle not in run("xcrun", "simctl", "spawn", udid, "launchctl", "list").stdout:
        print("WARNING: the app is not running (crashed or closed).")


def size(out):
    p = out / ".size"
    return tuple(int(v) for v in p.read_text().split()) if p.exists() else (390, 844)


def num(v):
    if not re.fullmatch(r"-?[0-9]{1,5}", v):
        sys.exit(f"not a number: {v}")
    return v


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    udid, out, action, args = sys.argv[1], Path(sys.argv[2]), sys.argv[3], sys.argv[4:]
    if not UDID_RE.match(udid):
        sys.exit("bad UDID")
    if not out.is_absolute() or not (out.parent / ".karkhana-mobile-run").exists():
        sys.exit("OUT must be a persona folder inside a Karkhana mobile run folder")
    out.mkdir(exist_ok=True)
    if action == "see":
        return see(udid, out, args[0] if args else "")
    w, h = size(out)
    if action == "tap":
        axe(udid, "tap", "-x", num(args[0]), "-y", num(args[1]))
    elif action == "long-press":
        axe(udid, "touch", "-x", num(args[0]), "-y", num(args[1]), "--down", "--up", "--delay", "1")
    elif action == "swipe":
        a = [num(v) for v in args[:4]]
        axe(udid, "swipe", "--start-x", a[0], "--start-y", a[1], "--end-x", a[2], "--end-y", a[3], "--duration", "0.5")
    elif action == "scroll":
        x, a, b = w // 2, h * 3 // 4, h // 4
        if args and args[0] == "up":
            a, b = b, a
        axe(udid, "swipe", "--start-x", str(x), "--start-y", str(a), "--end-x", str(x), "--end-y", str(b), "--duration", "0.5")
    elif action == "back":
        # A mirrored (right-to-left) app goes back with a swipe from the right edge.
        if args not in ([], ["right"]):
            sys.exit("back takes nothing, or right for a mirrored app")
        edge = "swipe-from-right-edge" if args else "swipe-from-left-edge"
        axe(udid, "gesture", edge, "--screen-width", str(w), "--screen-height", str(h))
    elif action == "enter":
        axe(udid, "key", "40")
    elif action == "type":
        clear_field(udid)
        text = " ".join(args)
        before = field_values(udid)
        # Latin text is typed key by key with US key positions: some apps ignore a hardware paste,
        # and "@" or "-" fail on an Arabic or Urdu layout. Other scripts (Arabic, Urdu, Hindi) are pasted,
        # because the simulator's hardware keyboard turns them into Latin letters.
        r = axe_stdin(udid, text) if text.isascii() else None
        if r is None or r.returncode:
            run("xcrun", "simctl", "pbcopy", udid, data=text)
            axe(udid, "key-combo", "--modifiers", "227", "--key", "25")  # paste as a last resort
            print("pasted, because " + ("this text has no US keys" if r is None else "the keys failed")
                  + ": check it on the next screenshot.")
        else:
            time.sleep(0.5 + 0.03 * len(text))  # axe returns before iOS has taken every key
            print(complete_typing(udid, text, before) + ": check it on the next screenshot.")
    elif action == "relaunch":
        bundle = (out / ".bundle").read_text().strip()
        run("xcrun", "simctl", "terminate", udid, bundle)
        time.sleep(1)
        run("xcrun", "simctl", "launch", udid, bundle)
        time.sleep(5)
    elif action == "fold":
        # iPhone Duo only: move the hinge, then the next "see" shows the screen that is now active.
        if len(args) != 1 or args[0] not in ("closed", "tabletop", "open"):
            sys.exit("fold needs closed, tabletop or open")
        r = axe(udid, "hinge", "set", args[0])
        if r.returncode:
            sys.exit("fold works only on an iPhone Duo: " + (r.stderr or "")[-200:])
        (out / ".size").unlink(missing_ok=True)
        time.sleep(2)
    else:
        sys.exit(f"unknown action: {action}")
    if FAILED:
        sys.exit(f"not done: {action} (the tool failed, this is not an app bug; try once more)")
    time.sleep(1)
    print(f"done: {action} {' '.join(args)}")


if __name__ == "__main__":
    main()
