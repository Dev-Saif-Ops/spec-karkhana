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
- [ ] No `^` or `~` in `package.json`; it sets `private`, `engines` and `packageManager`; no secrets in git; `.env.example` complete
- [ ] No `any`, `@ts-ignore` or `@ts-expect-error`; no disabled lint rules or skipped tests

## Spec coverage
- [ ] Every route in CLAUDE.md User Roles exists and does what its line says
- [ ] Every bracket rule has a test (ownership, fail-entirely uploads, mandatory remarks, resets, cascades)
- [ ] Every Additional Notes answer is implemented
- [ ] Every bulk upload accepts the Sample Data Excel and rejects a broken one with row errors
- [ ] Every bucket enforces its mime types (checked by content) and max size

## Security and access
- [ ] Tests prove each role is blocked from every route and action it must not reach, and from other users' records
- [ ] Session and role are checked inside every API route; errors never send raw messages or stack traces
- [ ] Responses send HSTS, `nosniff` and `Referrer-Policy`; login and password reset are rate-limited
- [ ] Personal data stays out of URLs and logs

## Real browser
- [ ] Each role's main flow checked in a real browser, desktop and mobile width
- [ ] Empty, loading and error states seen for at least one list, one form and one upload
- [ ] No console errors on any route
- [ ] Keyboard reaches every action; focus ring visible; icon-only buttons have `aria-label`; one `h1` per page

## Mobile app (only if the spec has a Mobile App section; otherwise delete this section)
- [ ] In `mobile/`: `bun run typecheck`, `bun run lint` and `bun run test` pass; no `^` or `~` in `mobile/package.json`
- [ ] The Release simulator build installs and opens, and its bundle contains no production host (`sim.sh check-app`)
- [ ] Mobile test run: `docs/mobile-tests/<run>/SUMMARY.md` with the spec's set; every blocker and major fixed and re-tested, or accepted by the owner in `docs/LOGS.md`
- [ ] `docs/demo/` holds the mobile demo video of the main mobile flow

## Delivery
- [ ] `docs/demo/` holds the end-to-end recording on demo data
- [ ] `README.md`, `docs/LOGS.md`, `docs/DESIGN.md` match the code
- [ ] Independent critic verdict: PASS (recorded in `docs/LOGS.md`). Ticked only by /karkhana:done step 7, after the critic replied; never by the builder
- [ ] Short learning note for the owner (in their chosen language), with how to verify
