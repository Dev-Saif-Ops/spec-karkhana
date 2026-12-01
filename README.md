# Karkhana

**A spec-first software factory for Claude Code.**

*Karkhana* means "workshop" in Urdu and Hindi. You describe the software once, in a precise spec. Claude builds it, more than once if you want, and nothing counts as done until tests pass, an independent critic agrees, and a recorded demo shows the full flow working.

> Karkhana is a community project. It is not made by, endorsed by, or affiliated with Anthropic.

## Why

AI can write a lot of code quickly. The hard part is getting the *right* software, and knowing it works. Karkhana puts the effort where it pays off:

| Step | What happens | Why it helps |
|---|---|---|
| 1. Spec | Every role, every route (one line each), sample data, storage rules and resolved questions go into `CLAUDE.md` | Claude stops guessing; you settle decisions once |
| 2. Build | `v1` is built from the spec | A working first version |
| 3. Rebuild | `v2` (and optionally `v3`) first review the earlier versions, then build again | Each version keeps the best ideas and fixes the gaps |
| 4. Prove | Done checklist with proof, independent critic agent, recorded demo video | "Done" means shown, not claimed |
| 5. Choose | Score card across versions | You pick the winner with evidence |

Everything runs **locally**: Postgres and S3-compatible storage in Docker. No cloud account needed.

## Install

You need [Claude Code](https://code.claude.com), Docker, [Bun](https://bun.sh) and Node.js (for `npx`).

In Claude Code:

```
/plugin marketplace add Dev-Saif-Ops/spec-karkhana
/plugin install karkhana@karkhana
```

The plugin also adds three MCP servers: Playwright (real browser tests and recording), Chrome DevTools (debugging) and Context7 (current library docs).

## Use

| Command | Where | Does |
|---|---|---|
| `/karkhana:new my-app` | any folder | Creates the project with the spec template and tooling |
| `/karkhana:spec` | project root | Asks you questions with options, writes the spec into `CLAUDE.md` |
| `/karkhana:build v1` | project root | Builds `v1/` from the approved spec |
| `/karkhana:build v2` | project root | Reviews `v1`, writes `REVIEW.md`, builds `v2/` |
| `/karkhana:build v3` | project root | Optional: reviews `v1` and `v2`, builds `v3/` |
| `/karkhana:record` | version folder | Records the end-to-end demo into `docs/demo/` |
| `/karkhana:done` | version folder | Runs the done checklist, then the critic agent until PASS |
| `/karkhana:compare` | project root | Score card across versions; you decide |

Tip: run each build in a fresh session. Use a different model for `v2` than for `v1` so the versions really differ.

New to writing a spec? Read [examples/community-library/spec.md](examples/community-library/spec.md), a complete fictional spec (house rules left out to keep it short).

## What is inside

| Path | Content |
|---|---|
| `house-rules.md` | The working, coding and design rules every project's `CLAUDE.md` starts with |
| `templates/` | Spec template, intake questions, done checklist, Docker Compose, env, demo recording |
| `skills/` | The `/karkhana:*` commands |
| `agents/critic.md` | The independent critic |
| `examples/` | Example specs |

## Default stack

Next.js, React, TypeScript, Bun, Tailwind CSS, ShadCN, TanStack Query and Table, React Hook Form with Zod, Drizzle ORM on Postgres, MinIO for files, Playwright for tests and demos. Change it per project in the spec.

## Good to know

- **Cost:** building two or three full versions uses two or three times the tokens. For small projects, stop after `v2`.
- **Your responsibility:** AI-written code still needs your review before real users or real data touch it. Demo passwords in templates are for local use only.
- **Privacy:** Karkhana sends nothing anywhere by itself. Keep real personal data out of specs and sample data.

## Contributing

Ideas, fixes and new example specs are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

Karkhana grew out of ideas shared openly by developers in the community about spec-first, multi-version AI workflows, extended with our own critic gate, proof-based done checklist, local-only stack and plugin.

## License

[MIT](LICENSE). Third-party tools Karkhana refers to keep their own licenses: see [THIRD-PARTY.md](THIRD-PARTY.md).
