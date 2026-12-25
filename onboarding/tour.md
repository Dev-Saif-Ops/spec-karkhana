<!-- The Karkhana tour. Used by /karkhana:setup (shown in chat) and scripts/setup.sh (shown in a terminal).
Screens are separated by lines that contain only "<!-- screen -->". Keep every screen short and free of jargon. -->

# Welcome to Software Karkhana

*Karkhana* means "workshop" in Urdu and Hindi.

You tell Claude what software you want. Karkhana makes Claude work like a careful workshop instead of a fast guesser:

- First you agree on a clear plan, written down.
- Then Claude builds the software from that plan, and can build it again in a better way.
- Nothing is called "done" until it is tested, checked by a second reviewer, and shown working in a video.

You do not need to know how to code. You answer questions and make choices; Claude does the building.

<!-- screen -->

# How a project moves

```
  1. SPEC      You and Claude write the plan: who uses the app and what each person can do.
      |        (Expect a few sessions. This is the most important step.)
      v
  2. v1        Claude builds the first full version from the plan.
      |
      v
  3. v2        Claude studies v1, notes what to keep and what to fix, then builds again.
      |
      v
  4. v3        Optional: one more round, learning from v1 and v2.
      |
      v
  5. COMPARE   A score card of all versions. You pick the winner.
```

Every version is a complete, working app on your own computer. Nothing goes to the cloud.

<!-- screen -->

# What you get at each step

| Step | Command | What appears in your project folder |
|---|---|---|
| Start | `/karkhana:start` | One guided path through all steps below (best for beginners) |
| Spec | `/karkhana:new`, `/karkhana:spec` | `CLAUDE.md`: the full plan, with every screen and rule |
| Build | `/karkhana:build v1` (then `v2`, `v3`) | A `v1/` folder with the app, its tests and its docs |
| Review | (inside `v2`, `v3`) | `docs/REVIEW.md`: what the earlier version did well and badly |
| Prove | `/karkhana:record`, `/karkhana:done` | `docs/demo/` video, `docs/DONE.md` checklist with proof |
| Choose | `/karkhana:compare` | `COMPARE.md`: the score card |

<!-- screen -->

# What "done" means here

A version counts as done only when all three are true:

1. **Tests pass.** Automatic tests click through the app in a real browser, for every type of user.
2. **The critic says PASS.** A separate Claude reviewer that did not build the app checks it and looks for real problems. If it finds one, the work goes back.
3. **There is a video.** A recording of the whole app working, start to finish, saved in the project.

Good to know:
- Each full version costs time and usage. For small projects, stopping after `v2` is fine.
- AI-written software still needs a human look before real users or real data touch it.

<!-- screen -->

# What your computer needs, and when

**To start (this setup and the spec):** nothing extra. Claude Code is enough. Writing the plan needs no other tools. (Until Node.js is installed, Claude Code may show Karkhana's three browser and docs helpers as failed. That is fine for setup and the spec.)

**From the first build (v1) on:** Karkhana builds and runs real apps on your computer, so it then needs these free tools:

| Tool | Why |
|---|---|
| Docker (or OrbStack on a Mac) | Runs the database and file storage for your app |
| Bun | Installs the app's packages and runs its scripts |
| Node.js | Runs the app's web server and some helper tools |
| git | Saves the history of every version |
| ffmpeg (optional) | Turns the demo video into a common `.mp4` file |

The check below only shows what you already have. Nothing needs to be installed now. Before the first build, Claude checks again, explains how to install anything missing, and installs nothing without asking you first.

<!-- screen -->

# What setup saves, and where

If you choose **Allow**:

- A short Karkhana section is added to your Claude memory file: `~/.claude/CLAUDE.md`. Claude Code reads this file in every project, so it will remember how Karkhana works. The exact text is shown below.
- A small file `~/.claude/karkhana/setup.json` records the date and version.
- If you already have a memory file, a backup is saved first, in `~/.claude/karkhana/backups/`.

Nothing else on your computer changes, and nothing is sent anywhere.

To undo it at any time: `/karkhana:setup remove`.

If you choose **Cancel**, nothing is saved. You can run `/karkhana:setup` again whenever you like.
