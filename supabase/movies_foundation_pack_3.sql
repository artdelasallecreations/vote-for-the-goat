-- Vote for the GOAT: Movies Foundation Pack 3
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
    ('Psychological Thriller'), ('Legal Thriller'), ('Political Thriller'),
    ('Found Footage Horror'), ('Monster Movies'), ('Zombie Movies'),
    ('Vampire Movies'), ('Space Opera'), ('Cyberpunk'), ('Time Travel')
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
    -- Psychological Thriller
    ('Psychological Thriller', 'The Sixth Sense', 1),
    ('Psychological Thriller', 'Black Swan', 2),
    ('Psychological Thriller', 'Shutter Island', 3),
    ('Psychological Thriller', 'Memento', 4),
    ('Psychological Thriller', 'The Prestige', 5),

    -- Legal Thriller
    ('Legal Thriller', 'A Few Good Men', 1),
    ('Legal Thriller', '12 Angry Men', 2),
    ('Legal Thriller', 'The Lincoln Lawyer', 3),
    ('Legal Thriller', 'Primal Fear', 4),
    ('Legal Thriller', 'The Firm', 5),

    -- Political Thriller
    ('Political Thriller', 'All the President''s Men', 1),
    ('Political Thriller', 'The Manchurian Candidate', 2),
    ('Political Thriller', 'Argo', 3),
    ('Political Thriller', 'The Ides of March', 4),
    ('Political Thriller', 'Wag the Dog', 5),

    -- Found Footage Horror
    ('Found Footage Horror', 'The Blair Witch Project', 1),
    ('Found Footage Horror', 'Paranormal Activity', 2),
    ('Found Footage Horror', 'REC', 3),
    ('Found Footage Horror', 'Cloverfield', 4),
    ('Found Footage Horror', 'Host', 5),

    -- Monster Movies
    ('Monster Movies', 'King Kong', 1),
    ('Monster Movies', 'Godzilla', 2),
    ('Monster Movies', 'Jaws', 3),
    ('Monster Movies', 'The Thing', 4),
    ('Monster Movies', 'Cloverfield', 5),

    -- Zombie Movies
    ('Zombie Movies', 'Night of the Living Dead', 1),
    ('Zombie Movies', 'Dawn of the Dead', 2),
    ('Zombie Movies', '28 Days Later', 3),
    ('Zombie Movies', 'Shaun of the Dead', 4),
    ('Zombie Movies', 'Train to Busan', 5),

    -- Vampire Movies
    ('Vampire Movies', 'Nosferatu', 1),
    ('Vampire Movies', 'Bram Stoker''s Dracula', 2),
    ('Vampire Movies', 'Interview with the Vampire', 3),
    ('Vampire Movies', 'The Lost Boys', 4),
    ('Vampire Movies', 'What We Do in the Shadows', 5),

    -- Space Opera
    ('Space Opera', 'Star Wars: A New Hope', 1),
    ('Space Opera', 'The Empire Strikes Back', 2),
    ('Space Opera', 'Dune: Part Two', 3),
    ('Space Opera', 'Guardians of the Galaxy', 4),
    ('Space Opera', 'Serenity', 5),

    -- Cyberpunk
    ('Cyberpunk', 'Blade Runner', 1),
    ('Cyberpunk', 'The Matrix', 2),
    ('Cyberpunk', 'Akira', 3),
    ('Cyberpunk', 'Ghost in the Shell', 4),
    ('Cyberpunk', 'Alita: Battle Angel', 5),

    -- Time Travel
    ('Time Travel', 'Back to the Future', 1),
    ('Time Travel', 'The Terminator', 2),
    ('Time Travel', '12 Monkeys', 3),
    ('Time Travel', 'Looper', 4),
    ('Time Travel', 'Predestination', 5)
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
    'Psychological Thriller', 'Legal Thriller', 'Political Thriller',
    'Found Footage Horror', 'Monster Movies', 'Zombie Movies',
    'Vampire Movies', 'Space Opera', 'Cyberpunk', 'Time Travel'
  )
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
