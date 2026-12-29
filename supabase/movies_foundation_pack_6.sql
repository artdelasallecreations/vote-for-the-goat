-- Vote for the GOAT: Movies Foundation Pack 6
-- Fills the final two known empty Movies arenas with 11 contenders each.
-- Generates all 55 head-to-head pairs per arena (110 total).
-- Safe to rerun: existing pairs in either order are skipped; votes are untouched.

do $$
declare
  missing_arenas text;
begin
  select string_agg(required.name, ', ')
    into missing_arenas
  from (values ('2000s Movies'), ('War & History')) as required(name)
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
    -- 2000s Movies
    ('2000s Movies', 'The Dark Knight', 1),
    ('2000s Movies', 'The Lord of the Rings: The Fellowship of the Ring', 2),
    ('2000s Movies', 'Gladiator', 3),
    ('2000s Movies', 'Eternal Sunshine of the Spotless Mind', 4),
    ('2000s Movies', 'City of God', 5),
    ('2000s Movies', 'The Departed', 6),
    ('2000s Movies', 'No Country for Old Men', 7),
    ('2000s Movies', 'There Will Be Blood', 8),
    ('2000s Movies', 'WALL-E', 9),
    ('2000s Movies', 'Spirited Away', 10),
    ('2000s Movies', 'Inglourious Basterds', 11),

    -- War & History
    ('War & History', 'Saving Private Ryan', 1),
    ('War & History', 'Schindler''s List', 2),
    ('War & History', 'Braveheart', 3),
    ('War & History', 'Lawrence of Arabia', 4),
    ('War & History', 'The Pianist', 5),
    ('War & History', 'The Last Samurai', 6),
    ('War & History', 'Gladiator', 7),
    ('War & History', 'Lincoln', 8),
    ('War & History', 'Hacksaw Ridge', 9),
    ('War & History', '1917', 10),
    ('War & History', 'Dunkirk', 11)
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
  and s.name in ('2000s Movies', 'War & History')
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
