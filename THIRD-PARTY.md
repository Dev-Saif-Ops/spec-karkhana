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

## Text used with permission

- `house-rules.md` is based on the house rules by Choudhary Abdullah (https://github.com/choudharyabdullah), included in this project under its MIT License with his permission. Lines marked `(Karkhana)` were added by this project.

## Notes

- **MinIO:** running the unmodified MinIO server as a separate container, as the template does, is how most people use it. If you modify MinIO itself or offer it as a service to others, read the AGPL v3 terms. The `minio/minio` and `minio/mc` images are no longer published on Docker Hub, so the template uses `pgsty/minio` and `pgsty/mc`, community builds of the same open-source code. Check the image source when you pin a version, or swap in another S3-compatible store.
- **Claude and Claude Code** are products and trademarks of Anthropic. Karkhana is an independent project and only works alongside them.
