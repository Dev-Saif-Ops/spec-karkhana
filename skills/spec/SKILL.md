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
4. Replace the `{{House rules: ...}}` placeholder line with the text of `${CLAUDE_PLUGIN_ROOT}/house-rules.md` below its first line (an HTML comment), unchanged. It starts at `## Working Methodology`, keeps its credit line, and ends with `## Mobile (Android)`. Leave the `## Lessons` section above it as it is.
5. Remove stack rows the project does not need. Any added tool gets a reason in Additional Notes.
6. Finish only when no `{{` placeholder and no open question remains. Search the file for `{{` to prove it.
7. Show the owner a summary table (roles, route count, entities, buckets, notes count) and ask for approval with AskUserQuestion (`Approve the spec` or `Change something`). Do not build anything.
8. Only after the owner approves, append `Spec approved: <YYYY-MM-DD>` to `docs/LOGS.md`. The builds check for this line. The next step is `/karkhana:build v1`.
