-- Vote for the GOAT: Movies Foundation Pack 5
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
    ('Western Classics'), ('Spaghetti Westerns'), ('Stop-Motion Animation'),
    ('Disney Animation'), ('DreamWorks Animation'), ('Short Films'),
    ('Cult Classics'), ('Silent Films'), ('Film Noir'), ('Slapstick Comedy')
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
    -- Western Classics
    ('Western Classics', 'Stagecoach', 1),
    ('Western Classics', 'High Noon', 2),
    ('Western Classics', 'Shane', 3),
    ('Western Classics', 'The Searchers', 4),
    ('Western Classics', 'Rio Bravo', 5),

    -- Spaghetti Westerns
    ('Spaghetti Westerns', 'A Fistful of Dollars', 1),
    ('Spaghetti Westerns', 'For a Few Dollars More', 2),
    ('Spaghetti Westerns', 'The Good, the Bad and the Ugly', 3),
    ('Spaghetti Westerns', 'Once Upon a Time in the West', 4),
    ('Spaghetti Westerns', 'Django', 5),

    -- Stop-Motion Animation
    ('Stop-Motion Animation', 'The Nightmare Before Christmas', 1),
    ('Stop-Motion Animation', 'Coraline', 2),
    ('Stop-Motion Animation', 'Fantastic Mr. Fox', 3),
    ('Stop-Motion Animation', 'Wallace & Gromit: The Curse of the Were-Rabbit', 4),
    ('Stop-Motion Animation', 'Kubo and the Two Strings', 5),

    -- Disney Animation
    ('Disney Animation', 'The Lion King', 1),
    ('Disney Animation', 'Aladdin', 2),
    ('Disney Animation', 'Beauty and the Beast', 3),
    ('Disney Animation', 'Mulan', 4),
    ('Disney Animation', 'Encanto', 5),

    -- DreamWorks Animation
    ('DreamWorks Animation', 'Shrek', 1),
    ('DreamWorks Animation', 'The Prince of Egypt', 2),
    ('DreamWorks Animation', 'Kung Fu Panda', 3),
    ('DreamWorks Animation', 'How to Train Your Dragon', 4),
    ('DreamWorks Animation', 'Puss in Boots: The Last Wish', 5),

    -- Short Films
    ('Short Films', 'The Red Balloon', 1),
    ('Short Films', 'La Jetée', 2),
    ('Short Films', 'Paperman', 3),
    ('Short Films', 'Bao', 4),
    ('Short Films', 'Piper', 5),

    -- Cult Classics
    ('Cult Classics', 'The Rocky Horror Picture Show', 1),
    ('Cult Classics', 'The Big Lebowski', 2),
    ('Cult Classics', 'This Is Spinal Tap', 3),
    ('Cult Classics', 'Donnie Darko', 4),
    ('Cult Classics', 'Office Space', 5),

    -- Silent Films
    ('Silent Films', 'The General', 1),
    ('Silent Films', 'City Lights', 2),
    ('Silent Films', 'Modern Times', 3),
    ('Silent Films', 'Metropolis', 4),
    ('Silent Films', 'Sunrise: A Song of Two Humans', 5),

    -- Film Noir
    ('Film Noir', 'The Maltese Falcon', 1),
    ('Film Noir', 'Double Indemnity', 2),
    ('Film Noir', 'Out of the Past', 3),
    ('Film Noir', 'The Third Man', 4),
    ('Film Noir', 'Sunset Boulevard', 5),

    -- Slapstick Comedy
    ('Slapstick Comedy', 'The Pink Panther', 1),
    ('Slapstick Comedy', 'It''s a Mad, Mad, Mad, Mad World', 2),
    ('Slapstick Comedy', 'Airplane!', 3),
    ('Slapstick Comedy', 'The Naked Gun: From the Files of Police Squad!', 4),
    ('Slapstick Comedy', 'Dumb and Dumber', 5)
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
    'Western Classics', 'Spaghetti Westerns', 'Stop-Motion Animation',
    'Disney Animation', 'DreamWorks Animation', 'Short Films',
    'Cult Classics', 'Silent Films', 'Film Noir', 'Slapstick Comedy'
  )
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
