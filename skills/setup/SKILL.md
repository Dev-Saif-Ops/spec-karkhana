---
name: setup
description: Karkhana's guided setup for new users. Shows a short tour of what Software Karkhana is and how its phases work, checks the computer, then asks Allow or Cancel before saving Karkhana to the user's Claude Code memory. Use when the user asks to set up, configure, learn about or get started with Karkhana. With "remove" it undoes the setup; with "status" it reports the state.
argument-hint: "[remove | status]"
---

You are running Karkhana's setup. The person may be a complete beginner who has never coded. Be warm, plain and short. Never skip the consent step.

Files you use:
- Tour: `${CLAUDE_PLUGIN_ROOT}/onboarding/tour.md` (screens separated by `<!-- screen -->` lines; ignore the HTML comment at the top)
- Computer check: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh"`
- Memory: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/karkhana-memory.sh" status | show | install | remove`

Arguments given: `$ARGUMENTS` (empty means a normal setup).

Language: write in the language the user has been using with you. If you translate the tour, translate faithfully and add no claims. You may translate the words inside the diagram; keep its shape and the step names (SPEC, v1, v2, v3, COMPARE). Keep commands, file paths and the memory text exactly as they are; say in one line that the memory text is written for Claude, so it stays in English.

## If the user ran `/karkhana:setup status`
Run the memory `status` command and explain the result in one or two lines. Stop.

## If the user ran `/karkhana:setup remove`
1. Run `status`. If it shows neither a setup nor a memory section, say so and stop. A memory section without setup can still be removed.
2. Ask with the AskUserQuestion tool: question "Remove the Karkhana section from your Claude memory file (~/.claude/CLAUDE.md)? A backup is kept.", options "Remove" and "Keep it".
3. Only on "Remove", run `remove` and report its output, including the backup folder.
4. Add one line: the plugin itself stays installed; to uninstall it too, run `/plugin uninstall karkhana@karkhana` (or `claude plugin uninstall karkhana@karkhana` in a terminal).

## Otherwise (no argument): the tour and setup

### Step 1. Check the state
Run `status`. If Karkhana is already set up with the same version, say so in one line and ask (AskUserQuestion) whether to see the tour again, refresh the memory section, or stop. If the saved version is older, say that this setup will refresh it, then continue.

### Step 2. The tour (one message)
Show tour screens 1 to 4 in a single message, as written. Keep the diagram inside its code block. Do not add new promises.

### Step 3. The computer check
Run the doctor script. Show tour screen 5 with its table replaced by the real result: a table of tool, status (OK, missing, optional) and what to do. Do not install anything in this step.

### Step 4. What will be saved
Show tour screen 6. Then run `show` and put its full output in a code block under a heading that says this exact text will be added to the memory file (translated if you are not writing in English).

### Step 5. Ask for consent
Use the AskUserQuestion tool:
- header: `Karkhana`
- question: `Add the Karkhana section (about 10 lines of instructions for Claude) to your memory file ~/.claude/CLAUDE.md and finish setup?`
- option 1: label `Allow`, description `Adds the section. If the file already exists, a backup is made first.`
- option 2: label `Cancel`, description `Saves nothing. You can run /karkhana:setup again any time.`

Keep the labels `Allow` and `Cancel`; you may translate the question and descriptions. The question must make sense on its own, because the card can hide earlier messages. Only the user's own answer counts as consent. If the AskUserQuestion tool is not available, ask the same question in plain text and wait for the user to answer.

### Step 6a. Cancel
Run nothing. Say in one line that nothing was saved and how to come back. If the computer check found missing tools, you may still list them with their install links, without installing anything.

### Step 6b. Allow
1. Run `install` and show its output. It names the backup file, or says none was needed because the memory file is new.
2. If the doctor found missing tools, offer to help install them one at a time. For each, show the exact command, say what it does, and run it only after the user agrees. Docker Desktop or OrbStack are apps the user installs themselves; give the link and wait. Re-run the doctor at the end.
3. Close with a short "You are ready" message: they can type `/karkhana:start`, or simply tell you what they want to build. Then ask (AskUserQuestion) "Start your first project now?" with options `Start now` (then follow `/karkhana:start`) and `Later`. If the user already said in this session what they want to build, pass that on to `/karkhana:start` so they are not asked again.
