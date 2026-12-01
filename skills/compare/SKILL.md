---
name: compare
description: Compare the finished Karkhana versions side by side with a score card so the owner can pick a winner. Use at the project root after at least two versions passed /karkhana:done.
disable-model-invocation: true
---

Help the owner choose between the finished versions. You advise; the owner decides.

1. List version folders (`v1`, `v2`, `v3`) whose `<version>/docs/LOGS.md` has a `Critic: PASS` line. Skip others and say why.
2. For each version, gather evidence, do not rely on memory:
   - Spec coverage: count routes in `CLAUDE.md` and check each one exists and works.
   - Tests: run the test and e2e commands; record pass counts and time.
   - UX: open the main screen of every role at desktop and phone width; note clarity, feedback and empty/error states.
   - Code: size, structure, dependencies, anything the critic noted.
3. Write `COMPARE.md` at the project root with a score card (1 to 5 per area, with one-line reasons) and the demo video path of each version.
4. Recommend one version, or a merge plan if each has clear strengths. Ask the owner to decide. Do not delete or merge anything yourself.
