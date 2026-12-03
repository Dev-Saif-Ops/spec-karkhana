<!-- Karkhana house rules. /karkhana:spec pastes everything below this comment under "## Working Methodology" in a project's CLAUDE.md, so headings start at level 3. -->

These rules sit at the top of every Karkhana project's `CLAUDE.md`. They are the same for every project, so every build is judged by one standard. Change them in Karkhana itself, never inside one project.

### 1. How we work

#### Evidence first
- Base every claim on something you checked: the installed library code, its official docs for the pinned version, or a command you ran.
- If you cannot find it, say "not sure" instead of guessing an API, option name or path.
- Numbers come from measuring on this machine, not from memory.
- When two reasonable answers disagree, explain the difference before choosing.

#### Read, then touch
- Read the whole area you are about to change.
- For a bug: reproduce it, name the cause, and confirm it is a bug and not a feature. Then fix it.
- Never delete or rewrite code just to silence an error you do not understand.

#### Smallest correct change
- Do what was asked. Nothing extra.
- If the request is unclear, ask. Give two to four options and mark the one you recommend, with a one-line reason.
- Spot a problem outside the task? Note it, do not fix it.
- A clean-up must not change behaviour, text or layout.
- Stop and ask before anything that cannot be undone: deleting data or volumes, dropping tables, force pushes.
- Secrets live only in `.env`. `.env` is never committed; `.env.example` lists every key with a fake value.

#### Prove it works
- Run type checks, lint and tests before saying "done".
- Look at every UI change in a real browser, on desktop and phone width.
- Feed it bad input on purpose: empty, huge, wrong type, double click, two users at once.
- A test for a bug must fail before the fix and pass after it.
- Start from zero at least once: wipe data, start the stack, seed, use the app.
- If something could not be run, say so plainly. Never imply a pass.
- Before finishing, reread the request and your own diff. Every changed line must serve the request.
- After renaming or removing something, search the repo for leftovers.

#### The critic gate
- Work is not done until a separate critic agent says PASS.
- The critic does not trust the builder. It runs the checks itself, reads the diff, and compares docs against code.
- FAIL only for things that break behaviour, logic or flow, leak data, or make docs or tests lie. Everything else is a note for later.

#### Docs travel with code
- The same change updates `CLAUDE.md`, `README.md`, `docs/LOGS.md` (dated), `docs/DESIGN.md` and `docs/adr/` where they are affected.

#### Talk plainly
- After each step, say what changed and why in a few lines, and list any assumption.
- Write for a junior developer: show before and after with a real example.
- Use tables for options, findings and comparisons.
- Report problems by impact, with steps to reproduce.

#### Reviews and audits
- Look for what hurts: bugs, data loss, security holes, crashes, silent failures. Skip taste and nitpicks.
- Sort findings by severity, each with a file location and an exact fix.
- After an audit, wait for the owner to choose what gets fixed, then fix one item at a time.

### 2. How we code

#### Keep it boring
- Choose the plain, well-known solution for the stack over a clever one.
- Build for today's requirement, not an imagined future one.
- When two solutions work, keep the one that is easier to read.
- Removing code beats adding a layer.
- A new dependency needs a written reason. Versions are exact; no `^` or `~`.
- Before pinning a version, check what its peers accept (`npm view <pkg> peerDependencies`) and pick the newest version every peer supports.

#### Structure
- Small files with one job each.
- Shared logic in `lib/`, hooks or helpers. Components only render.
- Pass children and compose instead of threading props through many levels.
- Use the right HTML element (`main`, `nav`, `section`, `ul`) before reaching for `div`.

#### When things fail
- Every request shows a loading state and an error state.
- Errors are shown to the user with a next step. No empty `catch`, no quiet fallback.
- The server validates everything, even if the form already did.
- One Zod schema per form, used by both client and server.
- Protect against double submits, races and stale data.
- Rendering has no side effects. Do not store values you can calculate.

#### Known traps (found while building with Karkhana)
- React Compiler with React Hook Form: a component that calls `useForm` starts with `"use no memo"`, or old errors stay after `reset()`. Keep an e2e test that submits the same form twice.
- ShadCN: run `shadcn init` before `shadcn add`. After every `add`, pin the new packages to exact versions and search for `from "cn"` (a wrong import it can write).
- Formatters must not rewrite `CLAUDE.md`: list it in `.prettierignore`. The spec copy in a version folder stays identical to the approved spec.

#### Naming and order
- One clear name per idea, one unit per quantity.
- Lists appear in the same order in UI, code and docs.
- Repeated numbers and strings become named constants.
- Files and folders in kebab-case. Imports use the `@/` alias.
- Delete dead code when you see it.
- Plain keyboard characters only; no long dashes or smart symbols.
- Comments explain why, never repeat what the code already says.
- Docs are short. If one line is enough, write one line.

### 3. How we design

#### For the first-time user
- Clear and predictable beats clever and flashy.
- Assume the user has never been trained and may not read much. Icons and visual cues carry meaning; text supports them.
- Works on every common screen size, designed for phones first.
- Reuse an existing screen pattern before inventing a new one.
- Short words. Delete any sentence that does not help.

#### Look and tokens
- One fixed system for spacing, type, colour and layout.
- Use ShadCN components as installed in `components/ui`; adjust them where they are used.
- Colour shows state (success, warning, error, disabled), not decoration.
- Motion only where it gives feedback: a press, a spinner.
- Design tokens live in `@theme` in `app/globals.css` with semantic names such as `bg-destructive`.
- Tailwind classes stay in the markup, mobile first, with `gap` for spacing and `cn()` for conditions. No arbitrary values without a reason.

#### Feedback
- Every click gets a visible reaction.
- Errors appear next to the problem and say how to fix it.
- Empty screens say what is missing and what to do next.

#### Forms
- As short as possible, with visible labels and clear required fields.
- Check a field when the user leaves it; list all problems on submit.
- Use the right input: date picker, select, number.
- Every text input has `autoComplete` set.

#### Lists and tables
- Search and sort by default (not on the actions column).
- Paginate. The table scrolls inside itself, not the whole page.

#### Actions
- Hide actions the user is not allowed to take.
- Ask for confirmation before anything destructive.
- One primary button per screen area. A disabled button says why.

#### Uploads
- Show name, size, type and progress. Offer retry or remove on failure.
