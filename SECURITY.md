# Security

## Reporting
Please do not open a public issue for a security problem. Use GitHub's **Report a vulnerability** button (Security tab) on this repository. We aim to reply within 7 days.

## Scope
Karkhana is a set of prompts, templates and config. Relevant problems include:
- A template that exposes a service or secret by default
- A skill that tells Claude to do something destructive or unsafe without asking
- An MCP server entry that points to an untrusted package

## Safe defaults we keep
- Everything binds to your local machine; nothing is deployed for you.
- `.env` is git-ignored; templates hold placeholder values only.
- Skills never delete version folders or data on their own; they ask first.
- MCP server versions are pinned.
