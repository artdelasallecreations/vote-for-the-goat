-- Vote for the GOAT: TV Foundation Pack 1
-- Fills 10 existing empty TV arenas with 5 recognizable series each.
-- Generates all 10 head-to-head pairs per arena (100 total).
-- Safe to rerun: existing pairs in either order are skipped; votes are untouched.

do $$
declare
  missing_arenas text;
begin
  select string_agg(required.name, ', ')
    into missing_arenas
  from (values
    ('Comedy & Sitcoms'), ('Crime'), ('Mystery'), ('Reality TV'),
    ('Documentary'), ('Sci-Fi & Fantasy'), ('Animation'),
    ('Competition Shows'), ('Miniseries'), ('Classic TV')
  ) as required(name)
  where not exists (
    select 1
    from public.subcategories s
    join public.categories c on c.id = s.category_id
    where c.name = 'TV'
      and s.name = required.name
      and s.is_active = true
  );

  if missing_arenas is not null then
    raise exception 'These expected existing TV arenas were not found or are inactive: %', missing_arenas;
  end if;
end $$;

with contenders(arena_name, contender, position) as (
  values
    -- Comedy & Sitcoms
    ('Comedy & Sitcoms', 'Seinfeld', 1),
    ('Comedy & Sitcoms', 'Friends', 2),
    ('Comedy & Sitcoms', 'The Office (US)', 3),
    ('Comedy & Sitcoms', 'Parks and Recreation', 4),
    ('Comedy & Sitcoms', 'Brooklyn Nine-Nine', 5),

    -- Crime
    ('Crime', 'The Sopranos', 1),
    ('Crime', 'Breaking Bad', 2),
    ('Crime', 'The Wire', 3),
    ('Crime', 'Fargo', 4),
    ('Crime', 'Ozark', 5),

    -- Mystery
    ('Mystery', 'Twin Peaks', 1),
    ('Mystery', 'Sherlock', 2),
    ('Mystery', 'True Detective', 3),
    ('Mystery', 'Only Murders in the Building', 4),
    ('Mystery', 'Lost', 5),

    -- Reality TV
    ('Reality TV', 'Survivor', 1),
    ('Reality TV', 'The Amazing Race', 2),
    ('Reality TV', 'The Real World', 3),
    ('Reality TV', 'Keeping Up with the Kardashians', 4),
    ('Reality TV', 'The Osbournes', 5),

    -- Documentary
    ('Documentary', 'Planet Earth', 1),
    ('Documentary', 'The Civil War', 2),
    ('Documentary', 'The Last Dance', 3),
    ('Documentary', 'Making a Murderer', 4),
    ('Documentary', 'The Blue Planet', 5),

    -- Sci-Fi & Fantasy
    ('Sci-Fi & Fantasy', 'The X-Files', 1),
    ('Sci-Fi & Fantasy', 'Game of Thrones', 2),
    ('Sci-Fi & Fantasy', 'Stranger Things', 3),
    ('Sci-Fi & Fantasy', 'Doctor Who', 4),
    ('Sci-Fi & Fantasy', 'The Mandalorian', 5),

    -- Animation
    ('Animation', 'The Simpsons', 1),
    ('Animation', 'Avatar: The Last Airbender', 2),
    ('Animation', 'Rick and Morty', 3),
    ('Animation', 'Bob''s Burgers', 4),
    ('Animation', 'South Park', 5),

    -- Competition Shows
    ('Competition Shows', 'The Voice', 1),
    ('Competition Shows', 'American Idol', 2),
    ('Competition Shows', 'RuPaul''s Drag Race', 3),
    ('Competition Shows', 'Top Chef', 4),
    ('Competition Shows', 'The Great British Bake Off', 5),

    -- Miniseries
    ('Miniseries', 'Band of Brothers', 1),
    ('Miniseries', 'Chernobyl', 2),
    ('Miniseries', 'The Queen''s Gambit', 3),
    ('Miniseries', 'Roots', 4),
    ('Miniseries', 'Mare of Easttown', 5),

    -- Classic TV
    ('Classic TV', 'I Love Lucy', 1),
    ('Classic TV', 'The Twilight Zone', 2),
    ('Classic TV', 'M*A*S*H', 3),
    ('Classic TV', 'The Andy Griffith Show', 4),
    ('Classic TV', 'The Mary Tyler Moore Show', 5)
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
  join public.categories c on c.name = 'TV' and c.is_active = true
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
where c.name = 'TV'
  and s.name in (
    'Comedy & Sitcoms', 'Crime', 'Mystery', 'Reality TV',
    'Documentary', 'Sci-Fi & Fantasy', 'Animation',
    'Competition Shows', 'Miniseries', 'Classic TV'
  )
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
