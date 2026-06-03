# CoachCast Next Session

Last updated: 2026-06-03

Purpose: compact continuation entry point for new Codex sessions. Read this before `planning/STATE.md` to avoid loading old chat history.

## Start Prompt

```text
Continue CoachCast from C:\Projects\AI\Codex\CoachCast.
Read AGENTS.md and planning/NEXT_SESSION.md first.
Do not crawl the repo.
Use skills only when directly needed.
For the active task, read only the matching acceptance file and directly affected source files.
Before editing, summarize assumptions, affected files, risk, and validation.
```

## Current Snapshot

- Repo: `IsraelEitan/CoachCast`
- Local path: `C:\Projects\AI\Codex\CoachCast`
- Branch at handoff: `codex/supabase-release-readiness-hardening`
- Hosting: Vercel
- Production URL: `https://coachcast-zeta.vercel.app`
- Production Supabase project: `CoachCast` / `jqutwjhdupqmzhnydxzk` in `eu-central-1`
- Staging Supabase project: `CoachCast-Staging` / `ebzjbucqyhpkramomzvp` in `eu-central-1`
- Vercel Preview Supabase env vars point to staging as of 2026-05-31.
- Supabase migrations `202605260001` and `202606030001` are applied to Production and Staging.
- Default validation: `npm run verify`
- Smoke validation with running app: `npm run smoke`

## Product State

- Next.js app shell, landing page, dashboard, onboarding, profile, ideas, and script demo routes exist.
- Supabase Auth, server clients, workspace onboarding, initial schema migration, and generated database types are in place.
- Live authenticated workspace/profile/idea reads use Supabase; demo fallback remains for no-config demo mode.
- `brand_scan` AI job queue, prompt contract, validator, eval fixture, protected worker route, OpenAI adapter, and daily Vercel Cron path exist.
- Supabase helper functions are hardened in private schema `app_private`, and advisor FK indexes exist for app foreign keys.

## Release Blockers

Use `planning/RELEASE_READINESS.md` as the source of truth. Current highest-signal blockers:

- Public email sign-up is blocked by Supabase Auth rate limiting or missing custom SMTP before real users.
- Supabase Auth leaked-password protection is still disabled and should be handled with public sign-up readiness.
- Production observability, privacy/terms, broader security gates, and browser accessibility checks are not complete.

## Recommended Next Task

Handle the public sign-up/Auth readiness blocker:

1. Review `planning/RELEASE_READINESS.md` blocker 1.
2. Decide whether to configure custom SMTP now or keep public sign-up closed.
3. Enable Supabase Auth leaked password protection or explicitly accept the residual risk.
4. Validate public sign-up with a real reachable test inbox once email delivery is intentionally configured.

Why: the database lint/advisor blocker is resolved for database/RLS findings; Auth email and password policy remain the next real-user blocker.

## Suggested Skills

- `supabase` or `supabase-automation` only if Supabase project/config work is active.
- `vercel-deploy` only for deployment or env wiring tasks.
- `postgres-patterns` only for schema, RLS, query, or migration work.
- `frontend-testing` only when adding UI test coverage.
- `production-code-audit` only for explicit review or release hardening.
- `fix-codex-config` only if Codex sandbox/config breaks again.
- `token-optimizer:token-coach` only when context or cost starts drifting again.

## Context Rules

- Do not read old chat transcripts.
- Do not load all planning files by default.
- Do not run broad audits unless requested.
- Do not invoke multiple skills when one task-specific skill is enough.
- Stop and refresh this file when the next task changes materially.

## Local Notes

- This handoff branch is intended to contain the committed release-readiness changes for staging Supabase isolation and DB advisor hardening.
- The prior `codex/improve-signup-failure-states` branch remains separate with its existing sign-up failure-state commit; do not mix it into this branch unless intentionally creating a stacked PR.
- If new local changes appear, inspect them before editing; do not assume they belong to the next task.
- `config_corrected.toml` may exist locally from Codex config repair work. It is not project code and must not be committed.
- Token Optimizer dashboard may be available at `http://127.0.0.1:24843/token-optimizer`.
- Latest protected Preview validation used `https://coachcast-l0fv2dres-israeleitans-projects.vercel.app`; direct `npm run smoke` returned `401` because Vercel Authentication protects Preview, while equivalent `vercel curl` route checks passed.
