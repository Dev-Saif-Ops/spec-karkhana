---
name: build
description: Build one Karkhana version (v1, v2 or v3) from the approved CLAUDE.md spec. Later versions review earlier ones first. Use only after the owner approved the spec.
argument-hint: v1 | v2 | v3
disable-model-invocation: true
---

Build version `$ARGUMENTS` of this Karkhana project. Run from the project root (the folder with the approved `CLAUDE.md`).

## Before you start
- `$ARGUMENTS` must be `v1`, `v2` or `v3`. Otherwise stop and ask.
- `CLAUDE.md` must contain no `{{` placeholder and `docs/LOGS.md` must have a `Spec approved` line. If not, stop and point to `/karkhana:spec`.
- Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh"`. This is the first step that needs these tools; setup and the spec do not. If the last line is not `READY`, show what is missing and help install it one tool at a time: show the exact command, say what it does, and run it only after the user agrees. Docker Desktop or OrbStack are apps the user installs themselves; give the link and wait. If Docker is installed but stopped (`docker-running`), just ask the user to open OrbStack or Docker Desktop. After Node.js is installed, Karkhana's helper tools start only in a new session; the build itself does not need them. Continue only when the doctor shows `READY`.
- For `v2`, `./v1` must exist with a recording in `v1/docs/demo/` and a `Critic: PASS` line in `v1/docs/LOGS.md`. For `v3`, both `./v1` and `./v2` must meet these checks. If not, stop and say which is missing.
- If `./$ARGUMENTS` already has code, stop and ask whether to continue that build or start over. Never delete it on your own.
- Recommended models: v1 on the strongest general model, v2 and v3 on a different model, so the versions really differ. If the current session looks like the same model as the previous version, mention it once, then continue.

## Set up the version folder
Create `./$ARGUMENTS/` and copy into it:
- `CLAUDE.md` (unchanged)
- From `./karkhana/`: `docker-compose.yml`, `Dockerfile.dev`, `env.example` as both `.env.example` and `.env`, `playwright.demo.config.ts`, `record-demo.sh` (then `chmod +x`), `gitignore` as `.gitignore`, `prettierignore` as `.prettierignore`
- In `docker-compose.yml` set `{{project}}` and `{{version}}`, and pin every image `{{tag}}` (also in `Dockerfile.dev`) to an exact current version you have checked exists.
- In `.env` only (never `.env.example`), replace `JWT_SECRET` with a fresh random value, for example from `openssl rand -base64 48`.
- Run `git init` in the version folder. Follow the spec's Git row for the AI co-author trailer. Never push from a build.
- All versions use the same ports, so only one runs at a time: stop the others with `docker compose stop` in their folders.

From here on, work only inside `./$ARGUMENTS/`. Earlier version folders are read-only.

## Review first (v2 and v3 only)
Before writing any code, study the earlier versions: their code, tests, docs and demo recordings. Write `./$ARGUMENTS/docs/REVIEW.md` with four tables:
1. Keep: what each earlier version does best, with file paths.
2. Missing: spec lines an earlier version did not cover.
3. Broken: real defects, with steps to reproduce.
4. Better: what this version will do differently, and why.
Only after `REVIEW.md` is written, start building. This version must be the best of what came before plus the fixes, not a copy.

## The build
- Build every route, rule, upload, bucket and note in `CLAUDE.md`. Nothing is optional.
- UI: clean, calm and easy for a first-time user. Icons and visual cues first, short text second.
- If the project spec names a reference project for look and structure, follow it.
- Everything runs locally: `docker compose up -d` and `bun run seed`. No cloud services.
- `package.json` sets `private`, `engines` and `packageManager` (house rules: Dependencies).
- Define these `package.json` scripts: `dev`, `db:migrate`, `seed`, `typecheck`, `lint`, `test`, `e2e`. `dev` runs Next.js on Node: `node node_modules/next/dist/bin/next dev --hostname 0.0.0.0 --port 3000` (on Bun's Node shim, server packages such as ExcelJS and the S3 client fail to load). Commit `bun.lock` (the app container installs with `--frozen-lockfile`). Run `bun install` on the host too, because seed, tests and e2e run on the host, then `bunx playwright install chromium` once.
- Follow every house rule in `CLAUDE.md`, including Known Traps. Rules that name a tool the spec does not use (for example Supabase or Sentry) apply only if the spec adds it.
- After a mistake worth not repeating, add a line starting `Lesson:` to `docs/LOGS.md`. Keep this version's `CLAUDE.md` identical to the approved spec.
- After you add a new route folder, run `docker compose restart app`: the dev server in the container does not always see new folders on macOS. Edits to existing files reload by themselves.
- If `bun install` in the container seems stuck (no progress for minutes), run `docker compose restart app`.
- Write `e2e/demo.spec.ts`: one Playwright test that walks the full story across every role on the seeded data, at a pace a person can follow.
- Stuck or unsure? Ask the owner with 2 to 4 options and mark the recommended one.

## Mobile app (only if the spec has a `## Mobile App` section)
- Also run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mobile/doctor.sh"`; it must end with `READY` (macOS, Xcode, an iOS runtime, AXe) and show CocoaPods as `OK` (`expo prebuild` needs it to make the Xcode workspace; if missing, offer `brew install cocoapods` and run it only with the owner's OK).
- The version folder's full path may contain only letters, digits and `. _ - /` (no spaces): the mobile testers' guard refuses other paths. If it does not, stop and ask the owner to move or rename the project folder. This is the Docker exception in house rules: the iOS app builds and runs on the Mac.
- Copy `record-mobile-demo.sh` from `./karkhana/` into the version folder too (then `chmod +x`). Projects made before mobile support do not have it there: copy it from `${CLAUDE_PLUGIN_ROOT}/templates/` instead.
- Create the app in `./$ARGUMENTS/mobile/` with `bunx create-expo-app@<exact version> mobile --template blank-typescript`, then:
  - Delete what the template adds that does not belong to the project: `mobile/.claude/` (it turns on an Expo plugin for Claude Code), `mobile/AGENTS.md` (it recommends EAS cloud builds; Karkhana builds locally) and the template's `mobile/LICENSE`.
  - Add Expo Router: `bunx expo install expo-router react-native-screens react-native-safe-area-context expo-linking expo-constants expo-status-bar`, set `"main": "expo-router/entry"` in `mobile/package.json`, delete `App.tsx` and `index.ts`, add `"scheme"` and the `expo-router` plugin to `app.json`, and put the screens in `mobile/src/app/`.
  - Add `"types": ["jest"]` to `mobile/tsconfig.json`, or `typecheck` fails on the tests.
  - If `lint` crashes inside `eslint-config-expo`, pin `eslint` to the newest 9.x (the config does not support 10 yet).
`create-expo-app` writes `~` ranges: rewrite `mobile/package.json` to the exact installed versions (no `^` or `~`), like the web app, and reinstall. Set the bundle id from the spec in `app.json`.
- Login from the app: the same login API returns the session token in the JSON body for the app, which keeps it in expo-secure-store and sends it as `Authorization: Bearer <token>`. Every API route accepts the web cookie or this header with the same session and role checks; tests cover both.
- The app reads the API address from `EXPO_PUBLIC_API_URL` (`http://localhost:3000` in `mobile/.env`), never a hard-coded or production host.
- Build every screen in `### Mobile screens`, with the same rules and roles as the web app, through the same API. Give every control an accessibility label: the testers and the demo find them by label.
- `mobile/package.json` scripts: `typecheck`, `lint`, `test` (Jest + React Native Testing Library).
- Release build for the simulator, with build files inside `mobile/` and git-ignored (`ios/`, `build/`):
  `cd mobile && export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 && bunx expo prebuild --platform ios --clean && xcodebuild -workspace ios/<App>.xcworkspace -scheme <App> -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath build CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build`. The app is `mobile/build/Build/Products/Release-iphonesimulator/<App>.app`. It is signed ad hoc on purpose: an unsigned build (`CODE_SIGNING_ALLOWED=NO`) has no entitlements, so the Keychain (expo-secure-store) fails at login. Check `codesign -d -v <App>.app` shows it is signed and that the binary holds `application-identifier` (`strings <App>.app/<App> | grep application-identifier`). CocoaPods fails with an `ASCII-8BIT` error when `LANG` is empty, hence the export. Tell the owner the first build takes 10 to 30 minutes and about 6 GB (Pods, the CocoaPods cache and Xcode's build files); check at least 8 GB is free first. After a good build, delete `mobile/build/Build/Intermediates.noindex`, `mobile/build/ModuleCache.noindex` and `mobile/build/SDKExplicitPrecompiledModules` (about 3 GB, rebuilt when needed); the `.app` stays.
- Write `mobile/e2e/demo.sh`: the mobile story as steps (`tap "<label>"`, `type_text "..."`, `see "<label>"`, `swipe_up`, `close_system_sheet`), described at the top of `record-mobile-demo.sh`. After a login, once the next screen shows, call `close_system_sheet`: iOS's "Save Password?" sheet takes the next tap. Demo accounts only.
- Run the mobile test: follow `${CLAUDE_PLUGIN_ROOT}/skills/mobile-test/SKILL.md` with that `.app`, the set the spec names, prod hosts: none (local only), results in `./$ARGUMENTS/docs/mobile-tests/`, and the spec's mobile flows as the goal. Fix every confirmed blocker and major, rebuild, and run it again until none is open, or the owner accepts one in writing in `docs/LOGS.md`.

## Finish
Move into `./$ARGUMENTS/` first; the next two commands run inside the version folder.
1. Follow `${CLAUDE_PLUGIN_ROOT}/skills/record/SKILL.md` (the `/karkhana:record` steps) to save the demo video to `docs/demo/`. With a mobile app it records the mobile demo too.
2. Follow `${CLAUDE_PLUGIN_ROOT}/skills/done/SKILL.md` (the `/karkhana:done` steps) and fix everything until the critic says PASS.
3. Report to the owner: what was built, the checklist result, the critic verdict, and where the video is.
4. If `docs/LOGS.md` has `Lesson:` lines, show them and ask the owner whether to add them to `## Lessons` in the root `CLAUDE.md`, so the next version starts with them. Add only the ones the owner approves.
