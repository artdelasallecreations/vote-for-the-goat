-- Vote for the GOAT: Movies Foundation Pack 4
-- Fills 10 additional existing Movies arenas with 5 contenders each.
-- Generates all 10 head-to-head pairs per arena (100 total).
-- Safe to rerun: existing pairs in either order are skipped; votes are untouched.

do $$
declare
  missing_arenas text;
begin
  select string_agg(required.name, ', ')
    into missing_arenas
  from (values
    ('Dystopian'), ('Fairy Tales'), ('War Films'), ('Historical Drama'),
    ('Biographical Drama'), ('Sports Movies'), ('Road Movies'),
    ('Disaster Films'), ('Martial Arts'), ('Indie Films')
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

with contenders(arena_name, contender, position) as (
  values
    -- Dystopian
    ('Dystopian', 'Children of Men', 1),
    ('Dystopian', 'The Hunger Games', 2),
    ('Dystopian', 'Snowpiercer', 3),
    ('Dystopian', 'V for Vendetta', 4),
    ('Dystopian', 'The Road', 5),

    -- Fairy Tales
    ('Fairy Tales', 'Beauty and the Beast', 1),
    ('Fairy Tales', 'Cinderella', 2),
    ('Fairy Tales', 'Enchanted', 3),
    ('Fairy Tales', 'Into the Woods', 4),
    ('Fairy Tales', 'The Shape of Water', 5),

    -- War Films
    ('War Films', 'Saving Private Ryan', 1),
    ('War Films', 'Apocalypse Now', 2),
    ('War Films', 'Platoon', 3),
    ('War Films', '1917', 4),
    ('War Films', 'Dunkirk', 5),

    -- Historical Drama
    ('Historical Drama', 'Schindler''s List', 1),
    ('Historical Drama', 'Lawrence of Arabia', 2),
    ('Historical Drama', 'Braveheart', 3),
    ('Historical Drama', 'The Last Emperor', 4),
    ('Historical Drama', 'The King''s Speech', 5),

    -- Biographical Drama
    ('Biographical Drama', 'Oppenheimer', 1),
    ('Biographical Drama', 'The Social Network', 2),
    ('Biographical Drama', 'A Beautiful Mind', 3),
    ('Biographical Drama', 'Ray', 4),
    ('Biographical Drama', 'Walk the Line', 5),

    -- Sports Movies
    ('Sports Movies', 'Rocky', 1),
    ('Sports Movies', 'Raging Bull', 2),
    ('Sports Movies', 'Remember the Titans', 3),
    ('Sports Movies', 'Hoosiers', 4),
    ('Sports Movies', 'Moneyball', 5),

    -- Road Movies
    ('Road Movies', 'Thelma & Louise', 1),
    ('Road Movies', 'Easy Rider', 2),
    ('Road Movies', 'Rain Man', 3),
    ('Road Movies', 'Little Miss Sunshine', 4),
    ('Road Movies', 'Into the Wild', 5),

    -- Disaster Films
    ('Disaster Films', 'Twister', 1),
    ('Disaster Films', 'The Poseidon Adventure', 2),
    ('Disaster Films', 'The Day After Tomorrow', 3),
    ('Disaster Films', 'Deepwater Horizon', 4),
    ('Disaster Films', 'The Impossible', 5),

    -- Martial Arts
    ('Martial Arts', 'Enter the Dragon', 1),
    ('Martial Arts', 'Crouching Tiger, Hidden Dragon', 2),
    ('Martial Arts', 'Ip Man', 3),
    ('Martial Arts', 'Police Story', 4),
    ('Martial Arts', 'The Raid', 5),

    -- Indie Films
    ('Indie Films', 'Clerks', 1),
    ('Indie Films', 'Juno', 2),
    ('Indie Films', 'Moonlight', 3),
    ('Indie Films', 'Whiplash', 4),
    ('Indie Films', 'The Florida Project', 5)
),
pair_data as (
  select
    a.arena_name,
    a.contender as contender_a,
    b.contender as contender_b
  from contenders a
  join contenders b
    on b.arena_name = a.arena_name
   and b.position > a.position
),
new_matchups as (
  select
    c.id as category_id,
    s.id as subcategory_id,
    p.contender_a,
    p.contender_b
  from pair_data p
  join public.categories c on c.name = 'Movies' and c.is_active = true
  join public.subcategories s
    on s.category_id = c.id
   and s.name = p.arena_name
   and s.is_active = true
  where not exists (
    select 1
    from public.matchups m
    where m.category_id = c.id
      and m.subcategory_id = s.id
      and lower(trim(m.contender_a)) = lower(trim(p.contender_a))
      and lower(trim(m.contender_b)) = lower(trim(p.contender_b))
  )
  and not exists (
    select 1
    from public.matchups m
    where m.category_id = c.id
      and m.subcategory_id = s.id
      and lower(trim(m.contender_a)) = lower(trim(p.contender_b))
      and lower(trim(m.contender_b)) = lower(trim(p.contender_a))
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
  and s.name in (
    'Dystopian', 'Fairy Tales', 'War Films', 'Historical Drama',
    'Biographical Drama', 'Sports Movies', 'Road Movies',
    'Disaster Films', 'Martial Arts', 'Indie Films'
  )
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
