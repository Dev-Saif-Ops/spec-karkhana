---
name: record
description: Record the end-to-end demo video of the current Karkhana version into docs/demo/. Use inside a version folder (v1, v2 or v3) once e2e/demo.spec.ts exists.
disable-model-invocation: true
---

Record the demo for the version folder you are in.

1. Check you are inside a version folder: `CLAUDE.md`, `record-demo.sh`, `playwright.demo.config.ts` and `e2e/demo.spec.ts` must exist. If not, say which is missing and stop.
2. Make sure the stack is up and seeded: `docker compose up -d`, wait for health, then `bun run seed`.
3. Run `./record-demo.sh`.
4. If it fails, read the Playwright output, fix the demo test or the app, and run it again. Do not fake or edit the video.
5. Open the saved file path in your report, with its length and size. Watch at least the first and last frames with a screenshot if a tool for that is available, and confirm they show the real app.
