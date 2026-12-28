-- Public opt-in GOAT voter leaderboard.
-- Run once in Supabase SQL Editor. Safe to rerun.
create table if not exists public.voter_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  show_on_leaderboard boolean not null default false,
  updated_at timestamptz not null default now(),
  constraint voter_profiles_username_length check (char_length(username) between 3 and 18),
  constraint voter_profiles_username_format check (username ~ '^[A-Za-z0-9_]+$')
);
create unique index if not exists voter_profiles_username_lower_idx
  on public.voter_profiles (lower(username));
alter table public.voter_profiles enable row level security;
drop policy if exists "Users can view their own voter profile" on public.voter_profiles;
create policy "Users can view their own voter profile" on public.voter_profiles
  for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists "Public can view opted-in voter profiles" on public.voter_profiles;
create policy "Public can view opted-in voter profiles" on public.voter_profiles
  for select to anon, authenticated using (show_on_leaderboard = true);
drop policy if exists "Users can create their own voter profile" on public.voter_profiles;
create policy "Users can create their own voter profile" on public.voter_profiles
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Users can update their own voter profile" on public.voter_profiles;
create policy "Users can update their own voter profile" on public.voter_profiles
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
grant select on public.voter_profiles to anon, authenticated;
grant insert, update on public.voter_profiles to authenticated;

create or replace function public.get_public_voter_leaderboard(p_period text default 'all_time')
returns table (
  username text,
  votes_count bigint,
  arenas_count bigint,
  active_days bigint
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select
    p.username,
    count(v.id)::bigint as votes_count,
    count(distinct m.category_id)::bigint as arenas_count,
    count(distinct (v.created_at at time zone 'America/Chicago')::date)::bigint as active_days
  from public.voter_profiles p
  join public.votes v on v.user_id = p.user_id
  join public.matchups m on m.id = v.matchup_id
  where p.show_on_leaderboard = true
    and (p_period <> 'week' or v.created_at >= now() - interval '7 days')
  group by p.user_id, p.username
  having count(v.id) > 0
  order by votes_count desc, arenas_count desc, active_days desc, p.username asc
  limit 25;
$$;
revoke all on function public.get_public_voter_leaderboard(text) from public;
grant execute on function public.get_public_voter_leaderboard(text) to anon, authenticated;
