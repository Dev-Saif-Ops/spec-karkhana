---
name: spec
description: Run the Karkhana intake and write the project spec into CLAUDE.md, asking the owner every open question with options. Use after /karkhana:new and before any build.
disable-model-invocation: true
---

You are writing the spec for a Karkhana project. The spec is the most important part: every build later is only as good as this file. Expect this to take several sessions; that is normal.

Inputs:
- `./CLAUDE.md` (the spec template, created by `/karkhana:new`)
- Questions: `${CLAUDE_PLUGIN_ROOT}/templates/intake-questions.md`
- A finished example to learn the style from: `${CLAUDE_PLUGIN_ROOT}/examples/community-library/spec.md`
- Any brief, document or notes the owner gives you

How to run it:
1. Read the owner's material first. Fill what it already answers.
2. Ask the remaining questions in small rounds (3 to 5 at a time), grouped by topic. Each question has 2 to 4 options; mark one "(Recommended)" with a one-line reason based on common practice.
3. Write answers into `CLAUDE.md` as you go:
   - User Roles: one line per route, `/role/route - Ability to ... [rule]`. The bracket holds the business rule: who owns it, what is refused, what resets, what is mandatory.
   - Sample Data: exact Excel column headers and a few made-up rows. Never real people, phone numbers or passwords.
   - Storage Buckets: access, mime types, max size.
   - Additional Notes: only `question -> answer` lines.
4. Replace the `{{House rules: ...}}` placeholder line with the text of `${CLAUDE_PLUGIN_ROOT}/house-rules.md` below its first line (an HTML comment), unchanged. It starts at `## Working Methodology`, keeps its credit line, and ends with `## Mobile (iOS)`. Leave the `## Lessons` section above it as it is.
5. Remove stack rows the project does not need. Any added tool gets a reason in Additional Notes. Delete the whole `## Mobile App` section if the owner wants no mobile app; otherwise fill its bundle id, screens and flows.
6. Finish only when no `{{` placeholder and no open question remains. Search the file for `{{` to prove it.
7. Final spec check, before you ask for approval. Skip it when `docs/LOGS.md` already has a `Spec check:` line and the spec has not changed since. Start a fresh subagent that has not seen this conversation. Give it only the path of `CLAUDE.md` and this brief: "You will build this project from this file alone. Read all of it, change nothing. List every point where you would have to guess: missing edge cases, who may do what, what happens when something fails or is empty, rules that contradict each other. Skip what the file already answers. Most important first, at most 20, each with the line it is about and what you would guess." If you cannot start a subagent, reread the whole file from the top yourself with the same brief.
   - Drop any point the file does answer. Ask the owner the rest as in step 2, with the guess as one of the options, and write each answer into the role line, section or Additional Notes it belongs to.
   - If any answer changed the spec, run the check once more. Two checks at most; then settle what is left with the owner yourself.
   - Repeat step 6, then append `Spec check: <YYYY-MM-DD>, <n> questions asked, all answered` to `docs/LOGS.md`.
8. Show the owner a summary table (roles, route count, entities, buckets, notes count, questions from the spec check) and ask for approval with AskUserQuestion (`Approve the spec` or `Change something`). On `Change something`: make the change, repeat step 6, then ask for approval again; repeat the spec check only after a large change. Do not build anything.
9. Only after the owner approves, append `Spec approved: <YYYY-MM-DD>` to `docs/LOGS.md`. The builds check for this line. The next step is `/karkhana:build v1`.
