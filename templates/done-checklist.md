# Done Checklist

A version is done only when every box is ticked with proof (command output, file path or screenshot).

## Runs from zero
- [ ] `docker compose down -v && rm -rf .data && mkdir -p .data/postgres .data/minio && docker compose up -d` starts Postgres, MinIO and the app
- [ ] `bun run seed` loads all Sample Data without errors
- [ ] App opens on `http://localhost:3000`

## Code quality
- [ ] `bun run typecheck` passes
- [ ] `bun run lint` passes
- [ ] `bun run test` passes (unit + API)
- [ ] `bun run e2e` passes (Playwright, every role)
- [ ] No `^` or `~` in `package.json`; no secrets in git; `.env.example` complete

## Spec coverage
- [ ] Every route in CLAUDE.md User Roles exists and does what its line says
- [ ] Every bracket rule has a test (ownership, fail-entirely uploads, mandatory remarks, resets, cascades)
- [ ] Every Additional Notes answer is implemented
- [ ] Every bulk upload accepts the Sample Data Excel and rejects a broken one with row errors
- [ ] Every bucket enforces its mime types and max size

## Real browser
- [ ] Each role's main flow checked in a real browser, desktop and mobile width
- [ ] Empty, loading and error states seen for at least one list, one form and one upload
- [ ] No console errors on any route

## Delivery
- [ ] `docs/demo/` holds the end-to-end recording on demo data
- [ ] `README.md`, `docs/LOGS.md`, `docs/DESIGN.md` match the code
- [ ] Independent critic verdict: PASS (recorded in `docs/LOGS.md`). Ticked only by /karkhana:done step 7, after the critic replied; never by the builder
- [ ] Short learning note for the owner (in their chosen language), with how to verify
