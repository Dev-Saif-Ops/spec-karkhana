---
name: done
description: Check whether the current Karkhana version is really done - run the done checklist, then hand over to the independent critic agent. Use inside a version folder before reporting work as finished.
disable-model-invocation: true
---

Decide whether this version is done. Being honest here matters more than being finished.

1. Copy `../karkhana/done-checklist.md` to `docs/DONE.md` if it is not there yet.
2. Go through every item. For each, run the real command or check, and write the proof next to it (command plus short output, a file path, or a screenshot path). Tick only what you proved.
3. Fix anything that fails and re-run it. If something cannot be run on this machine, leave it unticked and say why.
4. When every item except the critic verdict is ticked, start the `karkhana:critic` agent. Give it only the version folder path and the instruction to review it against `CLAUDE.md` and `docs/DONE.md`. Do not tell it what you think the result is.
5. If the critic says FAIL, fix each BLOCKING item, then send the critic a short note of what changed and ask for a re-review. Repeat until PASS.
6. Append the final verdict and date to `docs/LOGS.md` as a line starting `Critic: PASS` or `Critic: FAIL`. NON-BLOCKING notes go to `docs/BACKLOG.md`.
7. Tick the critic item in `docs/DONE.md` with that LOGS.md line as proof.
8. Report: checklist score, critic verdict, open notes.
