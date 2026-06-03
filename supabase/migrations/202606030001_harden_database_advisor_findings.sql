create schema if not exists app_private;

revoke all on schema app_private from public;
grant usage on schema app_private to authenticated;

alter function public.set_updated_at()
  set search_path = public, pg_temp;

alter function public.create_owner_membership()
  set schema app_private;

alter function app_private.create_owner_membership()
  set search_path = public, pg_temp;

revoke all on function app_private.create_owner_membership() from public, anon, authenticated;

alter function public.is_workspace_member(uuid)
  set schema app_private;

alter function app_private.is_workspace_member(uuid)
  set search_path = public, pg_temp;

revoke all on function app_private.is_workspace_member(uuid) from public, anon;
grant execute on function app_private.is_workspace_member(uuid) to authenticated;

create index if not exists ai_jobs_created_by_idx
  on public.ai_jobs(created_by);

create index if not exists content_ideas_brand_profile_id_idx
  on public.content_ideas(brand_profile_id);

create index if not exists script_drafts_content_idea_id_idx
  on public.script_drafts(content_idea_id);
