# Supabase Foundation

CoachCast uses Supabase for authentication, workspace-scoped Postgres data, and Row Level Security.

## Why This Exists

The product needs each trainer, gym, or studio to have an isolated workspace. AI outputs such as brand profiles, content ideas, scripts, and render plans must never leak between workspaces. Supabase gives us Auth, Postgres, RLS, generated types, and a managed path to production without adding a custom auth service.

## Current Scope

This foundation adds:

- Supabase SSR/browser/service clients under `src/lib/supabase`
- a Next.js `src/proxy.ts` session refresh hook that no-ops until Supabase env vars exist
- sign-in, sign-up, sign-out, and workspace onboarding server actions
- request-time app route protection once Supabase env vars are configured
- migrations in `supabase/migrations`
- tests that guard the RLS and AI job contract

The app still runs without Supabase credentials so CI, previews, and mocked UX stay stable while the live Supabase project is connected.

## Cloud Projects

Production Supabase project:

```text
Name: CoachCast
Project ref: jqutwjhdupqmzhnydxzk
Region: eu-central-1
URL: https://jqutwjhdupqmzhnydxzk.supabase.co
```

Staging Supabase project:

```text
Name: CoachCast-Staging
Project ref: ebzjbucqyhpkramomzvp
Region: eu-central-1
URL: https://ebzjbucqyhpkramomzvp.supabase.co
Owner: Supabase organization cddevabxopkgdivkfvde / Vercel team israeleitans-projects
Purpose: Vercel Preview validation and pre-release testing
```

Database passwords and API keys are private operator state. Do not commit them, paste them into chat, or store them in repo files. Use the Supabase dashboard password reset or API key rotation flow if a value is lost or exposed.

Current live schema status:

- migrations `202605260001` and `202606030001` are applied to Production and Staging
- 6 application tables exist
- RLS is enabled on all 6 application tables
- 24 public RLS policies exist
- `src/lib/supabase/database.types.ts` matches generated Staging types as of 2026-05-31
- helper functions used by triggers and RLS live in a private schema after `202606030001`
- FK advisor indexes exist for `ai_jobs.created_by`, `content_ideas.brand_profile_id`, and `script_drafts.content_idea_id`
- Vercel Production Supabase env vars point to Production
- Vercel Preview Supabase env vars point to Staging
- Supabase Auth URL configuration is complete for Production, local development, and Vercel Preview redirects
- production deployment `dpl_EgRR5RQqPzUYUsTDJCaG99qQQm54` was built after env setup
- production sign-in and workspace creation were validated with a confirmed test user and cleaned up
- live app routes read `workspaces`, `brand_profiles`, and `content_ideas` through authenticated Supabase server queries
- live workspaces can queue `brand_scan` jobs in `ai_jobs` through authenticated Supabase server actions
- `brand_scan` has a versioned prompt contract, output validator, and eval fixtures
- a protected brand scan worker route can claim queued jobs, validate OpenAI output, and write `brand_profiles` when server-only config is present

## Environment Variables

Use the current Supabase key names for new projects:

```text
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=
SUPABASE_SECRET_KEY=
```

Legacy fallbacks are supported for existing Supabase projects while Supabase keeps those key types available:

```text
NEXT_PUBLIC_SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=
```

Only variables prefixed with `NEXT_PUBLIC_` can be used in browser code. Secret keys are server-only.

The protected brand scan worker also needs these server-only values before it can run:

```text
OPENAI_API_KEY=
OPENAI_BRAND_SCAN_MODEL=gpt-5.4-mini
AI_WORKER_SECRET=
CRON_SECRET=
```

`AI_WORKER_SECRET` is a caller secret for operator-triggered `POST /api/ai-jobs/brand-scan/run` calls. `CRON_SECRET` is the caller secret Vercel Cron sends to `GET /api/ai-jobs/brand-scan/run`. Neither value is a user auth token, and neither must be exposed to browser code.

## Data Model

Core tables:

- `workspaces`: trainer, gym, or studio account boundary
- `workspace_members`: user membership and role inside a workspace
- `brand_profiles`: AI-produced voice, audience, offer, and safety context
- `content_ideas`: generated short-form content concepts
- `script_drafts`: teleprompter scripts, captions, hashtags, and shot lists
- `ai_jobs`: asynchronous pipeline jobs for scans, idea generation, script generation, render planning, and publish planning

Every application table has RLS enabled. Workspace-scoped content uses `public.is_workspace_member(workspace_id)` to enforce tenant isolation.

## Next Implementation Steps

1. Recheck public self-service sign-up after Supabase Auth rate limiting clears, or configure custom SMTP before real users.
2. Enable Supabase Auth leaked password protection before public sign-up or explicitly accept the residual risk.
3. Monitor the daily Vercel Cron worker path and decide when to move to a more frequent schedule or a later queue service.
4. Add the next AI pipeline slice only after defining a prompt contract, eval fixture, and worker validation plan.

## Operator Setup Commands

Run these from the repository root. Enter secrets only in the local terminal or provider dashboard.

```powershell
npx supabase link --project-ref jqutwjhdupqmzhnydxzk
npx supabase db push --linked
npx supabase gen types --project-id jqutwjhdupqmzhnydxzk --schema public --lang typescript | Out-File -FilePath src/lib/supabase/database.types.ts -Encoding utf8
```

Vercel requires these Supabase variables for each target environment. Production uses the Production project values; Preview uses the Staging project values.

```text
NEXT_PUBLIC_SUPABASE_URL=<matching Supabase project URL>
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=<from Supabase Project Settings > API>
SUPABASE_SECRET_KEY=<from Supabase Project Settings > API>
```

Add the worker variables only to environments where the protected worker should be callable:

```text
OPENAI_API_KEY=<from OpenAI platform>
OPENAI_BRAND_SCAN_MODEL=gpt-5.4-mini
AI_WORKER_SECRET=<generate a long random value>
CRON_SECRET=<generate a long random value>
```

Use `vercel env add` interactively for secret values so keys are not printed into shell history or agent logs.

```powershell
npx vercel env add NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY production
npx vercel env add SUPABASE_SECRET_KEY production
npx vercel env add NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY development
npx vercel env add SUPABASE_SECRET_KEY development
npx vercel env add NEXT_PUBLIC_SUPABASE_URL preview
npx vercel env add NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY preview
npx vercel env add SUPABASE_SECRET_KEY preview
```

Do not add `OPENAI_API_KEY`, `AI_WORKER_SECRET`, or `CRON_SECRET` to Preview until live Preview worker execution is approved.

## Supabase Auth URL Configuration

Configure these in Supabase Dashboard > Authentication > URL Configuration:

```text
Site URL:
https://coachcast-zeta.vercel.app

Additional Redirect URLs:
https://coachcast-zeta.vercel.app/**
http://localhost:3000/**
https://coachcast-*-israeleitans-projects.vercel.app/**
```

Supabase allows wildcards for preview URLs, but production should use exact redirect paths where practical.

Staging Auth URL configuration as of 2026-05-31:

```text
Site URL:
https://coachcast-git-codex-improve-signup-8c7750-israeleitans-projects.vercel.app

Additional Redirect URLs:
http://localhost:3000/**
http://127.0.0.1:3000/**
https://coachcast-*-israeleitans-projects.vercel.app/**
```

## Staging Preview Validation

Validation completed on 2026-05-31 against Preview deployment `dpl_FWMQo9w1vRn6j1dvYLk3MQjxfVcY`:

- `https://coachcast-l0fv2dres-israeleitans-projects.vercel.app` was built after Preview Supabase env vars were rewired to Staging.
- Staging migration history includes `202605260001`.
- Staging schema has 6 app tables with RLS enabled and 24 public policies.
- Generated Staging types match the checked-in database types.
- Protected route smoke with `vercel curl` passed for `/api/health`, `/`, `/app`, `/app/onboarding`, and `/app/scripts/demo`.
- `npm run smoke` against the protected Preview URL returned `401` on `/api/health`; use `vercel curl` or a configured Vercel protection bypass for protected Preview smoke.
- A confirmed staging-only user signed in through Preview, completed onboarding, and created one workspace plus one owner membership in Staging.
- The same validation user and workspace were absent from Production.
- Cleanup deleted the staging user and verified 0 matching users, workspaces, memberships, AI jobs, and brand profiles remained.

Database advisor hardening validation completed on 2026-06-03:

- `202606030001_harden_database_advisor_findings.sql` applied to Staging.
- Staging lint returned no schema errors.
- Staging advisors no longer report function search-path, security-definer RPC exposure, or unindexed-FK findings.
- Staging Preview sign-in/onboarding still created and rendered a workspace after helper functions moved into `app_private`.
- The staging validation user/workspace was cleaned up.

## Production Validation

Non-mutating production checks completed on 2026-05-28:

- `npm run smoke` passed against `https://coachcast-zeta.vercel.app`
- `/app` returned `307` to `/auth/sign-in?next=%2Fapp`
- sign-in with missing fields returned `/auth/sign-in?status=missing-fields`
- sign-up with a short password returned `/auth/sign-up?status=invalid-sign-up`
- no production check returned `missing-config`

Production write validation completed on 2026-05-28:

- created a confirmed test user through Supabase Admin API
- signed in through the production app and received `/app`
- verified `/app` redirected the no-workspace user to `/app/onboarding`
- created a workspace through the production onboarding server action
- verified the workspace row and `owner` membership in Supabase
- verified the production dashboard rendered the workspace name
- deleted the test Auth user and verified 0 matching users/workspaces remained

The public self-service sign-up email flow still needs a later check. During validation, app sign-up returned `sign-up-failed` and direct Supabase Auth sign-up returned HTTP 429, consistent with provider-side sign-up/email rate limiting.

Database advisor hardening validation completed on 2026-06-03:

- `202606030001_harden_database_advisor_findings.sql` applied to Production.
- Production lint returned no schema errors.
- Production advisors no longer report function search-path, security-definer RPC exposure, or unindexed-FK findings.
- Production sign-in/onboarding still created and rendered a workspace after helper functions moved into `app_private`.
- Cleanup verified 0 matching users, workspaces, memberships, AI jobs, and brand profiles remained.
- Production advisors still report Auth leaked-password protection disabled; this is tracked under public sign-up readiness.
- Production advisors may report the new FK indexes as unused until real usage accumulates. Keep them unless query-plan evidence shows they are harmful.
