---
name: mobile-test
description: Test an iOS app with AI testers, each one a different person on a different iPhone or iPad simulator (language, right-to-left, dark mode, text size, contrast), and get one summary of real problems with screenshots. Works on any existing app folder or built .app, or inside a Karkhana project. Runs on this Mac only.
argument-hint: "[app folder or path/to/App.app] [quick | standard | full | devices | all]"
disable-model-invocation: true
---

You run a Karkhana mobile test. Several AI testers each get their own iOS Simulator, set up as a different person, and use the app like a real user. You prepare everything, start the testers, check their findings against the screenshots, and hand the owner one summary. Speak the owner's language; keep commands and paths unchanged. Explain each step in plain words.

Paths:
- ROOT = `${CLAUDE_PLUGIN_ROOT}`
- Check: `bash "ROOT/scripts/mobile/doctor.sh"`
- Simulators: `bash "ROOT/scripts/mobile/sim.sh" check-app | prepare | cleanup`
- Personas: `ROOT/mobile/personas.json`; tester brief: `ROOT/mobile/brief.md`
- Summary: `python3 "ROOT/scripts/mobile/summarize.py" <run folder>`

Arguments given: `$ARGUMENTS`. A folder or `.app` path, and optionally `quick` (3 testers, default), `standard` (6), `full` (12), `devices` (12) or `all` (see step 4).

## 1. Check the Mac
Run the doctor. Show its table. If the last line is not `READY`, help fix each missing item one at a time, with the exact command and the owner's OK (Xcode is installed by the owner from the App Store; give the link and wait). Stop until it says `READY`. Android is not supported yet; say so if the owner asks.

## 2. Find the app
- A path ending in `.app` that contains `Info.plist`: use it as is. It must be a simulator build.
- Otherwise find the project in the given folder (default: current folder), in this order: `ios/*.xcworkspace` or `ios/*.xcodeproj` (React Native or Expo with native folders), `app.json` with `expo` and no `ios/` folder (Expo), `pubspec.yaml` (Flutter), `*.xcworkspace` / `*.xcodeproj` (native iOS).
- Inside a Karkhana project version folder (`v1`, `v2`, `v3` with `CLAUDE.md`), use that version's app.

APP NAME: a short lower-case name for the app using only letters, digits and `-` (for example `my-app`). BASE = `~/karkhana-mobile-tests/<APP NAME>` (inside a Karkhana project: `<version>/docs/mobile-tests`).

Building: tell the owner it takes 5 to 30 minutes and about 3 to 10 GB of disk, and ask before starting. Build a **Release** build for the simulator (no dev server needed), with Xcode's build files in `BASE/build`, outside the owner's repo:
- Xcode project (RN, Expo with `ios/`, native): `xcodebuild -workspace <ws> -scheme <app scheme> -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath BASE/build CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build` (use `-project` when there is no workspace; run `pod install` in `ios/` first only if `Pods/` is missing, with the owner's OK). Run it in the background and wait for it to finish.
- Expo without `ios/`: `npx expo prebuild --platform ios` changes the project; ask first. Or ask the owner for a simulator `.app` from EAS built with a non-development profile (for example `preview`) that has `"ios": {"simulator": true}` in `eas.json`. A `development` profile builds a dev client that only shows the Expo launcher and needs Metro, so testers would test the launcher, not the app.
- Flutter: release builds do not run on the simulator; use `flutter build ios --simulator --debug` (the app is `build/ios/iphonesimulator/Runner.app`). This writes to the project's own `build/` folder, which Flutter projects ignore in git; say so. Debug builds are slower.
If a build fails, show the last 30 lines of the log, explain them in plain words, and fix only with the owner's OK. Never change signing, bundle id or versions.

## 3. Safety check (never test against production)
Run `sim.sh check-app <App.app>`. Show the hosts that look like the app's own servers (its own domains, API, auth, payments), not libraries such as google, firebase, mozilla or w3. Minified code can glue text to a host (`dev.example.menu` is `dev.example.me` plus `nu`). Ask the owner to type their production hosts (for example `api.example.com`, `prod.example.com`), including any not shown; suggest the likely ones. Then run `sim.sh check-app <App.app> <prod hosts...>`; separate several hosts with spaces. It searches every file of the app for each host as text, any case. Exit 3: STOP, the app contains a production host. Explain how to build it against a test or dev server, and do not go on. Any other non-zero exit: show the error and stop.

An empty `PROD=` is not proof on its own. The search cannot see a host that is built from parts, encoded, or fetched at run time, and a short host (up to 15 characters) in a native Swift app may sit inside the code. So always confirm the address the app really uses: with the source, search it (code, `.env*`, `app.json`, `eas.json`, `.xcconfig`, plists) for the API base URL of this build and show the owner the file and line; with only an `.app`, ask the owner to confirm which server it was built for. If that address is production, or nobody can say, STOP.

If the owner says there is no production server yet, write that down in the summary.

Then ask, in one AskUserQuestion card, the test limits:
- What may testers do: `Guest only (Recommended)`: no sign-up, login, orders or payments; `Test account`: the owner gives a test login that works only on the test server, and the rule "never pay, never order for real" still holds.
- What should each tester try to do (the goal)? Offer the main flows you found (screens, tabs, the spec's flows) and `Explore like a new user (Recommended)`.

## 4. Choose the testers and say the cost
Read `personas.json`. Show the chosen set as a table (name, language, device, theme, text size). If `FAMILY=iphone`, say that iPad personas use an iPhone instead, because an iPhone-only app runs in compatibility mode on iPad.
Sets: `quick` (3), `standard` (6), `full` (12), `devices` (one tester per device: newest iPhones, a small iPhone SE, three iPads and the foldable iPhone Duo open, closed and half open), `all` (every persona). If the owner names devices, pick or add personas for them. The iPhone Duo needs an iOS runtime that supports it: if `doctor.sh` shows `iPhone Duo` as `NO`, say the Duo testers will be skipped unless the owner installs a newer iOS runtime (Xcode > Settings > Components, about 8 GB; ask first). Another missing device is replaced by the closest model the runtime supports, the newest first; the `prepare` line names the device really used.

Parallel: `sim.sh slots` says how many phones this Mac runs at once (about one per 5 GB of memory, 2 to 6); call it SLOTS. Say the cost plainly: each tester uses about 90,000 tokens (about 20 actions with screenshots) and takes 2 to 3 minutes; SLOTS testers run at a time, so 12 testers on a 16 GB Mac (3 at a time) take about 4 rounds. Ask `Start the test?` with `Start` and `Cancel`.

## 5. Prepare the phones
Results folder: RESULTS = `BASE/<YYYY-MM-DD-HHMM>` (inside a Karkhana project, make sure `docs/mobile-tests/` is in that version's `.gitignore`). Outside a Karkhana project nothing in the owner's repo changes. Use the absolute path (no `~`); it may contain only letters, digits and `. _ - /`, or the guard refuses the testers.

Run `bash "ROOT/scripts/mobile/sim.sh" prepare <RESULTS> <App.app> "ROOT/mobile/personas.json" <ids of the first batch of up to SLOTS>`. It can take 2 to 5 minutes for a batch: use a 10 minute timeout. Each output line is `<id> <UDID> <OUT> <device>`. A `FAILED` line names its log; show it and skip that tester. A `SKIPPED` line says why (for example a device the runtime does not support); write it in the summary's Run problems and go on.

## 6. Start the testers (batches of SLOTS)
For each prepared phone, start one subagent of type `karkhana:mobile-tester` in the background, all of the batch in the same message, each with this prompt (fill in the values):

```
Brief: read ROOT/mobile/brief.md first and follow it exactly.
TOOL: python3 ROOT/scripts/mobile/phone.py <UDID> <OUT>
Screenshot numbering starts at 01.
App: <app name>, bundle id <bundle>.
Persona: <name>, <profile>. Phone: <device>, language <lang>, theme <theme>, text size <text_size><, increased contrast>.
<Only for an iPhone Duo:> The phone starts <posture>. Use `fold closed`, `fold tabletop` and `fold open` at least twice during the test, in the middle of a task.
Goal: <goal>
Limits: <limits from step 3>. Never pay, never place a real order, never message or call real people, never type real personal data.
Return the REPORT and FINDINGS_JSON as described in the brief.
```

A guard (`hooks/mobile-guard.sh` and `.py`) lets each tester run only its own TOOL line, exactly as written, and read only the brief and its own screenshots, without permission prompts. It blocks every other command, all other reads and all file writes. Never edit the TOOL line (no `~`, no extra words). Its log is `<RESULTS>/.guard.log`. If a tester reports a denied call, tell the owner which rule it hit.

When a tester finishes, save its whole reply, unchanged, to `<OUT>/reply.md` with the Write tool. If it did not finish in about 15 minutes, stop it and note "did not finish". After a batch, run `sim.sh cleanup <RESULTS>` for that batch only when the next batch needs the memory; then prepare and start the next batch.

## 7. Check the findings yourself
Run `summarize.py <RESULTS>`. Then, for every blocker and major issue, open its screenshots with the Read tool and decide: confirmed, or not confirmed (the screenshot does not show it). Append a `## Checked by the session` section to `SUMMARY.md` with one line per checked issue. Findings marked unsure stay for the owner.

Known limits to say in the report when they show up: non-Latin text (Arabic, Urdu, Hindi) may not type into some apps, so those checks are "not tested: typing"; testers that share one test account see each other's records.

## 8. Clean up and report
- `bash "ROOT/scripts/mobile/sim.sh" cleanup <RESULTS>` and confirm no simulator of this run remains (`xcrun simctl list devices | grep Karkhana-`). Use `cleanup-all` only when no other session is running a Karkhana mobile test: it deletes every `Karkhana-*` simulator.
- Show the owner, in at most 10 lines: testers and devices, the confirmed blockers and majors, where `SUMMARY.md` and the screenshots are, and one way to check a finding themselves (open the named screenshot).
- Nothing is pushed, posted or filed anywhere. Offer to draft GitHub issues only if the owner asks.

## Never
- Never run against a production backend, never use real personal data, payments or real orders.
- Never let a tester run anything but its TOOL line; never work around the guard.
- Never report a finding as confirmed without looking at its screenshot.
- Never leave simulators behind.
