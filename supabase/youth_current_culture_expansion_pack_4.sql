-- Vote for the GOAT: Youth & Current Culture Expansion Pack 4
-- Adds 9 arenas and 90 curated matchups spanning current music, K-pop,
-- recent movies, streaming, anime, YouTube creators, and modern games.
-- Built to complement the 80s/90s collections with recognizable newer choices.
-- Safe to rerun: arenas are upserted and duplicate matchups in either order are skipped.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.subcategories (category_id, name, slug, sort_order, is_active)
select c.id, v.name, v.slug, v.sort_order::integer, true
from (values
 ('Music','Current Pop Stars','current-pop-stars',401),
 ('Music','K-Pop & Global Groups','k-pop-global-groups',402),
 ('Movies','Recent Movie Blockbusters','recent-movie-blockbusters',403),
 ('Movies','Modern Animated Favorites','modern-animated-favorites',404),
 ('Movies','Movie Stars of Today','movie-stars-of-today',405),
 ('TV','Streaming & Teen Favorites','streaming-teen-favorites',406),
 ('TV','Anime Favorites','anime-favorites',407),
 ('TV','YouTube Creator Favorites','youtube-creator-favorites',408),
 ('Games','Modern Gaming Favorites','modern-gaming-favorites',409)
) as v(category_name,name,slug,sort_order)
join public.categories c on c.name=v.category_name
on conflict (category_id,slug) do update
set name=excluded.name, sort_order=excluded.sort_order, is_active=true;

with matchup_data(category_name,subcategory_name,contender_a,contender_b) as (
 values
 ('Music','Current Pop Stars','Taylor Swift','Billie Eilish'),
 ('Music','Current Pop Stars','Taylor Swift','Olivia Rodrigo'),
 ('Music','Current Pop Stars','Taylor Swift','Sabrina Carpenter'),
 ('Music','Current Pop Stars','Taylor Swift','Chappell Roan'),
 ('Music','Current Pop Stars','Billie Eilish','Olivia Rodrigo'),
 ('Music','Current Pop Stars','Billie Eilish','Sabrina Carpenter'),
 ('Music','Current Pop Stars','Billie Eilish','Chappell Roan'),
 ('Music','Current Pop Stars','Olivia Rodrigo','Sabrina Carpenter'),
 ('Music','Current Pop Stars','Olivia Rodrigo','Chappell Roan'),
 ('Music','Current Pop Stars','Sabrina Carpenter','Chappell Roan'),
 ('Music','K-Pop & Global Groups','BTS','BLACKPINK'),
 ('Music','K-Pop & Global Groups','BTS','Stray Kids'),
 ('Music','K-Pop & Global Groups','BTS','KATSEYE'),
 ('Music','K-Pop & Global Groups','BTS','ILLIT'),
 ('Music','K-Pop & Global Groups','BLACKPINK','Stray Kids'),
 ('Music','K-Pop & Global Groups','BLACKPINK','KATSEYE'),
 ('Music','K-Pop & Global Groups','BLACKPINK','ILLIT'),
 ('Music','K-Pop & Global Groups','Stray Kids','KATSEYE'),
 ('Music','K-Pop & Global Groups','Stray Kids','ILLIT'),
 ('Music','K-Pop & Global Groups','KATSEYE','ILLIT'),
 ('Movies','Recent Movie Blockbusters','Barbie','Wicked'),
 ('Movies','Recent Movie Blockbusters','Barbie','The Super Mario Bros. Movie'),
 ('Movies','Recent Movie Blockbusters','Barbie','Spider-Man: Across the Spider-Verse'),
 ('Movies','Recent Movie Blockbusters','Barbie','KPop Demon Hunters'),
 ('Movies','Recent Movie Blockbusters','Wicked','The Super Mario Bros. Movie'),
 ('Movies','Recent Movie Blockbusters','Wicked','Spider-Man: Across the Spider-Verse'),
 ('Movies','Recent Movie Blockbusters','Wicked','KPop Demon Hunters'),
 ('Movies','Recent Movie Blockbusters','The Super Mario Bros. Movie','Spider-Man: Across the Spider-Verse'),
 ('Movies','Recent Movie Blockbusters','The Super Mario Bros. Movie','KPop Demon Hunters'),
 ('Movies','Recent Movie Blockbusters','Spider-Man: Across the Spider-Verse','KPop Demon Hunters'),
 ('Movies','Modern Animated Favorites','Inside Out 2','The Wild Robot'),
 ('Movies','Modern Animated Favorites','Inside Out 2','Puss in Boots: The Last Wish'),
 ('Movies','Modern Animated Favorites','Inside Out 2','Encanto'),
 ('Movies','Modern Animated Favorites','Inside Out 2','Turning Red'),
 ('Movies','Modern Animated Favorites','The Wild Robot','Puss in Boots: The Last Wish'),
 ('Movies','Modern Animated Favorites','The Wild Robot','Encanto'),
 ('Movies','Modern Animated Favorites','The Wild Robot','Turning Red'),
 ('Movies','Modern Animated Favorites','Puss in Boots: The Last Wish','Encanto'),
 ('Movies','Modern Animated Favorites','Puss in Boots: The Last Wish','Turning Red'),
 ('Movies','Modern Animated Favorites','Encanto','Turning Red'),
 ('Movies','Movie Stars of Today','Zendaya','Timothée Chalamet'),
 ('Movies','Movie Stars of Today','Zendaya','Jenna Ortega'),
 ('Movies','Movie Stars of Today','Zendaya','Tom Holland'),
 ('Movies','Movie Stars of Today','Zendaya','Millie Bobby Brown'),
 ('Movies','Movie Stars of Today','Timothée Chalamet','Jenna Ortega'),
 ('Movies','Movie Stars of Today','Timothée Chalamet','Tom Holland'),
 ('Movies','Movie Stars of Today','Timothée Chalamet','Millie Bobby Brown'),
 ('Movies','Movie Stars of Today','Jenna Ortega','Tom Holland'),
 ('Movies','Movie Stars of Today','Jenna Ortega','Millie Bobby Brown'),
 ('Movies','Movie Stars of Today','Tom Holland','Millie Bobby Brown'),
 ('TV','Streaming & Teen Favorites','Wednesday','Stranger Things'),
 ('TV','Streaming & Teen Favorites','Wednesday','Percy Jackson and the Olympians'),
 ('TV','Streaming & Teen Favorites','Wednesday','Cobra Kai'),
 ('TV','Streaming & Teen Favorites','Wednesday','Avatar: The Last Airbender'),
 ('TV','Streaming & Teen Favorites','Stranger Things','Percy Jackson and the Olympians'),
 ('TV','Streaming & Teen Favorites','Stranger Things','Cobra Kai'),
 ('TV','Streaming & Teen Favorites','Stranger Things','Avatar: The Last Airbender'),
 ('TV','Streaming & Teen Favorites','Percy Jackson and the Olympians','Cobra Kai'),
 ('TV','Streaming & Teen Favorites','Percy Jackson and the Olympians','Avatar: The Last Airbender'),
 ('TV','Streaming & Teen Favorites','Cobra Kai','Avatar: The Last Airbender'),
 ('TV','Anime Favorites','Demon Slayer','Jujutsu Kaisen'),
 ('TV','Anime Favorites','Demon Slayer','My Hero Academia'),
 ('TV','Anime Favorites','Demon Slayer','Spy x Family'),
 ('TV','Anime Favorites','Demon Slayer','Naruto'),
 ('TV','Anime Favorites','Jujutsu Kaisen','My Hero Academia'),
 ('TV','Anime Favorites','Jujutsu Kaisen','Spy x Family'),
 ('TV','Anime Favorites','Jujutsu Kaisen','Naruto'),
 ('TV','Anime Favorites','My Hero Academia','Spy x Family'),
 ('TV','Anime Favorites','My Hero Academia','Naruto'),
 ('TV','Anime Favorites','Spy x Family','Naruto'),
 ('TV','YouTube Creator Favorites','MrBeast','Mark Rober'),
 ('TV','YouTube Creator Favorites','MrBeast','Dude Perfect'),
 ('TV','YouTube Creator Favorites','MrBeast','Unspeakable'),
 ('TV','YouTube Creator Favorites','MrBeast','PrestonPlayz'),
 ('TV','YouTube Creator Favorites','Mark Rober','Dude Perfect'),
 ('TV','YouTube Creator Favorites','Mark Rober','Unspeakable'),
 ('TV','YouTube Creator Favorites','Mark Rober','PrestonPlayz'),
 ('TV','YouTube Creator Favorites','Dude Perfect','Unspeakable'),
 ('TV','YouTube Creator Favorites','Dude Perfect','PrestonPlayz'),
 ('TV','YouTube Creator Favorites','Unspeakable','PrestonPlayz'),
 ('Games','Modern Gaming Favorites','Minecraft','Roblox'),
 ('Games','Modern Gaming Favorites','Minecraft','Fortnite'),
 ('Games','Modern Gaming Favorites','Minecraft','Among Us'),
 ('Games','Modern Gaming Favorites','Minecraft','Rocket League'),
 ('Games','Modern Gaming Favorites','Roblox','Fortnite'),
 ('Games','Modern Gaming Favorites','Roblox','Among Us'),
 ('Games','Modern Gaming Favorites','Roblox','Rocket League'),
 ('Games','Modern Gaming Favorites','Fortnite','Among Us'),
 ('Games','Modern Gaming Favorites','Fortnite','Rocket League'),
 ('Games','Modern Gaming Favorites','Among Us','Rocket League')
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
where s.slug in ('current-pop-stars','k-pop-global-groups','recent-movie-blockbusters','modern-animated-favorites','movie-stars-of-today','streaming-teen-favorites','anime-favorites','youtube-creator-favorites','modern-gaming-favorites')
group by c.name,s.name
order by c.name,s.name;

select count(*) as total_active_matchups from public.matchups where status='active';
