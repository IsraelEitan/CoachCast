# Staging Supabase And Vercel Preview

## Work Intake

Problem statement:

- CoachCast currently has one Supabase project backing Production, Preview, and Development.
- Preview deployments need an isolated staging database before serious auth, migration, AI worker, or release testing continues.
- Production Supabase data and keys must remain untouched while Preview is rewired.

Expected behavior:

- A dedicated staging Supabase project exists in the intended organization and region.
- All app migrations are applied to staging.
- Vercel Preview uses only staging Supabase browser and server keys.
- Vercel Production continues to use the production Supabase project.
- Preview auth redirects support Vercel preview origins and local development origins as needed.
- Preview validation can create and clean up staging-only auth users, workspaces, memberships, AI jobs, and brand profiles.

Constraints:

- Do not change Production env vars while wiring Preview.
- Do not expose `SUPABASE_SECRET_KEY` or legacy `SUPABASE_SERVICE_ROLE_KEY` to browser code.
- Do not store real keys, tokens, passwords, or SMTP credentials in repo files.
- Keep migrations backward-compatible and apply them to staging before using Preview.
- Preserve demo/no-Supabase fallback behavior for CI and local runs without live env vars.
- Treat custom SMTP as a separate release blocker unless explicitly approved in the same implementation packet.

Risk tier:

- High for implementation, because this touches infrastructure, secrets, auth redirects, production/preview separation, and database migration posture.
- Low for this acceptance document.

Test expectations:

- `npm run verify` must pass after any code or schema change.
- `npm run smoke` should pass against the selected Preview URL after deployment.
- Manual validation must prove Preview writes to staging and not production.
- Staging test data must be cleaned up or intentionally retained with labels.

## Goal

Make Vercel Preview safe for realistic product testing by isolating it from production Supabase data, keys, auth users, and AI worker side effects.

## In Scope

- Create or select a dedicated staging Supabase project.
- Apply all repo migrations to staging.
- Generate or verify TypeScript database types against staging if the schema differs.
- Configure Vercel Preview environment variables for staging Supabase.
- Confirm Vercel Production environment variables still target production Supabase.
- Configure staging Supabase Auth site URL and redirect allow-list for Preview and local validation.
- Validate Preview sign-in, sign-up or confirmed-user sign-in, onboarding, workspace creation, RLS-backed reads, sign-out, and staging cleanup.
- Document staging ownership, project ref, region, key rotation expectations, and rollback notes.

## Out Of Scope

- Custom SMTP setup for public email delivery.
- Production Supabase key rotation unless a leak or mismatch is discovered.
- Destructive production data changes.
- Billing, team invitations, uploads, or payment setup.
- Enabling live OpenAI worker calls in Preview unless approved as a separate step.
- Changing CI/CD gates beyond documenting the Preview validation path.

## Environment Ownership

Production Supabase:

- Purpose: real production app environment.
- Vercel target: Production only.
- Env vars expected to remain production-scoped:
  - `NEXT_PUBLIC_SUPABASE_URL`
  - `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
  - `SUPABASE_SECRET_KEY`
  - legacy fallbacks only if still required: `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`

Staging Supabase:

- Purpose: Preview deployment validation and pre-release testing.
- Vercel target: Preview only.
- Env vars expected to use staging values:
  - `NEXT_PUBLIC_SUPABASE_URL`
  - `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
  - `SUPABASE_SECRET_KEY`
  - optional worker values only if live Preview workers are approved: `AI_WORKER_SECRET`, `CRON_SECRET`, `OPENAI_API_KEY`, `OPENAI_BRAND_SCAN_MODEL`

Development:

- Purpose: local development and smoke testing.
- May remain no-config demo mode by default.
- Local live-Supabase testing should use `.env.local` or shell env vars that are not committed.

## Affected Areas

- Routes: `/auth/sign-in`, `/auth/sign-up`, `/app`, `/app/onboarding`, `/app/profile`, `/api/ai-jobs/brand-scan/run` if worker validation is included.
- Components: auth and onboarding pages only through existing flows.
- Server/API: Supabase SSR clients, service-role worker client, auth server actions, workspace server actions.
- Database: all migrations under `supabase/migrations/`.
- Environment: Supabase project settings and Vercel Preview env vars.
- CI/CD: Vercel Preview deployment configuration and manual smoke target.

## Proposed Implementation Phases

1. Inventory current Production and Preview env names without printing secret values.
2. Create or select the staging Supabase project and record non-secret metadata.
3. Apply repo migrations to staging and verify schema/RLS policy posture.
4. Configure staging Auth URLs and redirect allow-list.
5. Set Vercel Preview env vars to staging values, leaving Production unchanged.
6. Trigger or use a Vercel Preview deployment.
7. Validate Preview auth, workspace onboarding, RLS reads, and cleanup.
8. Update release readiness evidence and next-session notes.

## Acceptance Criteria

- [x] Staging Supabase project metadata is documented without secrets: name, ref, region, owner, and intended use.
- [x] Staging has all repo migrations applied.
- [x] Staging schema has expected app tables, RLS enabled, and workspace membership policies present.
- [x] Vercel Preview `NEXT_PUBLIC_SUPABASE_URL` points to staging.
- [x] Vercel Preview `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` uses the staging publishable key.
- [x] Vercel Preview `SUPABASE_SECRET_KEY` uses the staging server-side secret and is not exposed to the browser.
- [x] Vercel Production Supabase env vars still point to the production project after Preview wiring.
- [x] Supabase Auth redirect settings allow the tested Preview URL and required local callback origins.
- [x] Preview sign-in succeeds with a staging-only confirmed user, or Preview sign-up succeeds if email delivery is intentionally configured for staging.
- [x] Preview onboarding creates a staging-only workspace and owner membership.
- [x] Preview dashboard/profile reads use staging data and do not show production test data.
- [x] Staging test user, workspace, memberships, AI jobs, and brand profiles are cleaned up or intentionally retained with labels.
- [x] `npm run verify` passes after any repo change.
- [ ] `npm run smoke` passes against the selected Preview URL.
- [x] Release readiness blocker 2 is updated with validation evidence or remaining gaps.

Note: direct `npm run smoke` against `https://coachcast-l0fv2dres-israeleitans-projects.vercel.app` returned `401` because Vercel Authentication protects Preview. Equivalent protected checks with `vercel curl` passed.

## Validation Plan

Automated:

```bash
npm run security:secrets
npm run verify
$env:SMOKE_BASE_URL="https://<preview-deployment>"; npm run smoke
```

Manual:

- Verify Vercel Preview env var names and targets without displaying secret values.
- Verify Vercel Production env var targets remain production-scoped.
- Verify staging Supabase Auth redirect allow-list includes the tested Preview deployment.
- Create or use a staging-only test Auth user.
- Sign in on the Preview deployment.
- Complete onboarding and confirm a workspace plus owner membership exist in staging.
- Confirm the same staging test data does not exist in production.
- Sign out and confirm protected routes redirect appropriately.
- Delete or label staging test data.

## Risks

- A Preview env var could accidentally point to production and allow test writes into production data.
- A production env var could be changed while wiring Preview.
- Service-role keys could be placed in a public `NEXT_PUBLIC_` variable.
- Supabase Auth redirect settings could make Preview sign-up or confirmation links fail.
- Applying migrations to the wrong project could mutate production.
- Live Preview worker calls could consume OpenAI quota or write generated content unexpectedly.

## What Was Not Tested

- This document does not configure or validate external infrastructure.
- Public self-service email sign-up remains blocked until SMTP or provider-rate-limit behavior is resolved.
- Live AI worker execution in Preview requires a separate approval decision if it uses real OpenAI credentials.

## Breaking Changes

- None expected for this document.
- Implementation must not break Production auth, production worker execution, local no-config demo mode, or CI.

## Rollback

- For this document, revert the PR.
- For implementation, restore Vercel Preview Supabase env vars to their prior values if Preview auth breaks.
- If staging migrations fail, discard the staging project or restore it from the known-good migration baseline.
- If a Production env var is changed by mistake, immediately restore the prior production value and redeploy Production.
- Delete staging test users and workspace rows unless they are intentionally retained and labeled.
