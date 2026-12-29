-- Vote for the GOAT: Sports, Games, Food & Internet Culture Expansion Pack 5
-- Adds 13 arenas and 130 curated head-to-head matchups.
-- Creates the new Internet & Pop Culture category and its four arenas.
-- Safe to rerun: category/arenas are upserted; duplicate matchup pairs in either order are skipped.
-- Existing votes and collections are not deleted or modified.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.categories (name,slug,icon,sort_order,is_active)
values ('Internet & Pop Culture','internet-pop-culture','🌐',17,true)
on conflict (name) do update
set slug=excluded.slug, icon=excluded.icon, sort_order=excluded.sort_order, is_active=true;

insert into public.subcategories (category_id,name,slug,sort_order,is_active)
select c.id,v.name,v.slug,v.sort_order::integer,true
from (values
 ('Sports','NBA Stars of Today','nba-stars-of-today',410),
 ('Sports','NFL Stars of Today','nfl-stars-of-today',411),
 ('Sports','Soccer Stars of Today','soccer-stars-of-today',412),
 ('Games','Party & Social Games','party-social-games',410),
 ('Games','Mobile Game Favorites','mobile-game-favorites',411),
 ('Games','Indie Game Favorites','indie-game-favorites',412),
 ('Food','Snacks & Candy','snacks-candy',410),
 ('Food','Fast-Casual Favorites','fast-casual-favorites',411),
 ('Food','Comfort Food Showdown','comfort-food-showdown',412),
 ('Internet & Pop Culture','Internet Creators','internet-creators',1),
 ('Internet & Pop Culture','Meme Hall of Fame','meme-hall-of-fame',2),
 ('Internet & Pop Culture','Social Media Platforms','social-media-platforms',3),
 ('Internet & Pop Culture','Viral Internet Moments','viral-internet-moments',4)
) as v(category_name,name,slug,sort_order)
join public.categories c on c.name=v.category_name
on conflict (category_id,slug) do update
set name=excluded.name,sort_order=excluded.sort_order,is_active=true;

with matchup_data(category_name,subcategory_name,contender_a,contender_b) as (
 values
 ('Sports','NBA Stars of Today','LeBron James','Stephen Curry'),
 ('Sports','NBA Stars of Today','LeBron James','Nikola Jokić'),
 ('Sports','NBA Stars of Today','LeBron James','Luka Dončić'),
 ('Sports','NBA Stars of Today','LeBron James','Shai Gilgeous-Alexander'),
 ('Sports','NBA Stars of Today','Stephen Curry','Nikola Jokić'),
 ('Sports','NBA Stars of Today','Stephen Curry','Luka Dončić'),
 ('Sports','NBA Stars of Today','Stephen Curry','Shai Gilgeous-Alexander'),
 ('Sports','NBA Stars of Today','Nikola Jokić','Luka Dončić'),
 ('Sports','NBA Stars of Today','Nikola Jokić','Shai Gilgeous-Alexander'),
 ('Sports','NBA Stars of Today','Luka Dončić','Shai Gilgeous-Alexander'),
 ('Sports','NFL Stars of Today','Patrick Mahomes','Josh Allen'),
 ('Sports','NFL Stars of Today','Patrick Mahomes','Lamar Jackson'),
 ('Sports','NFL Stars of Today','Patrick Mahomes','Joe Burrow'),
 ('Sports','NFL Stars of Today','Patrick Mahomes','Jalen Hurts'),
 ('Sports','NFL Stars of Today','Josh Allen','Lamar Jackson'),
 ('Sports','NFL Stars of Today','Josh Allen','Joe Burrow'),
 ('Sports','NFL Stars of Today','Josh Allen','Jalen Hurts'),
 ('Sports','NFL Stars of Today','Lamar Jackson','Joe Burrow'),
 ('Sports','NFL Stars of Today','Lamar Jackson','Jalen Hurts'),
 ('Sports','NFL Stars of Today','Joe Burrow','Jalen Hurts'),
 ('Sports','Soccer Stars of Today','Lionel Messi','Kylian Mbappé'),
 ('Sports','Soccer Stars of Today','Lionel Messi','Erling Haaland'),
 ('Sports','Soccer Stars of Today','Lionel Messi','Jude Bellingham'),
 ('Sports','Soccer Stars of Today','Lionel Messi','Lamine Yamal'),
 ('Sports','Soccer Stars of Today','Kylian Mbappé','Erling Haaland'),
 ('Sports','Soccer Stars of Today','Kylian Mbappé','Jude Bellingham'),
 ('Sports','Soccer Stars of Today','Kylian Mbappé','Lamine Yamal'),
 ('Sports','Soccer Stars of Today','Erling Haaland','Jude Bellingham'),
 ('Sports','Soccer Stars of Today','Erling Haaland','Lamine Yamal'),
 ('Sports','Soccer Stars of Today','Jude Bellingham','Lamine Yamal'),
 ('Games','Party & Social Games','Mario Kart 8 Deluxe','Among Us'),
 ('Games','Party & Social Games','Mario Kart 8 Deluxe','Jackbox Party Pack'),
 ('Games','Party & Social Games','Mario Kart 8 Deluxe','Fall Guys'),
 ('Games','Party & Social Games','Mario Kart 8 Deluxe','Overcooked! 2'),
 ('Games','Party & Social Games','Among Us','Jackbox Party Pack'),
 ('Games','Party & Social Games','Among Us','Fall Guys'),
 ('Games','Party & Social Games','Among Us','Overcooked! 2'),
 ('Games','Party & Social Games','Jackbox Party Pack','Fall Guys'),
 ('Games','Party & Social Games','Jackbox Party Pack','Overcooked! 2'),
 ('Games','Party & Social Games','Fall Guys','Overcooked! 2'),
 ('Games','Mobile Game Favorites','Pokémon GO','Clash of Clans'),
 ('Games','Mobile Game Favorites','Pokémon GO','Subway Surfers'),
 ('Games','Mobile Game Favorites','Pokémon GO','Brawl Stars'),
 ('Games','Mobile Game Favorites','Pokémon GO','Candy Crush Saga'),
 ('Games','Mobile Game Favorites','Clash of Clans','Subway Surfers'),
 ('Games','Mobile Game Favorites','Clash of Clans','Brawl Stars'),
 ('Games','Mobile Game Favorites','Clash of Clans','Candy Crush Saga'),
 ('Games','Mobile Game Favorites','Subway Surfers','Brawl Stars'),
 ('Games','Mobile Game Favorites','Subway Surfers','Candy Crush Saga'),
 ('Games','Mobile Game Favorites','Brawl Stars','Candy Crush Saga'),
 ('Games','Indie Game Favorites','Stardew Valley','Hades'),
 ('Games','Indie Game Favorites','Stardew Valley','Hollow Knight'),
 ('Games','Indie Game Favorites','Stardew Valley','Celeste'),
 ('Games','Indie Game Favorites','Stardew Valley','Undertale'),
 ('Games','Indie Game Favorites','Hades','Hollow Knight'),
 ('Games','Indie Game Favorites','Hades','Celeste'),
 ('Games','Indie Game Favorites','Hades','Undertale'),
 ('Games','Indie Game Favorites','Hollow Knight','Celeste'),
 ('Games','Indie Game Favorites','Hollow Knight','Undertale'),
 ('Games','Indie Game Favorites','Celeste','Undertale'),
 ('Food','Snacks & Candy','Takis','Flamin'' Hot Cheetos'),
 ('Food','Snacks & Candy','Takis','Sour Patch Kids'),
 ('Food','Snacks & Candy','Takis','Reese''s Peanut Butter Cups'),
 ('Food','Snacks & Candy','Takis','Kit Kat'),
 ('Food','Snacks & Candy','Flamin'' Hot Cheetos','Sour Patch Kids'),
 ('Food','Snacks & Candy','Flamin'' Hot Cheetos','Reese''s Peanut Butter Cups'),
 ('Food','Snacks & Candy','Flamin'' Hot Cheetos','Kit Kat'),
 ('Food','Snacks & Candy','Sour Patch Kids','Reese''s Peanut Butter Cups'),
 ('Food','Snacks & Candy','Sour Patch Kids','Kit Kat'),
 ('Food','Snacks & Candy','Reese''s Peanut Butter Cups','Kit Kat'),
 ('Food','Fast-Casual Favorites','Chipotle','Chick-fil-A'),
 ('Food','Fast-Casual Favorites','Chipotle','Panda Express'),
 ('Food','Fast-Casual Favorites','Chipotle','Raising Cane''s'),
 ('Food','Fast-Casual Favorites','Chipotle','CAVA'),
 ('Food','Fast-Casual Favorites','Chick-fil-A','Panda Express'),
 ('Food','Fast-Casual Favorites','Chick-fil-A','Raising Cane''s'),
 ('Food','Fast-Casual Favorites','Chick-fil-A','CAVA'),
 ('Food','Fast-Casual Favorites','Panda Express','Raising Cane''s'),
 ('Food','Fast-Casual Favorites','Panda Express','CAVA'),
 ('Food','Fast-Casual Favorites','Raising Cane''s','CAVA'),
 ('Food','Comfort Food Showdown','Macaroni and cheese','Chicken tenders'),
 ('Food','Comfort Food Showdown','Macaroni and cheese','Grilled cheese'),
 ('Food','Comfort Food Showdown','Macaroni and cheese','Loaded baked potato'),
 ('Food','Comfort Food Showdown','Macaroni and cheese','Fried chicken'),
 ('Food','Comfort Food Showdown','Chicken tenders','Grilled cheese'),
 ('Food','Comfort Food Showdown','Chicken tenders','Loaded baked potato'),
 ('Food','Comfort Food Showdown','Chicken tenders','Fried chicken'),
 ('Food','Comfort Food Showdown','Grilled cheese','Loaded baked potato'),
 ('Food','Comfort Food Showdown','Grilled cheese','Fried chicken'),
 ('Food','Comfort Food Showdown','Loaded baked potato','Fried chicken'),
 ('Internet & Pop Culture','Internet Creators','Kai Cenat','IShowSpeed'),
 ('Internet & Pop Culture','Internet Creators','Kai Cenat','Khaby Lame'),
 ('Internet & Pop Culture','Internet Creators','Kai Cenat','Charli D''Amelio'),
 ('Internet & Pop Culture','Internet Creators','Kai Cenat','Pokimane'),
 ('Internet & Pop Culture','Internet Creators','IShowSpeed','Khaby Lame'),
 ('Internet & Pop Culture','Internet Creators','IShowSpeed','Charli D''Amelio'),
 ('Internet & Pop Culture','Internet Creators','IShowSpeed','Pokimane'),
 ('Internet & Pop Culture','Internet Creators','Khaby Lame','Charli D''Amelio'),
 ('Internet & Pop Culture','Internet Creators','Khaby Lame','Pokimane'),
 ('Internet & Pop Culture','Internet Creators','Charli D''Amelio','Pokimane'),
 ('Internet & Pop Culture','Meme Hall of Fame','Doge','Grumpy Cat'),
 ('Internet & Pop Culture','Meme Hall of Fame','Doge','Distracted Boyfriend'),
 ('Internet & Pop Culture','Meme Hall of Fame','Doge','Nyan Cat'),
 ('Internet & Pop Culture','Meme Hall of Fame','Doge','Rickroll'),
 ('Internet & Pop Culture','Meme Hall of Fame','Grumpy Cat','Distracted Boyfriend'),
 ('Internet & Pop Culture','Meme Hall of Fame','Grumpy Cat','Nyan Cat'),
 ('Internet & Pop Culture','Meme Hall of Fame','Grumpy Cat','Rickroll'),
 ('Internet & Pop Culture','Meme Hall of Fame','Distracted Boyfriend','Nyan Cat'),
 ('Internet & Pop Culture','Meme Hall of Fame','Distracted Boyfriend','Rickroll'),
 ('Internet & Pop Culture','Meme Hall of Fame','Nyan Cat','Rickroll'),
 ('Internet & Pop Culture','Social Media Platforms','TikTok','YouTube'),
 ('Internet & Pop Culture','Social Media Platforms','TikTok','Instagram'),
 ('Internet & Pop Culture','Social Media Platforms','TikTok','Snapchat'),
 ('Internet & Pop Culture','Social Media Platforms','TikTok','Twitch'),
 ('Internet & Pop Culture','Social Media Platforms','YouTube','Instagram'),
 ('Internet & Pop Culture','Social Media Platforms','YouTube','Snapchat'),
 ('Internet & Pop Culture','Social Media Platforms','YouTube','Twitch'),
 ('Internet & Pop Culture','Social Media Platforms','Instagram','Snapchat'),
 ('Internet & Pop Culture','Social Media Platforms','Instagram','Twitch'),
 ('Internet & Pop Culture','Social Media Platforms','Snapchat','Twitch'),
 ('Internet & Pop Culture','Viral Internet Moments','Ice Bucket Challenge','Harlem Shake'),
 ('Internet & Pop Culture','Viral Internet Moments','Ice Bucket Challenge','Bottle Flip Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Ice Bucket Challenge','Mannequin Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Ice Bucket Challenge','ALS Awareness Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Harlem Shake','Bottle Flip Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Harlem Shake','Mannequin Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Harlem Shake','ALS Awareness Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Bottle Flip Challenge','Mannequin Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Bottle Flip Challenge','ALS Awareness Challenge'),
 ('Internet & Pop Culture','Viral Internet Moments','Mannequin Challenge','ALS Awareness Challenge')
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
where s.slug in ('nba-stars-of-today','nfl-stars-of-today','soccer-stars-of-today','party-social-games','mobile-game-favorites','indie-game-favorites','snacks-candy','fast-casual-favorites','comfort-food-showdown','internet-creators','meme-hall-of-fame','social-media-platforms','viral-internet-moments')
group by c.name,s.name
order by c.name,s.name;

select count(*) as total_active_matchups from public.matchups where status='active';
