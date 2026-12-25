# Karkhana

**A spec-first software factory for Claude Code.**

*Karkhana* means "workshop" in Urdu and Hindi. You describe the software once, in a precise spec. Claude builds it, more than once if you want, and nothing counts as done until tests pass, an independent critic agrees, and a recorded demo shows the full flow working.

> Karkhana is a community project. It is not made by, endorsed by, or affiliated with Anthropic.

## Why

AI can write a lot of code quickly. The hard part is getting the *right* software, and knowing it works. Karkhana puts the effort where it pays off:

| Step | What happens | Why it helps |
|---|---|---|
| 1. Spec | Every role, every route (one line each), sample data, storage rules and resolved questions go into `CLAUDE.md`. A fresh reader then lists what is still unclear, before you approve | Claude stops guessing; you settle decisions once |
| 2. Build | `v1` is built from the spec | A working first version |
| 3. Rebuild | `v2` (and optionally `v3`) first review the earlier versions, then build again | Each version keeps the best ideas and fixes the gaps |
| 4. Prove | Done checklist with proof, independent critic agent, recorded demo video | "Done" means shown, not claimed |
| 5. Choose | Score card across versions | You pick the winner with evidence |

Everything runs **locally**: Postgres and S3-compatible storage in Docker. No cloud account needed.

## Install

Karkhana runs inside **Claude Code**: the terminal app, the **Code** tab of the Claude desktop app, or the VS Code and JetBrains extensions. It does not run in the normal Claude chat, because it builds real apps with Docker on your computer.

Installing, setup and writing the spec need nothing else. From the first build (`v1`) on, you also need Docker (or OrbStack on a Mac), [Bun](https://bun.sh), Node.js and git. Missing some? That is fine: setup only shows what you have, and the build step checks again and helps you install each one, with your OK.

The plugin also adds three helper tools (MCP servers) that start with each session: Playwright (real browser tests and recording), Chrome DevTools (debugging) and Context7 (current library docs). They are downloaded with `npx` the first time they run, so they need Node.js. Until it is installed they show as failed, which is fine for setup and the spec; after installing it, start a new session.

### Easiest: ask Claude

Open Claude Code and say:

> Install and set up Karkhana from https://github.com/Dev-Saif-Ops/spec-karkhana

Claude follows the steps in [For Claude: installing Karkhana](#for-claude-installing-karkhana) below. Then start a new session and type `/karkhana:setup`.

### With commands

In the Claude Code terminal app (paste one line at a time into the message box):

```
/plugin marketplace add Dev-Saif-Ops/spec-karkhana
/plugin install karkhana@karkhana
```

Or in a terminal:

```bash
claude plugin marketplace add https://github.com/Dev-Saif-Ops/spec-karkhana.git
```

```bash
claude plugin install karkhana@karkhana
```

Use the `https://...git` form if the short form fails (it may try SSH, which needs a GitHub SSH key).

**Start a new session after installing.** New commands only appear in a new session. In the desktop app: open a new session. In the terminal: type `/exit`, then run `claude` again.

To get a newer version later: `claude plugin update karkhana@karkhana`, then start a new session and run `/karkhana:setup` once more (it refreshes the memory section).

### Setup: the tour, then Allow or Cancel

Type `/karkhana:setup`. In about two minutes it shows:

1. What Software Karkhana is.
2. How a project moves: spec, v1, v2, optional v3, compare.
3. What you get at each step.
4. What "done" means.
5. A check of the tools on your computer.
6. The exact text it would add to your Claude memory file (`~/.claude/CLAUDE.md`), so Claude remembers Karkhana in every project.

Then you choose **Allow** or **Cancel**. Cancel saves nothing. Allow backs up your memory file first, then adds the Karkhana section.

Prefer a plain terminal? Run `scripts/setup.sh` from the plugin folder: same tour, same question.

Undo at any time with `/karkhana:setup remove`. To remove the plugin as well: `/plugin uninstall karkhana@karkhana`.

### For Claude: installing Karkhana

If a user asks you to install Karkhana from this repository:

1. Find the Claude Code command line. Use `claude` if it is on the PATH. Inside the Claude desktop app on macOS it usually is not; the app ships its own copy, which you can find with `ls "$HOME/Library/Application Support/Claude/claude-code"/*/*/claude.app/Contents/MacOS/claude` (use the newest). If you find none, ask the user to paste the two `/plugin` lines from "With commands" into the message box, one at a time, and skip to step 3.
2. Tell the user in one line what you will run, then run:
   - `<claude> plugin marketplace add https://github.com/Dev-Saif-Ops/spec-karkhana.git`
   - `<claude> plugin install karkhana@karkhana`
   - `<claude> plugin list`, and confirm it shows `karkhana@karkhana` with status enabled.
3. Tell the user, in plain words: "Karkhana is installed. Open a new session (desktop app: New session; terminal: `/exit`, then `claude`), then type `/karkhana:setup`. Missing tools such as Docker are fine: they are needed only from the first build." 
4. Do not edit the user's memory file yourself. Setup does that, only after the user chooses Allow.

## Use

Beginners: type **`/karkhana:start`**, or just tell Claude what you want to build. It finds where your project stands, runs the next step, explains it in plain words and asks before moving on.

Step by step:

| Command | Where | Does |
|---|---|---|
| `/karkhana:setup` | anywhere | Tour, computer check, Allow or Cancel |
| `/karkhana:start` | anywhere | The guided path through every step below |
| `/karkhana:new my-app` | any folder | Creates the project with the spec template and tooling |
| `/karkhana:spec` | project root | Asks you questions with options, writes the spec into `CLAUDE.md` |
| `/karkhana:build v1` | project root | Builds `v1/` from the approved spec |
| `/karkhana:build v2` | project root | Reviews `v1`, writes `REVIEW.md`, builds `v2/` |
| `/karkhana:build v3` | project root | Optional: reviews `v1` and `v2`, builds `v3/` |
| `/karkhana:record` | version folder | Records the end-to-end demo into `docs/demo/` |
| `/karkhana:done` | version folder | Runs the done checklist, then the critic agent until PASS |
| `/karkhana:compare` | project root | Score card across versions; you decide |
| `/karkhana:mobile-test` | any app folder or `.app` | AI testers on several iPhone and iPad simulators, each a different person (language, right-to-left, dark mode, text size), then one checked summary |

Tip: run each build in a fresh session. Use a different model for `v2` than for `v1` so the versions really differ.

### Mobile testing (iOS, beta, not released yet)

Already have an iOS app (React Native, Expo, Flutter or native)? In its folder type **`/karkhana:mobile-test`** (or give it a simulator `.app`). Karkhana builds it for the simulator, refuses to run if it finds a host you mark as production in the app, sets up phones in parallel (`quick` 3, `standard` 6, `full` 12, or `devices`: the newest iPhones, a small iPhone SE, iPads and the foldable iPhone Duo open, closed and half open) as different people (Arabic right-to-left, largest text with dark mode and contrast, a big screen in English, Urdu, Hindi and more), and lets one AI tester use each phone like a new user. You get `SUMMARY.md` with every issue and its screenshots; Claude opens the screenshots of every blocker and major before calling it confirmed.

- Runs on your Mac only: Xcode with an iOS Simulator, and [AXe](https://github.com/cameroncooke/axe) (`brew install cameroncooke/axe/axe`). Android is not supported yet.
- Known limit: testers type Latin text reliably, but typing Arabic, Urdu or Hindi into a field can fail in some apps, which ignore the simulator's paste. Those checks are reported as "not tested: typing", never as app bugs.
- Build a simulator app signed ad hoc (`CODE_SIGN_IDENTITY=-`), not unsigned: an unsigned app has no Keychain, so a login that saves a token fails.
- Cost: about 90,000 tokens and 2 to 3 minutes per tester; 2 to 6 testers run at a time, depending on your Mac's memory.
- The production check finds hosts stored as text in the app. It cannot see a host that is built from parts, encoded or fetched at run time, and a short host in a native Swift app can be missed, so Claude also looks up the API address in your source or asks you to confirm it.
- Safety: guest mode by default, never payments or real orders, results kept outside your repo in `~/karkhana-mobile-tests/`. A guard lets each tester run only its own phone tool; it cannot run other commands or write files.
- Findings come from a model reading screenshots: check each one before you fix it.

New to writing a spec? Read [examples/community-library/spec.md](examples/community-library/spec.md), a complete fictional spec (house rules left out to keep it short).

## What is inside

| Path | Content |
|---|---|
| `house-rules.md` | The working, coding, backend, design and mobile rules every project's `CLAUDE.md` includes (by Choudhary Abdullah, with Karkhana additions) |
| `templates/` | Spec template, intake questions, done checklist, Docker Compose, env, demo recording |
| `skills/` | The `/karkhana:*` commands |
| `onboarding/` | The setup tour and the memory section text |
| `scripts/` | Computer check, memory add/remove, terminal setup |
| `hooks/` | Reminds Claude to offer setup until it is done, and after an update until setup is run again; guards mobile testers; otherwise silent |
| `mobile/`, `scripts/mobile/`, `agents/mobile-tester.md` | Mobile testing: personas, tester brief, simulator and phone tools, summary |
| `tests/` | Tests for the setup scripts and hook (`bash tests/scripts-test.sh`) and for mobile testing (`bash tests/mobile-test.sh`) |
| `agents/critic.md` | The independent critic |
| `examples/` | Example specs |

## Default stack

Next.js, React, TypeScript, Bun, Tailwind CSS, ShadCN, TanStack Query and Table, React Hook Form with Zod, Drizzle ORM on Postgres, MinIO for files, Playwright for tests and demos. Change it per project in the spec.

## Good to know

- **Cost:** building two or three full versions uses two or three times the tokens. For small projects, stop after `v2`.
- **Your responsibility:** AI-written code still needs your review before real users or real data touch it. Demo passwords in templates are for local use only.
- **Privacy:** Karkhana sends nothing anywhere by itself. Keep real personal data out of specs and sample data.
- **What it changes on your computer:** your project folders; after you choose Allow, one marked section in `~/.claude/CLAUDE.md` and the `~/.claude/karkhana/` folder; if you use mobile testing, results and Xcode build files in `~/karkhana-mobile-tests/` and simulators that are deleted after the run; and the usual tool caches when apps are built (Docker images, the Playwright browser, npm and npx downloads).

## Contributing

Ideas, fixes and new example specs are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

The spec-first, multi-version workflow and the house rules are by **Choudhary Abdullah** ([@choudharyabdullah](https://github.com/choudharyabdullah)), used and adapted with his permission. Karkhana adds the plugin, the independent critic gate, the proof-based done checklist, the local-only Docker stack and the guided setup. Lines Karkhana added to the house rules are marked `(Karkhana)`.

Mobile testing follows the approach of [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) by **Pierre Raffalli** (MIT): one AI tester per phone, each playing a persona, reading the screen through AXe. Karkhana runs it locally with its own parallel-safe tools; the screen reading in `scripts/mobile/phone.py` is adapted from his `screen.py`.

## License

[MIT](LICENSE). Third-party tools Karkhana refers to keep their own licenses: see [THIRD-PARTY.md](THIRD-PARTY.md).
