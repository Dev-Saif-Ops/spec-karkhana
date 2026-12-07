# Contributing to Karkhana

Thanks for helping. Karkhana is mostly Markdown, so most contributions are about clear writing.

## Good first contributions
- A new example spec in `examples/<name>/spec.md` (fictional data only)
- Clearer wording in `house-rules.md` or a skill
- A template fix you hit while using Karkhana on a real project

## Rules for every change
- **Your own words.** Do not paste text from books, paid courses, other people's private documents or projects you do not own. Ideas are welcome; copied text is not. (The house rules are the one exception: they are Choudhary Abdullah's text (https://github.com/choudharyabdullah), used with his permission. Propose changes to them in an issue first.)
- **No real personal data.** No real names, phone numbers, emails, passwords or customer data, even in examples. Use `example.test` emails and made-up values.
- **No secrets.** CI scans every pull request.
- **Plain characters.** Keyboard characters only; no long dashes or smart quotes.
- **Small and focused.** One idea per pull request, with a short reason.
- **Test it.** For skill or template changes, say how you ran it (for example `claude --plugin-dir .` and which command).

## How
1. Fork, create a branch, make the change.
2. Run `claude plugin validate .` if you changed anything under `.claude-plugin/`, `skills/`, `agents/` or `hooks/`, and `bash tests/scripts-test.sh` if you changed `scripts/`, `hooks/` or `onboarding/`.
3. Open a pull request using the template.

By contributing you agree that your contribution is licensed under the MIT License of this project, and that you have the right to submit it.

Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).
