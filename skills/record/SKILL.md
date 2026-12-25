---
name: record
description: Record the end-to-end demo video of the current Karkhana version into docs/demo/. Use inside a version folder (v1, v2 or v3) once e2e/demo.spec.ts exists.
disable-model-invocation: true
---

Record the demo for the version folder you are in.

1. Check you are inside a version folder: `CLAUDE.md`, `record-demo.sh`, `playwright.demo.config.ts` and `e2e/demo.spec.ts` must exist. If not, say which is missing and stop.
2. Make sure the stack is up: `docker compose up -d`, and wait for health.
3. Run `./record-demo.sh`. It seeds the demo data first and sets `KARKHANA_DEMO=1`, so `e2e/demo.spec.ts` can add short viewing pauses when it is set. Pauses are only for the viewer: every step still waits on what is visible, never on a fixed delay alone (house rules: Testing).
4. If it fails, read the Playwright output, fix the demo test or the app, and run it again. Do not fake or edit the video.
5. Mobile app (only if the spec has a `## Mobile App` section): run `./record-mobile-demo.sh mobile/build/Build/Products/Release-iphonesimulator/<App>.app`. It seeds, uses a fresh simulator, runs `mobile/e2e/demo.sh` while recording, saves `docs/demo/mobile-demo-<date>.mp4` and deletes the simulator. A failed step leaves no video: fix the step or the app and run it again. `see` checks the screen's accessibility tree, so look at the frames too.
6. Open the saved file path in your report, with its length and size. Watch at least the first and last frames with a screenshot if a tool for that is available, and confirm they show the real app.
