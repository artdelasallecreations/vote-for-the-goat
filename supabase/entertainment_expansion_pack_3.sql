-- Vote for the GOAT: Entertainment Expansion Pack 3
-- Adds 10 curated Music, Movies, and TV arenas with 100 head-to-head matchups.
-- Includes a strong 1980s/1990s movie focus.
-- Safe to rerun: arenas are upserted and duplicate matchups in either order are skipped.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.subcategories (category_id, name, slug, sort_order, is_active)
select c.id, v.name, v.slug, v.sort_order::integer, true
from (values
 ('Music','80s Music Icons','80s-music-icons',301::integer),
 ('Music','90s Music Icons','90s-music-icons',302::integer),
 ('Music','90s Hip-Hop Legends','90s-hip-hop-legends',303::integer),
 ('Movies','80s Movie Classics','80s-movie-classics',301::integer),
 ('Movies','90s Movie Classics','90s-movie-classics',302::integer),
 ('Movies','80s Action Heroes','80s-action-heroes',303::integer),
 ('Movies','90s Comedy Favorites','90s-comedy-favorites',304::integer),
 ('Movies','90s Movie Stars','90s-movie-stars',305::integer),
 ('TV','80s TV Favorites','80s-tv-favorites',301::integer),
 ('TV','90s TV Favorites','90s-tv-favorites',302::integer)
) as v(category_name,name,slug,sort_order)
join public.categories c on c.name=v.category_name
on conflict (category_id,slug) do update
set name=excluded.name, sort_order=excluded.sort_order, is_active=true;

with matchup_data(category_name,subcategory_name,contender_a,contender_b) as (
values
-- 80s Music Icons
('Music','80s Music Icons','Michael Jackson','Prince'),
('Music','80s Music Icons','Michael Jackson','Madonna'),
('Music','80s Music Icons','Michael Jackson','Bruce Springsteen'),
('Music','80s Music Icons','Michael Jackson','Whitney Houston'),
('Music','80s Music Icons','Prince','Madonna'),
('Music','80s Music Icons','Prince','Bruce Springsteen'),
('Music','80s Music Icons','Prince','Whitney Houston'),
('Music','80s Music Icons','Madonna','Bruce Springsteen'),
('Music','80s Music Icons','Madonna','Whitney Houston'),
('Music','80s Music Icons','Bruce Springsteen','Whitney Houston'),
-- 90s Music Icons
('Music','90s Music Icons','Nirvana','Pearl Jam'),
('Music','90s Music Icons','Nirvana','Alanis Morissette'),
('Music','90s Music Icons','Nirvana','R.E.M.'),
('Music','90s Music Icons','Nirvana','Green Day'),
('Music','90s Music Icons','Pearl Jam','Alanis Morissette'),
('Music','90s Music Icons','Pearl Jam','R.E.M.'),
('Music','90s Music Icons','Pearl Jam','Green Day'),
('Music','90s Music Icons','Alanis Morissette','R.E.M.'),
('Music','90s Music Icons','Alanis Morissette','Green Day'),
('Music','90s Music Icons','R.E.M.','Green Day'),
-- 90s Hip-Hop Legends
('Music','90s Hip-Hop Legends','Tupac Shakur','The Notorious B.I.G.'),
('Music','90s Hip-Hop Legends','Tupac Shakur','Dr. Dre'),
('Music','90s Hip-Hop Legends','Tupac Shakur','Snoop Dogg'),
('Music','90s Hip-Hop Legends','Tupac Shakur','Nas'),
('Music','90s Hip-Hop Legends','The Notorious B.I.G.','Dr. Dre'),
('Music','90s Hip-Hop Legends','The Notorious B.I.G.','Snoop Dogg'),
('Music','90s Hip-Hop Legends','The Notorious B.I.G.','Nas'),
('Music','90s Hip-Hop Legends','Dr. Dre','Snoop Dogg'),
('Music','90s Hip-Hop Legends','Dr. Dre','Nas'),
('Music','90s Hip-Hop Legends','Snoop Dogg','Nas'),
-- 80s Movie Classics
('Movies','80s Movie Classics','Back to the Future','The Goonies'),
('Movies','80s Movie Classics','Back to the Future','Ghostbusters'),
('Movies','80s Movie Classics','Back to the Future','The Princess Bride'),
('Movies','80s Movie Classics','Back to the Future','E.T. the Extra-Terrestrial'),
('Movies','80s Movie Classics','The Goonies','Ghostbusters'),
('Movies','80s Movie Classics','The Goonies','The Princess Bride'),
('Movies','80s Movie Classics','The Goonies','E.T. the Extra-Terrestrial'),
('Movies','80s Movie Classics','Ghostbusters','The Princess Bride'),
('Movies','80s Movie Classics','Ghostbusters','E.T. the Extra-Terrestrial'),
('Movies','80s Movie Classics','The Princess Bride','E.T. the Extra-Terrestrial'),
-- 90s Movie Classics
('Movies','90s Movie Classics','Jurassic Park','Terminator 2: Judgment Day'),
('Movies','90s Movie Classics','Jurassic Park','Pulp Fiction'),
('Movies','90s Movie Classics','Jurassic Park','Forrest Gump'),
('Movies','90s Movie Classics','Jurassic Park','The Shawshank Redemption'),
('Movies','90s Movie Classics','Terminator 2: Judgment Day','Pulp Fiction'),
('Movies','90s Movie Classics','Terminator 2: Judgment Day','Forrest Gump'),
('Movies','90s Movie Classics','Terminator 2: Judgment Day','The Shawshank Redemption'),
('Movies','90s Movie Classics','Pulp Fiction','Forrest Gump'),
('Movies','90s Movie Classics','Pulp Fiction','The Shawshank Redemption'),
('Movies','90s Movie Classics','Forrest Gump','The Shawshank Redemption'),
-- 80s Action Heroes
('Movies','80s Action Heroes','Indiana Jones','John McClane'),
('Movies','80s Action Heroes','Indiana Jones','The Terminator'),
('Movies','80s Action Heroes','Indiana Jones','Rambo'),
('Movies','80s Action Heroes','Indiana Jones','Martin Riggs'),
('Movies','80s Action Heroes','John McClane','The Terminator'),
('Movies','80s Action Heroes','John McClane','Rambo'),
('Movies','80s Action Heroes','John McClane','Martin Riggs'),
('Movies','80s Action Heroes','The Terminator','Rambo'),
('Movies','80s Action Heroes','The Terminator','Martin Riggs'),
('Movies','80s Action Heroes','Rambo','Martin Riggs'),
-- 90s Comedy Favorites
('Movies','90s Comedy Favorites','Dumb and Dumber','Tommy Boy'),
('Movies','90s Comedy Favorites','Dumb and Dumber','Mrs. Doubtfire'),
('Movies','90s Comedy Favorites','Dumb and Dumber','Groundhog Day'),
('Movies','90s Comedy Favorites','Dumb and Dumber','The Big Lebowski'),
('Movies','90s Comedy Favorites','Tommy Boy','Mrs. Doubtfire'),
('Movies','90s Comedy Favorites','Tommy Boy','Groundhog Day'),
('Movies','90s Comedy Favorites','Tommy Boy','The Big Lebowski'),
('Movies','90s Comedy Favorites','Mrs. Doubtfire','Groundhog Day'),
('Movies','90s Comedy Favorites','Mrs. Doubtfire','The Big Lebowski'),
('Movies','90s Comedy Favorites','Groundhog Day','The Big Lebowski'),
-- 90s Movie Stars
('Movies','90s Movie Stars','Tom Hanks','Jim Carrey'),
('Movies','90s Movie Stars','Tom Hanks','Denzel Washington'),
('Movies','90s Movie Stars','Tom Hanks','Leonardo DiCaprio'),
('Movies','90s Movie Stars','Tom Hanks','Will Smith'),
('Movies','90s Movie Stars','Jim Carrey','Denzel Washington'),
('Movies','90s Movie Stars','Jim Carrey','Leonardo DiCaprio'),
('Movies','90s Movie Stars','Jim Carrey','Will Smith'),
('Movies','90s Movie Stars','Denzel Washington','Leonardo DiCaprio'),
('Movies','90s Movie Stars','Denzel Washington','Will Smith'),
('Movies','90s Movie Stars','Leonardo DiCaprio','Will Smith'),
-- 80s TV Favorites
('TV','80s TV Favorites','Cheers','The A-Team'),
('TV','80s TV Favorites','Cheers','The Golden Girls'),
('TV','80s TV Favorites','Cheers','Knight Rider'),
('TV','80s TV Favorites','Cheers','Family Ties'),
('TV','80s TV Favorites','The A-Team','The Golden Girls'),
('TV','80s TV Favorites','The A-Team','Knight Rider'),
('TV','80s TV Favorites','The A-Team','Family Ties'),
('TV','80s TV Favorites','The Golden Girls','Knight Rider'),
('TV','80s TV Favorites','The Golden Girls','Family Ties'),
('TV','80s TV Favorites','Knight Rider','Family Ties'),
-- 90s TV Favorites
('TV','90s TV Favorites','Seinfeld','Friends'),
('TV','90s TV Favorites','Seinfeld','The Fresh Prince of Bel-Air'),
('TV','90s TV Favorites','Seinfeld','The X-Files'),
('TV','90s TV Favorites','Seinfeld','Buffy the Vampire Slayer'),
('TV','90s TV Favorites','Friends','The Fresh Prince of Bel-Air'),
('TV','90s TV Favorites','Friends','The X-Files'),
('TV','90s TV Favorites','Friends','Buffy the Vampire Slayer'),
('TV','90s TV Favorites','The Fresh Prince of Bel-Air','The X-Files'),
('TV','90s TV Favorites','The Fresh Prince of Bel-Air','Buffy the Vampire Slayer'),
('TV','90s TV Favorites','The X-Files','Buffy the Vampire Slayer')
)
insert into public.matchups (category_id,subcategory_id,contender_a,contender_b,status)
select c.id,s.id,d.contender_a,d.contender_b,'active'
from matchup_data d
join public.categories c on c.name=d.category_name
join public.subcategories s on s.category_id=c.id and s.name=d.subcategory_name
where not exists (
 select 1 from public.matchups m
 where m.category_id=c.id and m.subcategory_id=s.id
 and lower(trim(m.contender_a))=lower(trim(d.contender_a))
 and lower(trim(m.contender_b))=lower(trim(d.contender_b))
)
and not exists (
 select 1 from public.matchups m
 where m.category_id=c.id and m.subcategory_id=s.id
 and lower(trim(m.contender_a))=lower(trim(d.contender_b))
 and lower(trim(m.contender_b))=lower(trim(d.contender_a))
);

select c.name as category, s.name as arena, count(m.id) as active_matchups
from public.categories c
join public.subcategories s on s.category_id=c.id
left join public.matchups m on m.subcategory_id=s.id and m.status='active'
where s.slug in ('80s-music-icons','90s-music-icons','90s-hip-hop-legends',
 '80s-movie-classics','90s-movie-classics','80s-action-heroes',
 '90s-comedy-favorites','90s-movie-stars','80s-tv-favorites','90s-tv-favorites')
group by c.name,s.name
order by c.name,s.name;

select count(*) as total_active_matchups from public.matchups where status='active';
