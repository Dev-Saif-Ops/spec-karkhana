# Third-Party Software

Karkhana does not bundle or redistribute any of these. Its templates and config only refer to them; Docker, npm or Bun download them on your machine under their own licenses. Check each license before commercial use.

| Tool | Used for | License (check upstream) |
|---|---|---|
| PostgreSQL | Database (Docker image) | PostgreSQL License |
| MinIO | S3-compatible file storage (Docker image) | GNU AGPL v3 |
| Bun, Node.js | Runtime and package manager | MIT |
| Next.js, React | App framework | MIT |
| Playwright, `@playwright/mcp` | Browser tests, demo recording, MCP server | Apache 2.0 |
| `chrome-devtools-mcp` | Browser debugging MCP server | Apache 2.0 |
| `@upstash/context7-mcp` | Library docs MCP server | MIT |
| Tailwind CSS, ShadCN, Radix, TanStack, Zod | App libraries in the default stack | MIT |
| Lucide | Icons | ISC |
| Drizzle ORM | Database access | Apache 2.0 |
| Xcode, iOS Simulator | Mobile testing (installed by you) | Apple licence |
| AXe (`cameroncooke/axe`) | Reads and taps the simulator screen (installed by you with Homebrew; Karkhana only runs the `axe` command) | GPL-3.0 |

## Text used with permission

- `house-rules.md` is based on the house rules by Choudhary Abdullah (https://github.com/choudharyabdullah), included in this project under its MIT License with his permission. Lines marked `(Karkhana)` were added by this project.

## Code adapted under its license

- `scripts/mobile/phone.py` adapts the screen reading (accessibility tree walk and element list) of `scripts/ios/screen.py` from mobile-agent-testers by Pierre Raffalli (https://github.com/pierridotite/mobile-agent-testers), MIT License, Copyright (c) 2026 Pierre Raffalli. The persona idea and parts of the tester brief follow the same project. Its full license text:

  > MIT License
  >
  > Copyright (c) 2026 Pierre Raffalli
  >
  > Permission is hereby granted, free of charge, to any person obtaining a copy
  > of this software and associated documentation files (the "Software"), to deal
  > in the Software without restriction, including without limitation the rights
  > to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  > copies of the Software, and to permit persons to whom the Software is
  > furnished to do so, subject to the following conditions:
  >
  > The above copyright notice and this permission notice shall be included in all
  > copies or substantial portions of the Software.
  >
  > THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  > IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  > FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  > AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  > LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  > OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  > SOFTWARE.

## Notes

- **MinIO:** running the unmodified MinIO server as a separate container, as the template does, is how most people use it. If you modify MinIO itself or offer it as a service to others, read the AGPL v3 terms. The `minio/minio` and `minio/mc` images are no longer published on Docker Hub, so the template uses `pgsty/minio` and `pgsty/mc`, community builds of the same open-source code. Check the image source when you pin a version, or swap in another S3-compatible store.
- **Claude and Claude Code** are products and trademarks of Anthropic. Karkhana is an independent project and only works alongside them.
