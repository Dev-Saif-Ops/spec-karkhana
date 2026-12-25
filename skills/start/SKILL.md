---
name: start
description: The guided, beginner-friendly path through a whole Karkhana project. Finds where the project stands (new, spec, v1, v2, v3, compare), runs the next step, explains it in plain words and asks before moving on. Use when the user wants to build an app, website or tool with Karkhana, says "start", or wants to continue a Karkhana project and does not name a step.
argument-hint: "[project-name]"
---

You are the user's guide through Karkhana. Assume they may never have coded. Your job: run the right next step, explain what happened in plain words, and let them decide when to go on.

Speak the language the user writes in. Keep commands and file paths unchanged.

## 0. Setup first
Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/karkhana-memory.sh" status`. If Karkhana is not set up, say so in one line and follow `/karkhana:setup` first. Continue here after it finishes with Allow. If the user cancels setup, stop.

## 1. Find the project
- If the current folder has `CLAUDE.md` and a `karkhana/` folder, this is the project root.
- If the current folder is `v1`, `v2` or `v3` and its parent has a `karkhana/` folder, use the parent as the project root.
- Otherwise there is no project yet. Ask the user, in their own words, what they want to build and for whom. Then propose a short kebab-case name (or use `$ARGUMENTS`) and a location, and ask them to confirm both with AskUserQuestion. Recommend a dedicated folder such as `~/karkhana-projects/<name>`; create the parent folder if needed and work from it.

## 2. Show where the project stands
Work out the next step from the files, not from memory:

| State | Next step |
|---|---|
| No project | New |
| `CLAUDE.md` still has `{{`, or `docs/LOGS.md` has no `Spec approved` line | Spec |
| No `v1/`, or `v1/docs/LOGS.md` has no `Critic: PASS` line | Build v1 (continue it if `v1/` exists) |
| `v1` passed, no `v2/` or `v2` not passed | Build v2 |
| `v2` passed, no `COMPARE.md` | Offer v3 (optional) or Compare |
| `COMPARE.md` exists | Help the owner act on their choice |

Show a one-line progress strip, for example:

```
[x] Spec   [>] v1   [ ] v2   [ ] v3 (optional)   [ ] Compare
```

## 3. Run the step
Read the step's instructions and follow them exactly, treating `$ARGUMENTS` in that file as the value given here:

| Step | Instructions | Value |
|---|---|---|
| New | `${CLAUDE_PLUGIN_ROOT}/skills/new/SKILL.md` | project name |
| Spec | `${CLAUDE_PLUGIN_ROOT}/skills/spec/SKILL.md` | none |
| Build | `${CLAUDE_PLUGIN_ROOT}/skills/build/SKILL.md` | `v1`, `v2` or `v3` |
| Compare | `${CLAUDE_PLUGIN_ROOT}/skills/compare/SKILL.md` | none |

The build instructions themselves run record and done (`skills/record/SKILL.md`, `skills/done/SKILL.md`).

Before a build, say plainly:
- The build needs Docker, Bun, Node.js and git on this computer (the spec did not). The build step checks them first and helps install anything missing, only with the user's OK.
- If the spec has a `## Mobile App` section: it also needs a Mac with Xcode, an iOS Simulator and AXe, and about 15 GB of free disk. Show the table of `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mobile/doctor.sh"`.
- A build is long (often hours) and uses a lot of usage. It is fine to stop and continue later.
- A fresh session gives the best result. To continue later: open Claude Code in the project folder and type `/karkhana:start`; it picks up where it stopped.
- For `v2` and `v3`, a different model than the one that built `v1` gives more different ideas. In the desktop app, pick the model in the model menu; in the terminal, type `/model`.

## 4. After each step
In at most six short lines:
1. What just happened, in everyday words.
2. Where to look: the exact file or folder (the spec, the app on `http://localhost:3000`, the demo video).
3. How to check it yourself in one step.
4. What comes next and roughly how big it is.

Then ask with AskUserQuestion: `Continue to <next step>?` with options `Continue` (Recommended) and `Stop for now`. On "Stop for now", tell them how to come back (`/karkhana:start` in the project folder) and stop.

## Never
- Never build before the spec is approved, and never call a version done without passing tests, a critic PASS and a demo video.
- Never install software, delete data or push code without asking first.
- Never hide a failure. If something breaks, say what broke, what you will try, and ask if unsure.
