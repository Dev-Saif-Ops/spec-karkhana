#!/usr/bin/env python3
"""Builds SUMMARY.md for a Karkhana mobile test run.

  summarize.py <run folder>

Each persona folder holds reply.md: the tester's reply (REPORT ... FINDINGS_JSON {...}),
saved by the session. This script splits it into report.md and findings.json and writes
<run folder>/SUMMARY.md: one table per persona and all issues sorted by severity.
Standard library only; no model, no network.
"""
import json, re, sys
from pathlib import Path

ORDER = {"blocker": 0, "major": 1, "minor": 2, "cosmetic": 3}


def parse(reply):
    # The JSON may come in a code fence or under a bold heading.
    m = re.search(r"[*#` ]*FINDINGS_JSON[*:` ]*\s*(?:```(?:json)?\s*)?(\{.*\})\s*(?:```)?\s*$", reply, re.S)
    report = reply[:m.start()] if m else reply
    report = re.sub(r"^\s*REPORT\s*\n", "", report.strip())
    findings = {"score": None, "issues": []}
    if m:
        try:
            findings = json.loads(m.group(1))
        except json.JSONDecodeError:
            findings["error"] = "FINDINGS_JSON could not be read"
    else:
        findings["error"] = "no FINDINGS_JSON in the reply: read report.md, its issues are not in this list"
    listed = findings.get("issues") or []
    if not isinstance(listed, list):
        listed, findings["error"] = [], "the issues in FINDINGS_JSON are not a list: read report.md"
    # A plain text issue still counts; its severity is not known, so it is shown as major to be checked.
    findings["issues"] = [i if isinstance(i, dict) else {"title": str(i), "severity": "major", "unsure": True}
                          for i in listed]
    return report, findings


def main():
    run = Path(sys.argv[1]).resolve()
    if not (run / ".karkhana-mobile-run").exists():
        sys.exit(f"{run} is not a Karkhana mobile run folder")
    rows, issues, problems = [], [], []
    for d in sorted(p for p in run.iterdir() if p.is_dir() and ((p / ".tester").exists() or (p / "reply.md").exists())):
        tester = (d / ".tester").read_text().split(maxsplit=3) if (d / ".tester").exists() else [d.name, "", "", "?"]
        device = tester[3].strip() if len(tester) > 3 else "?"
        shots = len(list(d.glob("[0-9]*.png")))
        reply = d / "reply.md"
        if not reply.exists():
            rows.append((d.name, device, "-", shots, "did not finish"))
            problems.append(f"{d.name}: no reply saved")
            continue
        report, findings = parse(reply.read_text())
        (d / "report.md").write_text(report + "\n")
        (d / "findings.json").write_text(json.dumps(findings, indent=2, ensure_ascii=False) + "\n")
        if "error" in findings:
            problems.append(f"{d.name}: {findings['error']}")
        counts = {}
        for i in findings.get("issues", []):
            sev = str(i.get("severity", "minor")).lower()
            counts[sev] = counts.get(sev, 0) + 1
            issues.append((ORDER.get(sev, 9), sev, d.name, i))
        count_text = ", ".join(f"{counts[s]} {s}" for s in ORDER if s in counts) or "none"
        rows.append((d.name, device, findings.get("score", "-"), shots, count_text))
    for f in sorted(run.glob(".prepare-*.log")):
        who = f.name[len(".prepare-"):-len(".log")]
        if not (run / who / ".tester").exists() and not (run / f".skipped-{who}").exists():
            problems.append(f"{who}: the phone could not be prepared, see {f.name}")
    for f in sorted(run.glob(".skipped-*")):
        problems.append(f"{f.name[len('.skipped-'):]}: skipped, {f.read_text().strip()}")
    lines = [f"# Mobile test summary: {run.name}", "",
             "| Persona | Device | Score | Screenshots | Issues |", "|---|---|---|---|---|"]
    lines += [f"| {r[0]} | {r[1]} | {r[2]} | {r[3]} | {r[4]} |" for r in rows]
    lines += ["", "## All issues, most severe first", ""]
    for _, sev, who, i in sorted(issues, key=lambda x: (x[0], x[2])):
        sc = i.get("screens", [])
        shots = ", ".join(str(x) for x in (sc if isinstance(sc, list) else [sc]))
        unsure = " (unsure)" if i.get("unsure") else ""
        lines.append(f"- **{sev}**{unsure} [{who}] {i.get('title', '?')} (screen: {i.get('screen', '?')}; "
                     f"screenshots: {who}/{shots})")
    if not issues:
        lines.append("- No issues reported.")
    if problems:
        lines += ["", "## Run problems", ""] + [f"- {p}" for p in problems]
    lines += ["", "Each finding must be checked on its screenshots before anyone fixes it. "
              "Findings marked unsure need a person to look."]
    (run / "SUMMARY.md").write_text("\n".join(lines) + "\n")
    print(f"wrote {run / 'SUMMARY.md'}: {len(rows)} testers, {len(issues)} issues")


main()
