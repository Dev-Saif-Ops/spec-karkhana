# Changelog

## 0.4.0 - 2026-12-25
Mobile testing for iOS (beta), inspired by mobile-agent-testers by Pierre Raffalli. Beta: the guard was tested in a real plugin install and AI testers ran on simulators, but not yet both in one run. Not tested: iPhone Duo and iPads.

- `/karkhana:mobile-test`: builds an existing iOS app for the simulator (React Native, Expo, Flutter, native) or takes a `.app`, refuses to run when it finds a host the owner marks as production in the app (hosts stored as text; the skill also checks the API address in the source or with the owner), and runs AI testers in parallel (as many as the Mac's memory allows), each on its own simulator as a different person (language and right-to-left, dark mode, text size, contrast).
- `agents/mobile-tester.md` (Sonnet) and `mobile/brief.md`: testers return their report as text; the session saves it and builds `SUMMARY.md`, then checks every blocker and major on its screenshots.
- `mobile/personas.json`: 16 personas in quick (3), standard (6), full (12), devices (12: one per device, newest iPhones, iPhone SE, three iPads, iPhone Duo open, closed and tabletop) and all sets, led by Arabic, Urdu and Hindi users. iPad personas use an iPhone for iPhone-only apps.
- iPhone Duo: testers start in a hinge posture and fold the phone during the test (`fold closed|tabletop|open`). A device the installed iOS runtime does not support is skipped with the reason; the Duo is never swapped for another phone.
- Phones run in parallel: `sim.sh slots` picks how many at once from the Mac's memory (about one per 5 GB, 2 to 6).
- New Karkhana projects can have an iOS app (Stack M: Expo in `mobile/`, run on the Mac's simulator, the Docker exception in house rules). The spec gets a `## Mobile App` section and intake questions; `/karkhana:build` builds it, runs `/karkhana:mobile-test` and fixes blockers and majors; `/karkhana:record` records the mobile demo with `record-mobile-demo.sh`; the done checklist and the critic check the mobile run and video.
- `/karkhana:spec`: a final spec check before approval. A fresh reader that saw only the spec lists every point it would have to guess; the owner answers them, then approves. Idea from Choudhary Abdullah's workflow.
- House rules: new `## Mobile (iOS)` section (Karkhana lines). Updated after Choudhary Abdullah's newer rules: before and after screenshots, recheck findings before reporting them, comments only for quirks and reasons, Title Case also for placeholders, tabs and toast titles.
- `hooks/mobile-guard.sh` and `.py`: silent and without any extra tools for everyone else (it needs only bash); each tester may run only its own phone tool line, exactly as given, on one phone of an active run that it keeps for good, and read only the brief and its own screenshots, with no permission prompts; every other command, read and write is denied.
- `scripts/mobile/`: `doctor.sh`, `sim.sh` (dedicated simulators, cleaned up after), `phone.py` (no Pillow needed), `summarize.py`. Tests in `tests/mobile-test.sh`, also run in CI.
- Android is not supported yet.

## 0.3.1 - 2026-12-10
Docker and the other build tools are needed only from the first build.

- Setup and the tour say plainly that installing, setup and the spec need nothing extra; Docker, Bun, Node.js and git are needed from `v1` on.
- Setup only shows the computer check and no longer offers to install tools. The build step checks the tools first and helps install anything missing, one at a time, with the user's OK.
- `/karkhana:start` mentions the build tools just before the first build. README updated to match.
- The memory section did not change, so running `/karkhana:setup` again after this update is optional.

## 0.3.0 - 2026-12-07
New house rules by Choudhary Abdullah (https://github.com/choudharyabdullah), used and adapted with his permission.

- `house-rules.md` is now based on his rules: working methodology, agent workflow, git, coding, backend, data and operations, frontend and design, and mobile (Android). Karkhana's own lines (critic gate, start from zero, docs with code, known traps, lessons inside a version folder go to `docs/LOGS.md`, bcrypt.js and jose when there is no auth provider) are marked `(Karkhana)`.
- Adapted for Karkhana: plain characters only, Supabase and Sentry rules apply only when a project uses them, deployment rules apply once a project leaves the local machine, money in the smallest currency unit, British English unless the spec says otherwise.
- Spec template: a `## Lessons` section above the house rules, and Server Components by default.
- Build: `package.json` sets `private`, `engines` and `packageManager`; lessons go to `docs/LOGS.md` and, with the owner's OK, to the root spec.
- Done checklist: security, access and accessibility checks. Critic: breaking a security, auth, privacy or database rule that can leak or lose data is BLOCKING.

## 0.2.0 - 2026-12-03
Beginner install and onboarding, plus fixes from the first full end-to-end demo.

- `/karkhana:setup`: a short tour (what Karkhana is, phases, outputs, what done means), a computer check, the exact memory text, then Allow or Cancel. Allow backs up and updates `~/.claude/CLAUDE.md`; `/karkhana:setup remove` undoes it.
- `/karkhana:start`: one guided path for beginners that finds where a project stands, runs the next step and asks before moving on.
- `scripts/setup.sh` (the same tour in a plain terminal), `scripts/doctor.sh`, `scripts/karkhana-memory.sh`.
- SessionStart hook: reminds Claude to offer setup until it is done, and to offer a refresh after an update; otherwise silent.
- README: install by asking Claude, HTTPS fallback, restart note, instructions for Claude.
- Docker: `pgsty/minio` and `pgsty/mc` images (the `minio/*` images are gone), `Dockerfile.dev` so Next.js runs on Node, compose project name per version, one version at a time.
- Build: computer check first, `Spec approved` line required, random `JWT_SECRET`, `git init`, `.prettierignore`, Node dev script, restart notes.
- House rules: headings fit under the spec's Working Methodology, plus Known traps (React Compiler with forms, ShadCN setup, version peers).
- Done: the critic box is ticked only after the critic replies; fallback when the critic agent type is not loaded yet.
- Record: seeds first and sets `KARKHANA_DEMO=1`.
- Example spec: members and loans sample data, open questions answered.

## 0.1.0 - 2026-12-01
- First public version: house rules, spec template and intake questions, `/karkhana:new`, `spec`, `build`, `record`, `done`, `compare`, critic agent, local Docker stack templates, Playwright demo recording, Community Library example spec.
