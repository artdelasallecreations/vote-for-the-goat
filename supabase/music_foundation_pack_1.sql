-- Vote for the GOAT: Music Foundation Pack 1
-- Fills 10 existing empty Music arenas with 5 contenders each (10 head-to-head matchups per arena).
-- No new arenas are created. Safe to rerun: existing arena rows are reactivated/upserted,
-- and duplicate matchup pairs (in either order) are skipped.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.subcategories (category_id, name, slug, sort_order, is_active)
select c.id, v.name, v.slug, v.sort_order::integer, true
from (values
  ('Rock', 'rock', 101),
  ('Alternative Rock', 'alternative-rock', 102),
  ('Pop', 'pop', 103),
  ('R&B', 'r-and-b', 104),
  ('Jazz', 'jazz', 105),
  ('Blues', 'blues', 106),
  ('Metal', 'metal', 107),
  ('Punk', 'punk', 108),
  ('Indie', 'indie', 109),
  ('EDM & Dance', 'edm-dance', 110)
) as v(name, slug, sort_order)
join public.categories c on c.name = 'Music'
on conflict (category_id, slug) do update
set name = excluded.name,
    sort_order = excluded.sort_order,
    is_active = true;

with contenders(arena_name, contender) as (
  values
    ('Rock', 'The Beatles'),
    ('Rock', 'Led Zeppelin'),
    ('Rock', 'Queen'),
    ('Rock', 'The Rolling Stones'),
    ('Rock', 'Bruce Springsteen'),

    ('Alternative Rock', 'Radiohead'),
    ('Alternative Rock', 'Foo Fighters'),
    ('Alternative Rock', 'Red Hot Chili Peppers'),
    ('Alternative Rock', 'The Smashing Pumpkins'),
    ('Alternative Rock', 'The Cure'),

    ('Pop', 'Beyoncé'),
    ('Pop', 'Taylor Swift'),
    ('Pop', 'Michael Jackson'),
    ('Pop', 'Madonna'),
    ('Pop', 'Bruno Mars'),

    ('R&B', 'Stevie Wonder'),
    ('R&B', 'Aretha Franklin'),
    ('R&B', 'Usher'),
    ('R&B', 'Alicia Keys'),
    ('R&B', 'The Weeknd'),

    ('Jazz', 'Miles Davis'),
    ('Jazz', 'John Coltrane'),
    ('Jazz', 'Louis Armstrong'),
    ('Jazz', 'Ella Fitzgerald'),
    ('Jazz', 'Herbie Hancock'),

    ('Blues', 'B.B. King'),
    ('Blues', 'Muddy Waters'),
    ('Blues', 'Buddy Guy'),
    ('Blues', 'Stevie Ray Vaughan'),
    ('Blues', 'Robert Johnson'),

    ('Metal', 'Metallica'),
    ('Metal', 'Black Sabbath'),
    ('Metal', 'Iron Maiden'),
    ('Metal', 'Slayer'),
    ('Metal', 'Megadeth'),

    ('Punk', 'Ramones'),
    ('Punk', 'Sex Pistols'),
    ('Punk', 'The Clash'),
    ('Punk', 'Green Day'),
    ('Punk', 'The Offspring'),

    ('Indie', 'Arctic Monkeys'),
    ('Indie', 'The Strokes'),
    ('Indie', 'Vampire Weekend'),
    ('Indie', 'Arcade Fire'),
    ('Indie', 'Tame Impala'),

    ('EDM & Dance', 'Daft Punk'),
    ('EDM & Dance', 'The Chemical Brothers'),
    ('EDM & Dance', 'Calvin Harris'),
    ('EDM & Dance', 'David Guetta'),
    ('EDM & Dance', 'Swedish House Mafia')
),
pairs as (
  select
    a.arena_name,
    a.contender as contender_a,
    b.contender as contender_b
  from contenders a
  join contenders b
    on b.arena_name = a.arena_name
   and a.contender < b.contender
),
new_matchups as (
  select c.id as category_id, s.id as subcategory_id,
         p.contender_a, p.contender_b
  from pairs p
  join public.categories c on c.name = 'Music'
  join public.subcategories s
    on s.category_id = c.id
   and s.name = p.arena_name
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
left join lateral (values (m.contender_a), (m.contender_b)) x(contender) on m.status = 'active'
where c.name = 'Music'
  and s.slug in (
    'rock','alternative-rock','pop','r-and-b','jazz',
    'blues','metal','punk','indie','edm-dance'
  )
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
