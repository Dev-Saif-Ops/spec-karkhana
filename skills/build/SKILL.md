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
- Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh"`. If the last line is not `READY`, show what is missing, help install it with the user's OK, and continue only when it is `READY`.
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

## Finish
Move into `./$ARGUMENTS/` first; the next two commands run inside the version folder.
1. Follow `${CLAUDE_PLUGIN_ROOT}/skills/record/SKILL.md` (the `/karkhana:record` steps) to save the demo video to `docs/demo/`.
2. Follow `${CLAUDE_PLUGIN_ROOT}/skills/done/SKILL.md` (the `/karkhana:done` steps) and fix everything until the critic says PASS.
3. Report to the owner: what was built, the checklist result, the critic verdict, and where the video is.
4. If `docs/LOGS.md` has `Lesson:` lines, show them and ask the owner whether to add them to `## Lessons` in the root `CLAUDE.md`, so the next version starts with them. Add only the ones the owner approves.
