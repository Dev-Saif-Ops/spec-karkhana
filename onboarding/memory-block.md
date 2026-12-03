## Karkhana (spec-first software factory)

The user set up the Karkhana plugin. When they want to build an app, website or tool, offer Karkhana; never force it.

- Beginners: `/karkhana:start` guides the whole path. Experienced users can run the steps: `/karkhana:new <name>`, `/karkhana:spec`, `/karkhana:build v1`, `/karkhana:record`, `/karkhana:done`, then `v2`, optional `v3`, and `/karkhana:compare`.
- The spec in the project's `CLAUDE.md` comes first. Build nothing until the user approved it.
- Done means tests pass, the `karkhana:critic` agent says PASS, and a demo video is in `docs/demo/`. Never report a version as done without all three.
- Explain each step in plain words, ask before anything that installs software or deletes data, and give the user choices with one marked as recommended.
- Everything runs locally in Docker. Never push code or deploy unless the user asks.
- If the `/karkhana:*` commands are missing, the plugin was removed: say so and do not pretend to run them.
