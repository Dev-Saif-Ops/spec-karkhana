---
name: new
description: Start a new Karkhana project folder with the spec template and build tooling. Use when the user wants to begin a new project with Karkhana.
argument-hint: <project-name>
disable-model-invocation: true
---

Create a new Karkhana project named `$ARGUMENTS` in the current directory.

1. If `$ARGUMENTS` is empty, ask for a short kebab-case project name and stop.
2. If `./$ARGUMENTS` already exists, stop and tell the user. Never overwrite.
3. Create this layout:

```
$ARGUMENTS/
  CLAUDE.md            <- copy of ${CLAUDE_PLUGIN_ROOT}/templates/spec.md
  karkhana/            <- shared tooling, copied into each version later
    docker-compose.yml   (from ${CLAUDE_PLUGIN_ROOT}/templates/docker-compose.yml)
    Dockerfile.dev       (from ${CLAUDE_PLUGIN_ROOT}/templates/Dockerfile.dev)
    prettierignore       (from ${CLAUDE_PLUGIN_ROOT}/templates/prettierignore)
    env.example          (from ${CLAUDE_PLUGIN_ROOT}/templates/env.example)
    playwright.demo.config.ts  (from ${CLAUDE_PLUGIN_ROOT}/templates/playwright.demo.config.ts)
    record-demo.sh       (from ${CLAUDE_PLUGIN_ROOT}/templates/record-demo.sh)
    record-mobile-demo.sh  (from ${CLAUDE_PLUGIN_ROOT}/templates/record-mobile-demo.sh; used only with a mobile app)
    done-checklist.md    (from ${CLAUDE_PLUGIN_ROOT}/templates/done-checklist.md)
    gitignore            (from ${CLAUDE_PLUGIN_ROOT}/templates/gitignore)
  docs/
    LOGS.md            <- "# Log" and today's date with "Project created with Karkhana"
```

4. Replace `{{Project Name}}` in `CLAUDE.md` with a readable form of the name.
5. Tell the user, in a short table, what was created, then say the next step is `/karkhana:spec`.

Do not start any build and do not install packages.
