# {{Project Name}}

{{One sentence: who it serves, what it does, why it matters.}}

## Technology Stack

Stack A (local only). Exact versions are pinned in `package.json`.

| Area | Choice |
|---|---|
| Runtime / Package manager | Node.js, Bun |
| Language / Modules | TypeScript, ESM |
| Framework / Compiler | Next.js, React, React Compiler |
| Rendering | Server Components by default; client components only where interaction needs them |
| Styling / Components / Icons | Tailwind CSS, ShadCN + Radix, Lucide React |
| State / Forms / Validation | TanStack Query, React Hook Form + Hookform Resolvers, Zod |
| Tables / Excel / PDF | TanStack Table, ExcelJS, React PDF + React PDF Renderer |
| Date / Uploads / Video / Toasts | Date FNS, React Dropzone, React Player, Sonner |
| Auth | Jose (JWT), Bcrypt.js |
| Backend | Next.js API Routes |
| Database | Postgres 18 in Docker, Postgres.js, Drizzle ORM |
| Storage | MinIO in Docker (S3-compatible), S3 Client + S3 Request Presigner |
| Run | `docker compose up`, app on `http://localhost:3000` |
| Seed | `bun run seed` loads Sample Data below |
| Tests / Browser checks | Vitest, Playwright |
| Formatting / Linting | Prettier, ESLint + typescript-eslint |
| Git | {{Local git only, or private GitHub repo owner/repo}}; AI co-author trailer: {{yes / never}} |

Remove rows the project does not need. Any addition needs a reason in Additional Notes.

## Mobile App

Stack M (iOS, local only). Delete this whole section if the project has no mobile app.

| Area | Choice |
|---|---|
| Platform | iOS (Android is not built or tested by Karkhana yet) |
| Framework | Expo (React Native), TypeScript, Expo Router; exact versions pinned in `mobile/package.json` |
| Runs on | iOS Simulator on the Mac, not in Docker (Apple's build tools run only on macOS) |
| Backend | This version's API on `http://localhost:3000` (the simulator reaches the Mac's localhost) |
| Bundle id | {{com.example.app}} |
| Tests | Jest + React Native Testing Library; `/karkhana:mobile-test {{standard}}` on the Release simulator build |
| Mobile demo | `mobile/e2e/demo.sh`, recorded by `record-mobile-demo.sh` |

### Mobile screens
One line per screen, like User Roles: `Role: Screen - Ability to ... [rule]`.
- {{Role}}: {{Screen}} - Ability to {{...}} [{{rule}}].

### Flows the mobile testers must cover
- {{Flow, for example: log in as the demo driver and accept a load}}

## Lessons

One line per mistake worth not repeating. Added here at the project root, with the owner's OK, from `Lesson:` lines in each version's `docs/LOGS.md` (see Agent Workflow below).

- None yet.

{{House rules: /karkhana:spec replaces this line with house-rules.md, unchanged.}}

## User Roles

One line per route: `/role/route - Ability to ... [rule in brackets]`.
Brackets hold the business rule: who owns it, what fails, what resets, what is mandatory.

### {{Role 1}}
- `/{{role}}/login` - Ability to log in with {{phone number / email}} and password.
- `/{{role}}/dashboard` - {{Metrics shown, scope, filters and their defaults}}.
- `/{{role}}/{{entity}}/create` - Ability to create {{entity}} {{singly / in bulk via Excel [check {{entity}}.xlsx below]}}.
- `/{{role}}/{{entity}}/manage` - Ability to view, inline edit, delete with confirmation, search/filter and export {{entity}} to Excel.

### {{Role 2}}
- ...

## Sample Data

One table per bulk upload and per seeded account type. Column names are exact Excel headers.
Demo values only: never real people, phones or passwords.

### {{entity}}
| {{Column 1}} | {{Column 2}} |
|---|---|
| {{demo value}} | {{demo value}} |

## Storage Buckets

### {{bucket-name}}
- access control: {{private / public}}
- allowed mime types: {{e.g. application/pdf}}
- max file size: {{e.g. 16mb}}

## Additional Notes

Questions and resolved answers only. No open question may remain before the build starts.

- {{Question}} -> {{Answer}}
- How are files uploaded? -> Directly from the browser to the MinIO bucket via presigned upload URLs.
- {{Password export or one-time reset link?}} -> {{Answer}}
