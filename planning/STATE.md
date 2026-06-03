# CoachCast Delivery State

Last updated: 2026-06-03

## Low-Token Continuation

Start new Codex sessions from `planning/NEXT_SESSION.md`. It is the compact handoff for current state, next task, suggested skills, and context limits.

Do not use old chat history as project memory. If `planning/NEXT_SESSION.md` is stale, refresh it from this file and `planning/RELEASE_READINESS.md`, then continue from the refreshed handoff.

## Current Production State

- Repository: `IsraelEitan/CoachCast`
- Default branch: `main`
- Production URL: `https://coachcast-zeta.vercel.app`
- Hosting: Vercel
- CI: GitHub Actions `Validate app`
- Production smoke: GitHub Actions `Deployment Smoke`
- Current version: `0.1.0`

## Current Product State

- Next.js app shell is live.
- Landing page, app dashboard, onboarding, profile, ideas, and script demo routes exist.
- Mock fixtures drive the first product flow.
- Supabase dependencies, typed clients, session proxy, auth routes, workspace onboarding actions, and initial schema migration are in the repo.
- Supabase cloud projects exist: Production `CoachCast` / `jqutwjhdupqmzhnydxzk` and Staging `CoachCast-Staging` / `ebzjbucqyhpkramomzvp`, both in `eu-central-1`.
- Vercel Supabase env vars are configured so Production targets Production Supabase and Preview targets Staging Supabase.
- Supabase migrations `202605260001` and `202606030001` are applied to Production and Staging.
- Live Supabase TypeScript types have been generated into `src/lib/supabase/database.types.ts`.
- Supabase Auth URL configuration is complete for production, local development, and Vercel preview redirects.
- Supabase helper functions are hardened in private schema `app_private`, and advisor FK indexes exist for app foreign keys.
- Production was redeployed after env setup: `dpl_EgRR5RQqPzUYUsTDJCaG99qQQm54`.
- Live production auth/workspace write validation passed with a confirmed test user; the test user and workspace were cleaned up.
- Live workspace, brand profile, and content idea reads use authenticated Supabase server queries; demo fixtures remain only for no-config demo mode.
- Authenticated workspaces can queue a `brand_scan` AI job; the protected worker route processed a live production `brand_scan` job against disposable test data and wrote a ready brand profile.
- `brand_scan` has a versioned prompt contract, output validator, eval fixtures, protected worker route, OpenAI adapter, production env config, live E2E validation, and a daily Vercel Cron invocation path. High-volume locking is still open.

## Active Delivery Focus

Phase: Supabase/Auth foundation to real workspace onboarding.

Current acceptance package:

- `planning/acceptance/auth-workspace-onboarding.md`
- `planning/acceptance/brand-scan-job-queue.md`
- `planning/acceptance/brand-scan-contract.md`
- `planning/acceptance/brand-scan-worker.md`

Current release gate:

- `planning/RELEASE_READINESS.md`

Immediate next engineering goals:

1. Resolve public self-service sign-up readiness by configuring custom SMTP or keeping public sign-up closed, and enable or explicitly accept Supabase Auth leaked password protection.
2. Monitor the daily Vercel Cron worker path and decide when the product needs a more frequent schedule or a later queue service.
3. Add the next AI pipeline slice after `brand_scan` only with a prompt contract, eval fixture, and worker validation plan.
4. Add production observability, privacy/terms, broader security gates, and browser accessibility checks before real users.

## Validation Baseline

Default local validation:

```bash
npm run verify
```

Additional validation when a server is running:

```bash
npm run smoke
```

Production deployment validation:

- GitHub `Validate app`
- Vercel deployment status
- GitHub `Deployment Smoke`

## Known Gaps

- Real-user release blockers are tracked in `planning/RELEASE_READINESS.md`.
- Supabase database lint/advisor findings for DB/RLS posture were resolved on 2026-06-03; the remaining Auth leaked-password warning is tracked under public sign-up readiness.
- Public self-service sign-up returned `sign-up-failed` while direct Supabase Auth sign-up returned HTTP 429 on 2026-05-28 and again on 2026-05-31, so the email sign-up path needs custom SMTP or an explicit decision to keep public sign-up closed.
- Rube, Composio, and Supabase MCP servers are present in Codex config, but their tools are not currently exposed in the callable tool list.
- Preview uses Staging Supabase, but direct Preview smoke against Vercel-protected URLs returns `401`; use `vercel curl` for protected Preview route checks.
- Brand scan worker execution is live-validated behind a protected API route with a daily Vercel Cron invocation path; idea generation is not implemented.
- Optional local pre-push hook is committed in `.githooks/`; run `npm run hooks:install` to enable it locally.
- CI has dependency audit and a lightweight committed-secret scan; broader SAST/SBOM/image scanning are future hardening steps.
- Brand scan has prompt contract/eval tests; remaining AI job kinds still need contracts and eval coverage.
- Brand scan worker uses optimistic claim/update without a database transaction or `SKIP LOCKED` RPC; this is acceptable for controlled testing, not high-volume external beta.
- No browser accessibility or visual regression suite is implemented yet.

## Decision Log

### 2026-05-27: Promote Agent Workflow Into Repo Rules

Decision: add `AGENTS.md`, `CLAUDE.md`, planning state, acceptance scaffolding, and a `verify` script.

Why: skills and chat instructions are useful, but recurring delivery rules must live in the repo so future agent sessions inherit the same operating model.

### 2026-05-27: Add Risk Tiers And First Security Gate

Decision: add low/medium/high risk tiers, richer work intake, PR evidence fields, and a lightweight secret scan in `npm run verify` and CI.

Why: agentic PRs should be evidence packages. Trust should come from context, guardrails, verification, traceability, and human approval by risk.

### 2026-05-27: Define Auth And Workspace Onboarding Acceptance

Decision: create a dedicated acceptance package for the first real Supabase-backed user flow before implementing auth or workspace writes.

Why: auth, RLS, and workspace data boundaries are high-risk areas. A written work intake keeps scope explicit and gives the implementation PR a testable contract.

### 2026-05-27: Add Auth Routes And Workspace Onboarding Flow

Decision: add sign-in, sign-up, sign-out, request-time app route protection, and workspace creation server actions while keeping demo fallback behavior when Supabase environment variables are missing.

Why: CoachCast needs a real tenant boundary before user content or AI outputs can be stored. The fallback keeps CI, previews, and demo routes stable until the live Supabase project is connected.

### 2026-05-27: Create Supabase Cloud Project

Decision: create the managed Supabase project `CoachCast` in `eu-central-1` with ref `jqutwjhdupqmzhnydxzk`.

Why: the app needs a real Auth/Postgres/RLS target before validating workspace onboarding in production. Database password and key setup remain manual/secret-handled steps.

### 2026-05-27: Apply Live Supabase Schema

Decision: link the repo to Supabase project `jqutwjhdupqmzhnydxzk`, apply migration `202605260001`, and generate live TypeScript schema types.

Evidence: remote migration history matches local migration `202605260001`; a read-only schema check found 6 application tables, RLS enabled on all 6, and 24 public policies.

Why: live auth and workspace onboarding need the real tenant-isolated schema before browser validation or production rollout.

### 2026-05-28: Configure Production Supabase Auth

Decision: configure Vercel Supabase variables for Production, Development, and Preview; configure Supabase Auth redirect URLs; redeploy production to `dpl_EgRR5RQqPzUYUsTDJCaG99qQQm54`.

Evidence: production smoke passed; `/app` returns a 307 redirect to `/auth/sign-in?next=%2Fapp`; sign-in and sign-up server actions return validation redirects instead of `missing-config`.

Why: production must be rebuilt after `NEXT_PUBLIC_` env changes so protected routes use live Supabase auth instead of demo fallback mode.

### 2026-05-28: Validate Production Sign-In And Workspace Creation

Decision: create a confirmed Supabase Auth test user through the Admin API, sign in through the production app, create a workspace through production onboarding, verify owner membership, and delete the test user.

Evidence: production sign-in redirected to `/app`; `/app` redirected the no-workspace user to `/app/onboarding`; workspace creation redirected to `/app?status=workspace-created`; database verification found the workspace and `owner` membership; dashboard rendered the workspace name; cleanup left 0 matching Auth users and 0 matching workspaces.

Why: this proves the deployed app, Supabase cookies, RLS-backed workspace insert, owner-membership trigger, and protected routing work together without leaving production test data behind.

### 2026-05-28: Replace First Workspace Mock Reads

Decision: add authenticated server-side workspace content queries for `brand_profiles` and `content_ideas`, keep fixtures only for no-config demo mode, and show empty states for live workspaces without generated AI rows.

Evidence: mapper tests cover Supabase row-to-UI conversion; lint, TypeScript, and unit tests pass locally.

Why: real trainers should never see fixture content presented as their own AI output. The app should either show tenant-scoped data from Supabase or clearly say that generation has not happened yet.

### 2026-05-28: Queue Brand Scan Jobs

Decision: add a server action that creates `brand_scan` rows in `ai_jobs` through the authenticated Supabase user session, avoid duplicate active jobs for normal repeated submits, and show latest job status on dashboard/profile screens.

Evidence: brand scan input/status tests, lint, TypeScript, and unit tests pass locally.

Why: the AI pipeline needs durable, workspace-scoped job records before model calls or background workers are connected. This gives us traceability without adding model risk yet.

### 2026-05-28: Define Brand Scan Prompt Contract

Decision: add `brand-scan:v1` prompt messages, a structured output contract, output validation, and eval fixtures for trainer, gym, safety, and edge-case inputs.

Evidence: prompt contract tests prove versioning, schema inclusion, safe-output acceptance, unsafe-output rejection, prompt-version drift rejection, and eval fixture coverage.

Why: the worker should not call a model until the AI boundary is explicit, testable, and safety-aware.

### 2026-05-28: Add Protected Brand Scan Worker Route

Decision: add a disabled-by-default `POST /api/ai-jobs/brand-scan/run` route guarded by `AI_WORKER_SECRET`, Supabase service config, and OpenAI config.

Evidence: worker tests cover idle, invalid input, success, and invalid output paths. OpenAI adapter tests cover strict Structured Outputs request shape and provider error handling.

Why: CoachCast needs an operator-controlled path from queued jobs to validated brand profiles before adding scheduling, broader AI jobs, or real-user traffic.

### 2026-05-28: Validate Live Brand Scan Worker

Decision: configure production `AI_WORKER_SECRET`, `OPENAI_API_KEY`, and `OPENAI_BRAND_SCAN_MODEL`, deploy the protected worker route, create a disposable Supabase Auth user/workspace/job fixture, run the production worker, and clean up the fixture.

Evidence: unauthenticated worker calls returned `401`; authenticated empty-queue worker calls returned `{"status":"idle"}`; one production E2E retry processed job `f7da2ade-225b-4f7d-828b-9f46c8410b7d` and wrote profile `fa511130-f8e9-42c3-82b8-c7ae09eedaf9`; cleanup deleted the disposable auth user and left 0 auth users, 0 workspaces, 0 AI jobs, and 0 brand profiles. Production smoke passed after deployment.

Why: this proves the deployed app, Vercel server-only env config, Supabase service-role worker path, OpenAI Responses API adapter, output validation, and database write path work together before real-user data enters the system.

### 2026-05-26: Supabase Foundation Merged

Decision: add Supabase clients, session proxy, initial RLS migration, and schema tests before building auth UI.

Why: the app needs a tenant-safe data contract before real trainer data or AI outputs are stored.

### 2026-05-31: Adopt Low-Token Continuation Workflow

Decision: add `planning/NEXT_SESSION.md` as the compact session entry point and add context-budget rules to `AGENTS.md`.

Why: Token Optimizer showed the main cost driver was long-session context fill and repeated compaction, not project instruction size. Future sessions should load a small task packet instead of inheriting long chat history.

### 2026-05-31: Isolate Vercel Preview With Staging Supabase

Decision: create Supabase project `CoachCast-Staging` / `ebzjbucqyhpkramomzvp` in `eu-central-1` and point Vercel Preview Supabase env vars at staging while leaving Production env vars on `CoachCast` / `jqutwjhdupqmzhnydxzk`.

Evidence: Preview validation used protected Vercel route checks with `vercel curl`, signed in with a staging-only confirmed user, created an onboarding workspace in staging, verified matching production counts stayed 0, and cleaned up staging test data.

Why: preview deployments and migration validation need an isolated database/Auth target before real users or serious preview testing.

### 2026-06-03: Harden Supabase Advisor Findings

Decision: add migration `202606030001_harden_database_advisor_findings.sql` to move helper functions into private schema `app_private`, set stable function search paths, restrict helper grants, and add FK indexes flagged by Supabase advisors.

Evidence: Production and Staging `npx supabase db lint --linked --level warning --fail-on none` passed with no schema errors; advisors no longer report mutable function search paths, executable security definer helpers for anon/authenticated, or unindexed foreign keys; post-migration sign-in/onboarding validations passed in Production and Preview with test data cleanup.

Why: database security and performance advisor findings should be resolved before real trainer data enters the system.
