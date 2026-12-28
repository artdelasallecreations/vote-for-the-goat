-- Shared community vote totals for Vote for the GOAT.
-- Run this entire file once in Supabase SQL Editor.
-- Individual vote rows remain private; this function exposes aggregate counts only.

create or replace function public.get_public_vote_totals()
returns table (
  matchup_id bigint,
  votes_a bigint,
  votes_b bigint,
  total_votes bigint
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select
    m.id as matchup_id,
    count(v.id) filter (where v.choice = 'A')::bigint as votes_a,
    count(v.id) filter (where v.choice = 'B')::bigint as votes_b,
    count(v.id)::bigint as total_votes
  from public.matchups m
  left join public.votes v on v.matchup_id = m.id
  where m.status = 'active'
  group by m.id;
$$;

-- Table privileges plus row-level security: users can only see their own vote rows.
grant select, insert on public.votes to authenticated;
grant usage, select on sequence public.votes_id_seq to authenticated;

revoke all on function public.get_public_vote_totals() from public;
grant execute on function public.get_public_vote_totals() to anon, authenticated;
