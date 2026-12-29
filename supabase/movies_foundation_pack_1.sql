-- Vote for the GOAT: Movies Foundation Pack 1
-- Fills 10 EXISTING empty Movies arenas with 5 contenders each (10 matchups per arena).
-- 100 curated head-to-head matchups total. No new arenas are created.
-- Safe to rerun: duplicate pairs in either order are skipped. Existing votes are untouched.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

do $$
declare
  missing_arenas text;
begin
  select string_agg(required.name, ', ')
  into missing_arenas
  from (values
    ('Horror'), ('Crime & Gangster'), ('Romance'), ('Documentary'),
    ('Musicals'), ('Western'), ('Coming-of-Age'), ('Spy Films'),
    ('Pixar'), ('Anime Films')
  ) as required(name)
  where not exists (
    select 1
    from public.subcategories s
    join public.categories c on c.id = s.category_id
    where c.name = 'Movies'
      and s.name = required.name
      and s.is_active = true
  );

  if missing_arenas is not null then
    raise exception 'These expected existing Movies arenas were not found or are inactive: %', missing_arenas;
  end if;
end $$;

with matchup_data(arena_name, contender_a, contender_b) as (
values
  ('Horror', 'The Exorcist', 'The Shining'),
  ('Horror', 'The Exorcist', 'Scream'),
  ('Horror', 'The Exorcist', 'Get Out'),
  ('Horror', 'The Exorcist', 'Hereditary'),
  ('Horror', 'The Shining', 'Scream'),
  ('Horror', 'The Shining', 'Get Out'),
  ('Horror', 'The Shining', 'Hereditary'),
  ('Horror', 'Scream', 'Get Out'),
  ('Horror', 'Scream', 'Hereditary'),
  ('Horror', 'Get Out', 'Hereditary'),
  ('Crime & Gangster', 'The Godfather', 'Goodfellas'),
  ('Crime & Gangster', 'The Godfather', 'Pulp Fiction'),
  ('Crime & Gangster', 'The Godfather', 'Scarface'),
  ('Crime & Gangster', 'The Godfather', 'The Departed'),
  ('Crime & Gangster', 'Goodfellas', 'Pulp Fiction'),
  ('Crime & Gangster', 'Goodfellas', 'Scarface'),
  ('Crime & Gangster', 'Goodfellas', 'The Departed'),
  ('Crime & Gangster', 'Pulp Fiction', 'Scarface'),
  ('Crime & Gangster', 'Pulp Fiction', 'The Departed'),
  ('Crime & Gangster', 'Scarface', 'The Departed'),
  ('Romance', 'Casablanca', 'Titanic'),
  ('Romance', 'Casablanca', 'Before Sunrise'),
  ('Romance', 'Casablanca', 'The Notebook'),
  ('Romance', 'Casablanca', 'Pride & Prejudice'),
  ('Romance', 'Titanic', 'Before Sunrise'),
  ('Romance', 'Titanic', 'The Notebook'),
  ('Romance', 'Titanic', 'Pride & Prejudice'),
  ('Romance', 'Before Sunrise', 'The Notebook'),
  ('Romance', 'Before Sunrise', 'Pride & Prejudice'),
  ('Romance', 'The Notebook', 'Pride & Prejudice'),
  ('Documentary', 'March of the Penguins', 'Man on Wire'),
  ('Documentary', 'March of the Penguins', '13th'),
  ('Documentary', 'March of the Penguins', 'Won''t You Be My Neighbor?'),
  ('Documentary', 'March of the Penguins', 'Free Solo'),
  ('Documentary', 'Man on Wire', '13th'),
  ('Documentary', 'Man on Wire', 'Won''t You Be My Neighbor?'),
  ('Documentary', 'Man on Wire', 'Free Solo'),
  ('Documentary', '13th', 'Won''t You Be My Neighbor?'),
  ('Documentary', '13th', 'Free Solo'),
  ('Documentary', 'Won''t You Be My Neighbor?', 'Free Solo'),
  ('Musicals', 'Singin'' in the Rain', 'Grease'),
  ('Musicals', 'Singin'' in the Rain', 'West Side Story'),
  ('Musicals', 'Singin'' in the Rain', 'Moulin Rouge!'),
  ('Musicals', 'Singin'' in the Rain', 'La La Land'),
  ('Musicals', 'Grease', 'West Side Story'),
  ('Musicals', 'Grease', 'Moulin Rouge!'),
  ('Musicals', 'Grease', 'La La Land'),
  ('Musicals', 'West Side Story', 'Moulin Rouge!'),
  ('Musicals', 'West Side Story', 'La La Land'),
  ('Musicals', 'Moulin Rouge!', 'La La Land'),
  ('Western', 'The Good, the Bad and the Ugly', 'Unforgiven'),
  ('Western', 'The Good, the Bad and the Ugly', 'Tombstone'),
  ('Western', 'The Good, the Bad and the Ugly', 'True Grit'),
  ('Western', 'The Good, the Bad and the Ugly', 'Django Unchained'),
  ('Western', 'Unforgiven', 'Tombstone'),
  ('Western', 'Unforgiven', 'True Grit'),
  ('Western', 'Unforgiven', 'Django Unchained'),
  ('Western', 'Tombstone', 'True Grit'),
  ('Western', 'Tombstone', 'Django Unchained'),
  ('Western', 'True Grit', 'Django Unchained'),
  ('Coming-of-Age', 'Stand by Me', 'The Breakfast Club'),
  ('Coming-of-Age', 'Stand by Me', 'Boyhood'),
  ('Coming-of-Age', 'Stand by Me', 'Lady Bird'),
  ('Coming-of-Age', 'Stand by Me', 'The Perks of Being a Wallflower'),
  ('Coming-of-Age', 'The Breakfast Club', 'Boyhood'),
  ('Coming-of-Age', 'The Breakfast Club', 'Lady Bird'),
  ('Coming-of-Age', 'The Breakfast Club', 'The Perks of Being a Wallflower'),
  ('Coming-of-Age', 'Boyhood', 'Lady Bird'),
  ('Coming-of-Age', 'Boyhood', 'The Perks of Being a Wallflower'),
  ('Coming-of-Age', 'Lady Bird', 'The Perks of Being a Wallflower'),
  ('Spy Films', 'Goldfinger', 'The Spy Who Loved Me'),
  ('Spy Films', 'Goldfinger', 'The Bourne Identity'),
  ('Spy Films', 'Goldfinger', 'Casino Royale'),
  ('Spy Films', 'Goldfinger', 'Mission: Impossible – Fallout'),
  ('Spy Films', 'The Spy Who Loved Me', 'The Bourne Identity'),
  ('Spy Films', 'The Spy Who Loved Me', 'Casino Royale'),
  ('Spy Films', 'The Spy Who Loved Me', 'Mission: Impossible – Fallout'),
  ('Spy Films', 'The Bourne Identity', 'Casino Royale'),
  ('Spy Films', 'The Bourne Identity', 'Mission: Impossible – Fallout'),
  ('Spy Films', 'Casino Royale', 'Mission: Impossible – Fallout'),
  ('Pixar', 'Toy Story', 'Finding Nemo'),
  ('Pixar', 'Toy Story', 'The Incredibles'),
  ('Pixar', 'Toy Story', 'WALL-E'),
  ('Pixar', 'Toy Story', 'Inside Out'),
  ('Pixar', 'Finding Nemo', 'The Incredibles'),
  ('Pixar', 'Finding Nemo', 'WALL-E'),
  ('Pixar', 'Finding Nemo', 'Inside Out'),
  ('Pixar', 'The Incredibles', 'WALL-E'),
  ('Pixar', 'The Incredibles', 'Inside Out'),
  ('Pixar', 'WALL-E', 'Inside Out'),
  ('Anime Films', 'Akira', 'Princess Mononoke'),
  ('Anime Films', 'Akira', 'Spirited Away'),
  ('Anime Films', 'Akira', 'Howl''s Moving Castle'),
  ('Anime Films', 'Akira', 'Your Name'),
  ('Anime Films', 'Princess Mononoke', 'Spirited Away'),
  ('Anime Films', 'Princess Mononoke', 'Howl''s Moving Castle'),
  ('Anime Films', 'Princess Mononoke', 'Your Name'),
  ('Anime Films', 'Spirited Away', 'Howl''s Moving Castle'),
  ('Anime Films', 'Spirited Away', 'Your Name'),
  ('Anime Films', 'Howl''s Moving Castle', 'Your Name')
),
new_matchups as (
  select c.id as category_id, s.id as subcategory_id,
         d.contender_a, d.contender_b
  from matchup_data d
  join public.categories c on c.name = 'Movies'
  join public.subcategories s
    on s.category_id = c.id
   and s.name = d.arena_name
   and s.is_active = true
  where not exists (
    select 1 from public.matchups m
    where m.category_id = c.id
      and m.subcategory_id = s.id
      and lower(trim(m.contender_a)) = lower(trim(d.contender_a))
      and lower(trim(m.contender_b)) = lower(trim(d.contender_b))
  )
  and not exists (
    select 1 from public.matchups m
    where m.category_id = c.id
      and m.subcategory_id = s.id
      and lower(trim(m.contender_a)) = lower(trim(d.contender_b))
      and lower(trim(m.contender_b)) = lower(trim(d.contender_a))
  )
)
insert into public.matchups (category_id, subcategory_id, contender_a, contender_b, status)
select category_id, subcategory_id, contender_a, contender_b, 'active'
from new_matchups;

select
  c.name as category,
  s.name as arena,
  count(m.id) filter (where m.status = 'active') as active_matchups,
  count(distinct lower(trim(x.contender))) as active_competitors
from public.subcategories s
join public.categories c on c.id = s.category_id
left join public.matchups m on m.subcategory_id = s.id
left join lateral (values (m.contender_a), (m.contender_b)) x(contender)
  on m.status = 'active'
where c.name = 'Movies'
  and s.name in ('Horror', 'Crime & Gangster', 'Romance', 'Documentary', 'Musicals', 'Western', 'Coming-of-Age', 'Spy Films', 'Pixar', 'Anime Films')
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
