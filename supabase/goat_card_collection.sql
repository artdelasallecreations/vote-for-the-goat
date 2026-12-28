-- Vote for the GOAT: collectible card album
-- Run once in Supabase SQL Editor. Safe to rerun.
-- Cards are permanently earned from real account voting milestones.
-- Users can read their own collection but cannot award cards to themselves.

create table if not exists public.goat_card_catalog (
  card_slug text primary key,
  title text not null,
  subtitle text not null,
  rarity text not null check (rarity in ('Common','Rare','Epic','Legendary')),
  card_number integer not null unique,
  unlock_votes integer not null default 0,
  unlock_categories integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  check (unlock_votes >= 0 and unlock_categories >= 0)
);

create table if not exists public.user_goat_cards (
  user_id uuid not null references auth.users(id) on delete cascade,
  card_slug text not null references public.goat_card_catalog(card_slug) on delete restrict,
  earned_at timestamptz not null default now(),
  primary key (user_id, card_slug)
);

create index if not exists user_goat_cards_user_idx
  on public.user_goat_cards(user_id, earned_at desc);

alter table public.goat_card_catalog enable row level security;
alter table public.user_goat_cards enable row level security;

drop policy if exists "Anyone can view active GOAT cards" on public.goat_card_catalog;
create policy "Anyone can view active GOAT cards"
  on public.goat_card_catalog for select to anon, authenticated
  using (is_active = true);

drop policy if exists "Users can view their own GOAT card collection" on public.user_goat_cards;
create policy "Users can view their own GOAT card collection"
  on public.user_goat_cards for select to authenticated
  using (user_id = (select auth.uid()));

grant select on public.goat_card_catalog to anon, authenticated;
grant select on public.user_goat_cards to authenticated;

insert into public.goat_card_catalog
  (card_slug,title,subtitle,rarity,card_number,unlock_votes,unlock_categories)
values
  ('first-vote','The First Ballot','Every collection begins somewhere.','Common',1,1,0),
  ('getting-started','The Contender','Ten votes. The journey is underway.','Common',2,10,0),
  ('regular-voter','The Regular','Twenty-five votes and counting.','Rare',3,25,0),
  ('goat-fan','GOAT Fan','Fifty votes for the debates that matter.','Rare',4,50,0),
  ('century-club','Century Club','One hundred votes. A true regular.','Epic',5,100,0),
  ('arena-explorer','Arena Explorer','You have competed across three categories.','Common',6,0,3),
  ('wide-ranging','The All-Rounder','Five categories explored.','Rare',7,0,5),
  ('world-of-goats','World of GOATs','Ten categories explored. A true collector.','Legendary',8,0,10)
on conflict (card_slug) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  rarity = excluded.rarity,
  card_number = excluded.card_number,
  unlock_votes = excluded.unlock_votes,
  unlock_categories = excluded.unlock_categories,
  is_active = true;

create or replace function public.sync_goat_card_rewards()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_vote_count integer := 0;
  v_category_count integer := 0;
  v_inserted integer := 0;
begin
  if v_user_id is null then
    raise exception 'You must be signed in to collect GOAT cards.';
  end if;

  select count(*)::integer, count(distinct m.category_id)::integer
    into v_vote_count, v_category_count
  from public.votes v
  join public.matchups m on m.id = v.matchup_id
  where v.user_id = v_user_id;

  insert into public.user_goat_cards(user_id, card_slug)
  select v_user_id, c.card_slug
  from public.goat_card_catalog c
  where c.is_active = true
    and (
      (c.unlock_votes > 0 and v_vote_count >= c.unlock_votes)
      or
      (c.unlock_categories > 0 and v_category_count >= c.unlock_categories)
    )
  on conflict (user_id, card_slug) do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted;
end;
$$;

revoke all on function public.sync_goat_card_rewards() from public;
grant execute on function public.sync_goat_card_rewards() to authenticated;
