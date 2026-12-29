-- Vote for the GOAT: Movies & TV Expansion Pack 6
-- Adds 10 arenas and 100 curated head-to-head matchups.
-- Strong 1980s/1990s representation, with 2000s and streaming favorites too.
-- Safe to rerun: arenas are upserted; duplicate matchup pairs in either order are skipped.
-- Existing votes and collections are not deleted or modified.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.subcategories (category_id,name,slug,sort_order,is_active)
select c.id,v.name,v.slug,v.sort_order::integer,true
from (values
 ('Movies','80s Adventure & Sci-Fi','80s-adventure-sci-fi',501),
 ('Movies','80s Comedy Classics','80s-comedy-classics',502),
 ('Movies','90s Action & Thrillers','90s-action-thrillers',503),
 ('Movies','90s Family Movie Favorites','90s-family-movie-favorites',504),
 ('Movies','2000s Movie Favorites','2000s-movie-favorites',505),
 ('Movies','Animated Movie GOATs','animated-movie-goats',506),
 ('Movies','Movie Franchises','movie-franchises',507),
 ('TV','90s Animated TV Favorites','90s-animated-tv-favorites',508),
 ('TV','2000s Sitcom Favorites','2000s-sitcom-favorites',509),
 ('TV','Streaming TV Favorites','streaming-tv-favorites',510)
) as v(category_name,name,slug,sort_order)
join public.categories c on c.name=v.category_name
on conflict (category_id,slug) do update
set name=excluded.name,sort_order=excluded.sort_order,is_active=true;

with matchup_data(category_name,subcategory_name,contender_a,contender_b) as (
 values
 ('Movies','80s Adventure & Sci-Fi','Raiders of the Lost Ark','E.T. the Extra-Terrestrial'),
 ('Movies','80s Adventure & Sci-Fi','Raiders of the Lost Ark','The Empire Strikes Back'),
 ('Movies','80s Adventure & Sci-Fi','Raiders of the Lost Ark','Aliens'),
 ('Movies','80s Adventure & Sci-Fi','Raiders of the Lost Ark','The Karate Kid'),
 ('Movies','80s Adventure & Sci-Fi','E.T. the Extra-Terrestrial','The Empire Strikes Back'),
 ('Movies','80s Adventure & Sci-Fi','E.T. the Extra-Terrestrial','Aliens'),
 ('Movies','80s Adventure & Sci-Fi','E.T. the Extra-Terrestrial','The Karate Kid'),
 ('Movies','80s Adventure & Sci-Fi','The Empire Strikes Back','Aliens'),
 ('Movies','80s Adventure & Sci-Fi','The Empire Strikes Back','The Karate Kid'),
 ('Movies','80s Adventure & Sci-Fi','Aliens','The Karate Kid'),
 ('Movies','80s Comedy Classics','Ferris Bueller''s Day Off','Coming to America'),
 ('Movies','80s Comedy Classics','Ferris Bueller''s Day Off','National Lampoon''s Vacation'),
 ('Movies','80s Comedy Classics','Ferris Bueller''s Day Off','Beetlejuice'),
 ('Movies','80s Comedy Classics','Ferris Bueller''s Day Off','The Breakfast Club'),
 ('Movies','80s Comedy Classics','Coming to America','National Lampoon''s Vacation'),
 ('Movies','80s Comedy Classics','Coming to America','Beetlejuice'),
 ('Movies','80s Comedy Classics','Coming to America','The Breakfast Club'),
 ('Movies','80s Comedy Classics','National Lampoon''s Vacation','Beetlejuice'),
 ('Movies','80s Comedy Classics','National Lampoon''s Vacation','The Breakfast Club'),
 ('Movies','80s Comedy Classics','Beetlejuice','The Breakfast Club'),
 ('Movies','90s Action & Thrillers','The Matrix','Speed'),
 ('Movies','90s Action & Thrillers','The Matrix','Heat'),
 ('Movies','90s Action & Thrillers','The Matrix','The Fugitive'),
 ('Movies','90s Action & Thrillers','The Matrix','Men in Black'),
 ('Movies','90s Action & Thrillers','Speed','Heat'),
 ('Movies','90s Action & Thrillers','Speed','The Fugitive'),
 ('Movies','90s Action & Thrillers','Speed','Men in Black'),
 ('Movies','90s Action & Thrillers','Heat','The Fugitive'),
 ('Movies','90s Action & Thrillers','Heat','Men in Black'),
 ('Movies','90s Action & Thrillers','The Fugitive','Men in Black'),
 ('Movies','90s Family Movie Favorites','The Lion King','Toy Story'),
 ('Movies','90s Family Movie Favorites','The Lion King','Aladdin'),
 ('Movies','90s Family Movie Favorites','The Lion King','Home Alone'),
 ('Movies','90s Family Movie Favorites','The Lion King','Jumanji'),
 ('Movies','90s Family Movie Favorites','Toy Story','Aladdin'),
 ('Movies','90s Family Movie Favorites','Toy Story','Home Alone'),
 ('Movies','90s Family Movie Favorites','Toy Story','Jumanji'),
 ('Movies','90s Family Movie Favorites','Aladdin','Home Alone'),
 ('Movies','90s Family Movie Favorites','Aladdin','Jumanji'),
 ('Movies','90s Family Movie Favorites','Home Alone','Jumanji'),
 ('Movies','2000s Movie Favorites','The Dark Knight','Gladiator'),
 ('Movies','2000s Movie Favorites','The Dark Knight','The Lord of the Rings: The Return of the King'),
 ('Movies','2000s Movie Favorites','The Dark Knight','Mean Girls'),
 ('Movies','2000s Movie Favorites','The Dark Knight','Pirates of the Caribbean: The Curse of the Black Pearl'),
 ('Movies','2000s Movie Favorites','Gladiator','The Lord of the Rings: The Return of the King'),
 ('Movies','2000s Movie Favorites','Gladiator','Mean Girls'),
 ('Movies','2000s Movie Favorites','Gladiator','Pirates of the Caribbean: The Curse of the Black Pearl'),
 ('Movies','2000s Movie Favorites','The Lord of the Rings: The Return of the King','Mean Girls'),
 ('Movies','2000s Movie Favorites','The Lord of the Rings: The Return of the King','Pirates of the Caribbean: The Curse of the Black Pearl'),
 ('Movies','2000s Movie Favorites','Mean Girls','Pirates of the Caribbean: The Curse of the Black Pearl'),
 ('Movies','Animated Movie GOATs','Toy Story','Shrek'),
 ('Movies','Animated Movie GOATs','Toy Story','Finding Nemo'),
 ('Movies','Animated Movie GOATs','Toy Story','The Incredibles'),
 ('Movies','Animated Movie GOATs','Toy Story','Spider-Man: Into the Spider-Verse'),
 ('Movies','Animated Movie GOATs','Shrek','Finding Nemo'),
 ('Movies','Animated Movie GOATs','Shrek','The Incredibles'),
 ('Movies','Animated Movie GOATs','Shrek','Spider-Man: Into the Spider-Verse'),
 ('Movies','Animated Movie GOATs','Finding Nemo','The Incredibles'),
 ('Movies','Animated Movie GOATs','Finding Nemo','Spider-Man: Into the Spider-Verse'),
 ('Movies','Animated Movie GOATs','The Incredibles','Spider-Man: Into the Spider-Verse'),
 ('Movies','Movie Franchises','Star Wars','Marvel Cinematic Universe'),
 ('Movies','Movie Franchises','Star Wars','Harry Potter'),
 ('Movies','Movie Franchises','Star Wars','The Lord of the Rings'),
 ('Movies','Movie Franchises','Star Wars','Jurassic Park'),
 ('Movies','Movie Franchises','Marvel Cinematic Universe','Harry Potter'),
 ('Movies','Movie Franchises','Marvel Cinematic Universe','The Lord of the Rings'),
 ('Movies','Movie Franchises','Marvel Cinematic Universe','Jurassic Park'),
 ('Movies','Movie Franchises','Harry Potter','The Lord of the Rings'),
 ('Movies','Movie Franchises','Harry Potter','Jurassic Park'),
 ('Movies','Movie Franchises','The Lord of the Rings','Jurassic Park'),
 ('TV','90s Animated TV Favorites','The Simpsons','Batman: The Animated Series'),
 ('TV','90s Animated TV Favorites','The Simpsons','Rugrats'),
 ('TV','90s Animated TV Favorites','The Simpsons','Pokémon'),
 ('TV','90s Animated TV Favorites','The Simpsons','South Park'),
 ('TV','90s Animated TV Favorites','Batman: The Animated Series','Rugrats'),
 ('TV','90s Animated TV Favorites','Batman: The Animated Series','Pokémon'),
 ('TV','90s Animated TV Favorites','Batman: The Animated Series','South Park'),
 ('TV','90s Animated TV Favorites','Rugrats','Pokémon'),
 ('TV','90s Animated TV Favorites','Rugrats','South Park'),
 ('TV','90s Animated TV Favorites','Pokémon','South Park'),
 ('TV','2000s Sitcom Favorites','The Office','Parks and Recreation'),
 ('TV','2000s Sitcom Favorites','The Office','How I Met Your Mother'),
 ('TV','2000s Sitcom Favorites','The Office','The Big Bang Theory'),
 ('TV','2000s Sitcom Favorites','The Office','Scrubs'),
 ('TV','2000s Sitcom Favorites','Parks and Recreation','How I Met Your Mother'),
 ('TV','2000s Sitcom Favorites','Parks and Recreation','The Big Bang Theory'),
 ('TV','2000s Sitcom Favorites','Parks and Recreation','Scrubs'),
 ('TV','2000s Sitcom Favorites','How I Met Your Mother','The Big Bang Theory'),
 ('TV','2000s Sitcom Favorites','How I Met Your Mother','Scrubs'),
 ('TV','2000s Sitcom Favorites','The Big Bang Theory','Scrubs'),
 ('TV','Streaming TV Favorites','Stranger Things','The Mandalorian'),
 ('TV','Streaming TV Favorites','Stranger Things','The Last of Us'),
 ('TV','Streaming TV Favorites','Stranger Things','Wednesday'),
 ('TV','Streaming TV Favorites','Stranger Things','The Bear'),
 ('TV','Streaming TV Favorites','The Mandalorian','The Last of Us'),
 ('TV','Streaming TV Favorites','The Mandalorian','Wednesday'),
 ('TV','Streaming TV Favorites','The Mandalorian','The Bear'),
 ('TV','Streaming TV Favorites','The Last of Us','Wednesday'),
 ('TV','Streaming TV Favorites','The Last of Us','The Bear'),
 ('TV','Streaming TV Favorites','Wednesday','The Bear')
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

select c.name as category,s.name as arena,count(m.id) as active_matchups
from public.categories c
join public.subcategories s on s.category_id=c.id
left join public.matchups m on m.subcategory_id=s.id and m.status='active'
where s.slug in ('80s-adventure-sci-fi','80s-comedy-classics','90s-action-thrillers','90s-family-movie-favorites','2000s-movie-favorites','animated-movie-goats','movie-franchises','90s-animated-tv-favorites','2000s-sitcom-favorites','streaming-tv-favorites')
group by c.name,s.name
order by c.name,s.name;

select count(*) as total_active_matchups from public.matchups where status='active';
