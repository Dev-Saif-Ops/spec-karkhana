# Changelog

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
