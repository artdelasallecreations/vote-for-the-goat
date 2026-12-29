-- Vote for the GOAT: Movies Foundation Pack 2
-- Fills 10 additional EXISTING empty Movies arenas with 5 contenders each.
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
    ('Comedy'), ('Action'), ('Thriller'), ('Fantasy'), ('Adventure'),
    ('Superhero'), ('80s Movies'), ('90s Movies'), ('Family'), ('Romantic Comedy')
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
  -- Comedy
  ('Comedy', 'Groundhog Day', 'Airplane!'),
  ('Comedy', 'Groundhog Day', 'Superbad'),
  ('Comedy', 'Groundhog Day', 'Bridesmaids'),
  ('Comedy', 'Groundhog Day', 'The Hangover'),
  ('Comedy', 'Airplane!', 'Superbad'),
  ('Comedy', 'Airplane!', 'Bridesmaids'),
  ('Comedy', 'Airplane!', 'The Hangover'),
  ('Comedy', 'Superbad', 'Bridesmaids'),
  ('Comedy', 'Superbad', 'The Hangover'),
  ('Comedy', 'Bridesmaids', 'The Hangover'),

  -- Action
  ('Action', 'Die Hard', 'Terminator 2: Judgment Day'),
  ('Action', 'Die Hard', 'Mad Max: Fury Road'),
  ('Action', 'Die Hard', 'The Dark Knight'),
  ('Action', 'Die Hard', 'John Wick'),
  ('Action', 'Terminator 2: Judgment Day', 'Mad Max: Fury Road'),
  ('Action', 'Terminator 2: Judgment Day', 'The Dark Knight'),
  ('Action', 'Terminator 2: Judgment Day', 'John Wick'),
  ('Action', 'Mad Max: Fury Road', 'The Dark Knight'),
  ('Action', 'Mad Max: Fury Road', 'John Wick'),
  ('Action', 'The Dark Knight', 'John Wick'),

  -- Thriller
  ('Thriller', 'Jaws', 'Se7en'),
  ('Thriller', 'Jaws', 'The Silence of the Lambs'),
  ('Thriller', 'Jaws', 'Gone Girl'),
  ('Thriller', 'Jaws', 'Parasite'),
  ('Thriller', 'Se7en', 'The Silence of the Lambs'),
  ('Thriller', 'Se7en', 'Gone Girl'),
  ('Thriller', 'Se7en', 'Parasite'),
  ('Thriller', 'The Silence of the Lambs', 'Gone Girl'),
  ('Thriller', 'The Silence of the Lambs', 'Parasite'),
  ('Thriller', 'Gone Girl', 'Parasite'),

  -- Fantasy
  ('Fantasy', 'The Princess Bride', 'The Wizard of Oz'),
  ('Fantasy', 'The Princess Bride', 'Pan''s Labyrinth'),
  ('Fantasy', 'The Princess Bride', 'The Chronicles of Narnia: The Lion, the Witch and the Wardrobe'),
  ('Fantasy', 'The Princess Bride', 'Stardust'),
  ('Fantasy', 'The Wizard of Oz', 'Pan''s Labyrinth'),
  ('Fantasy', 'The Wizard of Oz', 'The Chronicles of Narnia: The Lion, the Witch and the Wardrobe'),
  ('Fantasy', 'The Wizard of Oz', 'Stardust'),
  ('Fantasy', 'Pan''s Labyrinth', 'The Chronicles of Narnia: The Lion, the Witch and the Wardrobe'),
  ('Fantasy', 'Pan''s Labyrinth', 'Stardust'),
  ('Fantasy', 'The Chronicles of Narnia: The Lion, the Witch and the Wardrobe', 'Stardust'),

  -- Adventure
  ('Adventure', 'Raiders of the Lost Ark', 'Jurassic Park'),
  ('Adventure', 'Raiders of the Lost Ark', 'The Mummy'),
  ('Adventure', 'Raiders of the Lost Ark', 'Pirates of the Caribbean: The Curse of the Black Pearl'),
  ('Adventure', 'Raiders of the Lost Ark', 'The Goonies'),
  ('Adventure', 'Jurassic Park', 'The Mummy'),
  ('Adventure', 'Jurassic Park', 'Pirates of the Caribbean: The Curse of the Black Pearl'),
  ('Adventure', 'Jurassic Park', 'The Goonies'),
  ('Adventure', 'The Mummy', 'Pirates of the Caribbean: The Curse of the Black Pearl'),
  ('Adventure', 'The Mummy', 'The Goonies'),
  ('Adventure', 'Pirates of the Caribbean: The Curse of the Black Pearl', 'The Goonies'),

  -- Superhero
  ('Superhero', 'Spider-Man: Into the Spider-Verse', 'Avengers: Endgame'),
  ('Superhero', 'Spider-Man: Into the Spider-Verse', 'Black Panther'),
  ('Superhero', 'Spider-Man: Into the Spider-Verse', 'Superman: The Movie'),
  ('Superhero', 'Spider-Man: Into the Spider-Verse', 'Logan'),
  ('Superhero', 'Avengers: Endgame', 'Black Panther'),
  ('Superhero', 'Avengers: Endgame', 'Superman: The Movie'),
  ('Superhero', 'Avengers: Endgame', 'Logan'),
  ('Superhero', 'Black Panther', 'Superman: The Movie'),
  ('Superhero', 'Black Panther', 'Logan'),
  ('Superhero', 'Superman: The Movie', 'Logan'),

  -- 80s Movies
  ('80s Movies', 'Back to the Future', 'E.T. the Extra-Terrestrial'),
  ('80s Movies', 'Back to the Future', 'The Breakfast Club'),
  ('80s Movies', 'Back to the Future', 'Ghostbusters'),
  ('80s Movies', 'Back to the Future', 'The Empire Strikes Back'),
  ('80s Movies', 'E.T. the Extra-Terrestrial', 'The Breakfast Club'),
  ('80s Movies', 'E.T. the Extra-Terrestrial', 'Ghostbusters'),
  ('80s Movies', 'E.T. the Extra-Terrestrial', 'The Empire Strikes Back'),
  ('80s Movies', 'The Breakfast Club', 'Ghostbusters'),
  ('80s Movies', 'The Breakfast Club', 'The Empire Strikes Back'),
  ('80s Movies', 'Ghostbusters', 'The Empire Strikes Back'),

  -- 90s Movies
  ('90s Movies', 'The Shawshank Redemption', 'Forrest Gump'),
  ('90s Movies', 'The Shawshank Redemption', 'Jurassic Park'),
  ('90s Movies', 'The Shawshank Redemption', 'The Matrix'),
  ('90s Movies', 'The Shawshank Redemption', 'Good Will Hunting'),
  ('90s Movies', 'Forrest Gump', 'Jurassic Park'),
  ('90s Movies', 'Forrest Gump', 'The Matrix'),
  ('90s Movies', 'Forrest Gump', 'Good Will Hunting'),
  ('90s Movies', 'Jurassic Park', 'The Matrix'),
  ('90s Movies', 'Jurassic Park', 'Good Will Hunting'),
  ('90s Movies', 'The Matrix', 'Good Will Hunting'),

  -- Family
  ('Family', 'The Incredibles', 'Home Alone'),
  ('Family', 'The Incredibles', 'Mary Poppins'),
  ('Family', 'The Incredibles', 'The Karate Kid'),
  ('Family', 'The Incredibles', 'Paddington 2'),
  ('Family', 'Home Alone', 'Mary Poppins'),
  ('Family', 'Home Alone', 'The Karate Kid'),
  ('Family', 'Home Alone', 'Paddington 2'),
  ('Family', 'Mary Poppins', 'The Karate Kid'),
  ('Family', 'Mary Poppins', 'Paddington 2'),
  ('Family', 'The Karate Kid', 'Paddington 2'),

  -- Romantic Comedy
  ('Romantic Comedy', 'When Harry Met Sally...', 'Pretty Woman'),
  ('Romantic Comedy', 'When Harry Met Sally...', '10 Things I Hate About You'),
  ('Romantic Comedy', 'When Harry Met Sally...', 'Crazy Rich Asians'),
  ('Romantic Comedy', 'When Harry Met Sally...', 'My Big Fat Greek Wedding'),
  ('Romantic Comedy', 'Pretty Woman', '10 Things I Hate About You'),
  ('Romantic Comedy', 'Pretty Woman', 'Crazy Rich Asians'),
  ('Romantic Comedy', 'Pretty Woman', 'My Big Fat Greek Wedding'),
  ('Romantic Comedy', '10 Things I Hate About You', 'Crazy Rich Asians'),
  ('Romantic Comedy', '10 Things I Hate About You', 'My Big Fat Greek Wedding'),
  ('Romantic Comedy', 'Crazy Rich Asians', 'My Big Fat Greek Wedding')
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
  and s.name in ('Comedy', 'Action', 'Thriller', 'Fantasy', 'Adventure', 'Superhero', '80s Movies', '90s Movies', 'Family', 'Romantic Comedy')
group by c.name, s.name
order by s.name;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
