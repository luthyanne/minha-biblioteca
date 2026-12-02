begin;

create table public.library_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null check (jsonb_typeof(state) = 'object'),
  revision uuid not null
);

alter table public.library_backups enable row level security;
revoke all on public.library_backups from anon, authenticated;
grant select, insert on public.library_backups to authenticated;
grant update (state, revision) on public.library_backups to authenticated;

create policy "Read own backup" on public.library_backups
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "Create own backup" on public.library_backups
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Update own backup" on public.library_backups
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

commit;
