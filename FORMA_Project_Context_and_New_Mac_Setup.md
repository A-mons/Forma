# FORMA — Project Context, Development State & Next Steps

**Last updated:** 1 December 2026
**Purpose:** Preserve the product decisions, technical architecture, implementation history, verified behaviour, unresolved checks, and exact next steps when continuing FORMA on a new Mac.

---

## 1. Project overview

**FORMA** is a premium SaaS for senior independent creative professionals: creative directors, brand strategists, senior UX consultants and similar independents handling substantial client projects.

The product direction is not to build another generic invoicing app. FORMA should provide financial infrastructure that matches the calibre of the work and the scale of the fees.

**Positioning:**

> FORMA is the financial infrastructure for senior creative independents, designed to match the calibre of their work and the scale of their fees.

The target project range discussed was approximately **€15,000–€80,000**.

### Product experience

- **Creator workspace:** dark, precise, dense and professional; visual references include Figma and Linear.
- **Client experience:** warm, editorial, spacious and premium.
- Product principle: make the commercial process feel as considered and credible as the creative work itself.

### Core MVP happy path

1. Creator signs in.
2. Creator creates a client.
3. Creator creates and edits a quote.
4. Creator sends a shareable quote link.
5. Client views and signs the quote.
6. An invoice is created.
7. Client pays through Stripe.
8. Creator sees payment status.

Only the first foundation layers have been implemented. The complete happy path is **not yet available**.

---

## 2. Agreed development principles

- Build incrementally, one bounded milestone at a time.
- Inspect the actual repository before changing anything.
- Preserve working code and existing data.
- Avoid wholesale rewrites and unnecessary dependencies.
- Explain architecture, files changed and data flow.
- Distinguish static code inspection from successful build and actual runtime testing.
- Do not claim that a feature works merely because its code exists.
- After each milestone, provide a test checklist and stop for review.
- Do not implement future features prematurely.

Claude/ChatGPT is used for product thinking, architecture, planning and code review. GitHub Copilot Agent is used to inspect and implement bounded tasks directly in VS Code. GitHub is used to synchronize committed project code.

**Important:** only committed and pushed files are transferred through GitHub. Uncommitted modifications and untracked files from the previous Mac do not automatically transfer.

---

## 3. Product scope and what is deliberately postponed

### MVP scope

- Authentication.
- Client management.
- Quote creation and editing.
- Four-block quote builder.
- Shareable client portal.
- Quote acceptance/signature.
- Invoice creation.
- Stripe payment.
- Payment status.

### Not part of the immediate implementation

- AI quote generation.
- Advanced negotiation.
- Analytics and predictive intelligence.
- Team seats and multi-user organizations.
- Template marketplace/library.
- Recurring invoices.
- Installment plans.
- Change orders.
- Drag-and-drop editor.
- Advanced animations.
- Other integrations not required by the current milestone.

Do not install or configure Stripe, Resend, Inngest or Supabase Storage unless a later, explicitly approved milestone requires them. Their presence in earlier plans does not mean they are implemented.

---

## 4. Current technical stack

The repository has been developed around:

- Next.js 14 App Router
- React
- TypeScript strict
- Tailwind CSS
- Zod
- Supabase Auth
- Supabase PostgreSQL
- Supabase Row Level Security (RLS)

Supabase packages used by the code include `@supabase/supabase-js` and `@supabase/ssr`.

The prior lockfile inspection identified:
- Next.js `14.2.35`, requiring Node.js `>=18.17`.
- Supabase JS `2.101.0`, requiring Node.js `>=20`.
- `package-lock.json` with lockfile version 3.

No Node version was declared in the project at the time of the audit. Node.js 24 LTS was recommended as the practical local setup target. Re-check the current repository's `package.json`, lockfile and any `.nvmrc`/`.node-version` before installation.

---

## 5. Implementation completed

### 5.1 Authentication

Implemented:

- Sign-in page using email magic link.
- Supabase auth callback route.
- Session exchange and cookie handling.
- Protected dashboard layout/routes.
- Sign-out button.
- Redirects for authenticated and unauthenticated users.

Files previously identified include:

```text
app/login/page.tsx
app/auth/callback/route.ts
app/page.tsx
app/layout.tsx
app/(dashboard)/layout.tsx
app/(dashboard)/_components/SignOutButton.tsx
lib/supabase/client.ts
lib/supabase/server.ts
middleware.ts
```

**Historical verification:** the magic-link flow, callback, session persistence, sign-out and dashboard protection were reported as tested in an earlier development environment.

**Must re-verify on the new Mac:** local runtime, correct environment variables, Supabase redirect configuration and end-to-end login.

If Next.js starts on port `3001` or another port because `3000` is occupied, use the actual URL printed by the server. Supabase Site URL and Redirect URLs must match the URL used for authentication.

### 5.2 Clients

Implemented:

- `clients` database table.
- RLS policies for user-owned records.
- Client list page.
- Client creation page/form.
- Zod validation.
- API for listing and creating clients.
- Authenticated ownership checks.

**Historical verification:** listing and creating clients worked; form validation worked; a second user did not see the first user's clients. This was reported tested in the previous environment.

Known historical note: duplicate-looking client RLS policies were noticed. Do not remove or modify them without inspecting the actual database and understanding their behaviour.

### 5.3 Quotes — foundation only

Implemented:

- `quotes` database table.
- Quotes list page.
- New quote page/form.
- API for listing and creating quotes.
- Navigation link.
- Shared TypeScript quote types.

The existing data model includes:

- `blocks` as JSONB.
- `total_amount` as integer cents.
- `status` values: `draft`, `sent`, `signed`, `paid`.
- `org_id` ownership field.
- `client_id` relation.
- `created_at` and `updated_at`.

Shared types previously included:

```ts
export type QuoteStatus = 'draft' | 'sent' | 'signed' | 'paid'

export type Quote = {
  id: string
  org_id: string
  client_id: string
  title: string
  status: QuoteStatus
  blocks: unknown[]
  total_amount: number
  created_at: string
  updated_at: string
}

export type QuoteWithClient = Quote & {
  client: Pick<Client, 'id' | 'name' | 'company'>
}
```

**Historical verification:** creating a quote linked to a client owned by the current user worked. Trying to create a quote with another user's client ID was rejected. User isolation was also reported tested in two browser sessions.

A later code verification report indicated these corrections had been made:
- `zod` added to dependencies because it was imported by the API.
- Empty POST body handled as `{}` so Zod can return field errors.
- Client ownership check explicitly scoped to `org_id`.
- New quote page client query scoped to the authenticated user.
- Lint and production build passed in that earlier environment.

These claims must be checked against the actual GitHub version now cloned on the new Mac. Do not assume every uncommitted change from the old Mac was pushed.

#### Current repository state — 1 December 2026

The current Mac checkout contains the quote foundation in the working tree:

- [x] Quotes list page.
- [x] New quote page and form.
- [x] `POST /api/quotes` creates a draft linked to an authenticated user's client.
- [x] `GET /api/quotes` lists quotes.
- [x] Zod validation for title and client UUID.
- [x] Explicit client ownership check by `org_id`.
- [x] Shared quote and quote-with-client TypeScript types.
- [x] Initial Supabase migration file is present.

The following items are not implemented or verified:

- [ ] Quote detail/edit page.
- [ ] Quote Builder with hero, scope, pricing and terms blocks.
- [ ] Autosave.
- [ ] Shareable client portal.
- [ ] Digital signature.
- [ ] Invoice generation.
- [ ] Stripe payment.
- [ ] End-to-end quote-to-payment journey.

This session inspected the source statically. It did **not** run dependencies, lint, build or browser tests.

### 5.4 Not implemented yet

- Quote Builder / quote editing.
- Autosave.
- Client portal.
- Digital signature.
- Invoice generation.
- Stripe payment flow.
- End-to-end quote-to-payment journey.

---

## 6. Database and Supabase state

The existing Supabase project is intended to be reused. Do not create a new project.

A local migration was previously identified:

```text
20261029000000_initial_schema.sql
```

It defines or was expected to define:
- `clients`
- `quotes`
- `org_id` linked to authenticated users
- foreign keys and constraints
- indexes
- RLS policies
- an `updated_at` trigger/function

The migration's actual applied status on the remote Supabase project was **not confirmed** in the previous environment.

The historical database checks reported that clients and quotes tables existed and RLS isolation had been tested. However, a later audit could not independently inspect the remote project or establish whether the local migration exactly matched the remote schema.

**Important unresolved check:** confirm that the `updated_at` trigger/function exists before implementing quote autosave.

### Supabase environment variables

The application was found to expect:

```env
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_ANON_KEY=
```

Use the Project URL and public/anon key from the existing Supabase project.

- Never use the `service_role` key in browser-exposed variables.
- Never paste credentials into ChatGPT or Copilot chat.
- Never commit `.env.local`.
- Never overwrite an existing `.env.local` without checking it first.

Supabase Authentication URL configuration must include the actual local app URL and callback, for example:

```text
http://localhost:3000
http://localhost:3000/auth/callback
```

If the app uses another port, configure the matching URL.

---

## 7. Previous development-machine audit (historical)

On the previous Mac, Copilot reported:

- macOS 27.0.1, Apple Silicon `arm64`.
- Git 2.54.0.
- Node.js and npm were not installed at the time of that audit.
- `node_modules` was absent.
- `package-lock.json` existed (lockfile version 3).
- Supabase CLI was absent.
- `.env.local` was created locally from an example/template with placeholder values.
- The Supabase URL and public key were not configured yet.
- No migration was run during the audit.
- Lint, build and runtime could not be executed because Node/npm were absent.
- `git diff --check` passed.

The prior recommendation was to install Node.js 24 LTS for macOS ARM64, then verify `node -v`, `npm -v`, `which node` and `which npm`.

This is historical information about the previous Mac. **Do not assume the new Mac has the same state. Inspect it from scratch.**

---

## 8. Critical GitHub transfer warning

The project has now been transferred to a new Mac through GitHub.

This creates an important distinction:

1. Files committed and pushed to GitHub should be present in the new clone.
2. Uncommitted modifications on the previous Mac are not included in GitHub.
3. Untracked files on the previous Mac are not included unless they were explicitly added and committed.
4. `.env.local` is normally ignored by Git and should not be expected to transfer.
5. `node_modules` is not transferred and must be installed on the new Mac with `npm ci`.

In an earlier audit of the previous Mac, Copilot identified pre-existing modified and untracked files, including changes around:
- README
- client and quote pages
- client and quote API routes
- Supabase clients/configuration
- middleware
- Copilot instructions
- migration SQL

Those local changes may or may not have been committed and pushed later. **Their presence in the new Mac must be checked; do not assume they are included.**

As of 1 December 2026, the current checkout at
`/Users/mons/Desktop/Forma/Forma` has the following modified tracked files:

- `README.md`
- `app/(dashboard)/clients/page.tsx`
- `app/(dashboard)/quotes/new/page.tsx`
- `app/(dashboard)/quotes/page.tsx`
- `app/api/clients/route.ts`
- `app/api/quotes/route.ts`
- `lib/supabase/client.ts`
- `lib/supabase/server.ts`
- `middleware.ts`

The following untracked items are also present:

- `.github/`
- `FORMA_Project_Context_and_New_Mac_Setup.md`
- `lib/supabase/config.ts`
- `supabase/migrations/20261029000000_initial_schema.sql`

No reset, clean, checkout or other destructive operation was performed.

Do not run reset, clean, checkout-overwrite or destructive Git commands.

---

## 9. New Mac — immediate setup checklist

This is the immediate prerequisite. Do not start Quote Builder until the current checkout has been installed and verified.

### State of the 1 December 2026 inspection

The repository and key source files are present. Static inspection confirmed:

- Next.js 14.2.35.
- Supabase SSR/JS dependencies.
- Zod dependency.
- Existing client and quote foundation.
- An initial SQL migration.
- Modified tracked files and untracked local files.

The following remain unknown until the machine and environment are checked:

- Node/npm versions.
- Presence and validity of `.env.local`.
- Whether dependencies are installed.
- Whether the app lint/build passes.
- Whether the local Supabase schema matches the migration.
- Whether authentication, clients and quotes work at runtime.

### Step 1 — Inspect the new machine and clone

In VS Code, open the repository root (the directory containing `package.json`).

Ask Copilot Agent to inspect:
- `pwd`
- `git status`
- current branch and remote
- `git log -5 --oneline`
- `git diff`
- untracked files
- Node/npm/Git versions
- `package.json` and `package-lock.json`
- `.gitignore`
- Supabase configuration and migration files

Do not print secrets or `.env.local` contents.

### Step 2 — Node.js and npm

Check whether Node.js/npm are already installed on the new Mac.

If missing, install a compatible Node LTS version (Node 24 LTS was the previous recommendation, but confirm current compatibility first). Prefer an existing version manager if available; otherwise use the official macOS ARM64 installer. Do not create conflicting installations.

Verify:

```bash
node -v
npm -v
which node
which npm
```

### Step 3 — Local environment variables

Check whether `.env.local` exists.

- If it exists, preserve it and verify its variable names without printing values.
- If it does not exist, create it from `.env.local.example` only if that file exists.
- If there is no example, inspect the source code to identify the required variable names.
- Enter the existing Supabase project's URL and public/anon key locally.
- Never ask the user to paste credentials into chat.

### Step 4 — Dependencies

From the repository root:

```bash
npm ci
```

Use the lockfile; do not regenerate it unnecessarily.

Then:

```bash
npm audit
npm run lint
npm run build
```

Do not automatically run `npm audit fix --force` or broad dependency upgrades. Fix only clearly identified, safe issues.

### Step 5 — Supabase

Verify that `.env.local` is read correctly without exposing values.

Use read-only inspection to check the existing Supabase schema, tables, RLS policies, foreign keys and `updated_at` trigger where possible.

Do not:
- create another Supabase project;
- reset the database;
- apply a migration whose status is uncertain;
- recreate tables;
- duplicate or casually alter RLS policies.

If the remote schema cannot be inspected safely, explain how to verify it in the Supabase dashboard and ask for approval before any SQL changes.

### Step 6 — Run locally

After dependencies and environment variables are ready:

```bash
npm run dev
```

Open the exact URL printed by Next.js, usually:

```text
http://localhost:3000
```

Confirm the server starts and the site loads.

### Step 7 — Functional verification

Test and clearly report the status of:

- login page;
- magic-link email request;
- callback and session persistence;
- sign-out;
- dashboard protection;
- client list and creation;
- quote list and creation;
- ownership and RLS isolation.

Distinguish:
- static inspection;
- lint/build success;
- local server startup;
- actual browser/runtime tests;
- actual Supabase-backed functional tests.

Do not claim untested functionality works.

---

## 10. Exact next milestone after the new Mac is ready

Only after the existing application runs and the foundation has been verified, begin the **Quote Builder MVP**.

### Objective

Create an editor for an existing quote at a route such as:

```text
/quotes/[id]/edit
```

Support four block types:

1. `hero`
2. `scope`
3. `pricing`
4. `terms`

### Autosave

- Debounce edits by 800 ms.
- Save through `PATCH /api/quotes/[id]`.
- Show `Saving...`, `Saved ✓` and error/retry states.
- Avoid silently losing edits.
- Clean up pending timers on unmount.

### Validation and security

- Use Zod discriminated unions for the block types.
- Verify quote ownership server-side.
- Preserve Supabase RLS.
- Reject malformed block data.
- Inspect existing code and routes before creating or modifying files.

### Explicit exclusions for this milestone

No drag-and-drop, animation work, templates, AI, collaboration, client portal, signatures, invoices or Stripe.

---

## 11. Working agreement for Copilot Agent

When asking Copilot to prepare the new Mac:

- Ask it to inspect first, then perform safe setup actions.
- It may install dependencies and make minimal non-destructive local fixes.
- It must preserve all Git changes and local files.
- It must not expose secrets.
- It must not modify remote database schema or apply migrations without explicit approval.
- It must explain any required manual action.
- It must report every file changed.
- It must run lint/build and start the app.
- It must stop before implementing new product features.

**Definition of ready:** FORMA installs cleanly, builds, starts locally, connects to the existing Supabase project, and the existing authentication, clients and quotes flows have been verified as far as credentials and safe tests allow.

---

## 12. Important principle

**Build one working, testable layer at a time.** The immediate objective is not to add features; it is to recover a clean, reproducible development environment on the new Mac and verify the existing FORMA foundation.
