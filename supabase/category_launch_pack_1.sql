-- Vote for the GOAT: new category launch pack
-- Adds six new main categories and 48 starter subcategories.
-- Safe to rerun. Run in Supabase Dashboard -> SQL Editor -> New query -> Run.

insert into public.categories (name, slug, icon, sort_order, is_active)
values
  ('History','history','🏛️',11,true),
  ('Technology','technology','💻',12,true),
  ('Art & Design','art-and-design','🎨',13,true),
  ('Cars & Transportation','cars-and-transportation','🚗',14,true),
  ('Travel & Places','travel-and-places','🌎',15,true),
  ('Fashion & Style','fashion-and-style','👟',16,true)
on conflict (name) do update
set slug=excluded.slug, icon=excluded.icon, sort_order=excluded.sort_order, is_active=true;

insert into public.subcategories (category_id, name, slug, sort_order, is_active)
select c.id, v.name, v.slug, v.sort_order, true
from (values
  ('History','Ancient Civilizations','ancient-civilizations',1),
  ('History','World Leaders','world-leaders',2),
  ('History','Military Leaders','military-leaders',3),
  ('History','Explorers & Adventurers','explorers-adventurers',4),
  ('History','Revolutions & Movements','revolutions-movements',5),
  ('History','Ancient Wonders','ancient-wonders',6),
  ('History','Historical Figures','historical-figures',7),
  ('History','Historic Inventions','historic-inventions',8),

  ('Technology','Technology Companies','technology-companies',1),
  ('Technology','Smartphones','smartphones',2),
  ('Technology','Computers & Laptops','computers-laptops',3),
  ('Technology','Video Game Consoles','video-game-consoles',4),
  ('Technology','Tech Innovations','tech-innovations',5),
  ('Technology','Artificial Intelligence','artificial-intelligence',6),
  ('Technology','Apps & Software','apps-software',7),
  ('Technology','Gadgets','gadgets',8),

  ('Art & Design','Greatest Artists','greatest-artists',1),
  ('Art & Design','Famous Paintings','famous-paintings',2),
  ('Art & Design','Sculptors','sculptors',3),
  ('Art & Design','Art Movements','art-movements',4),
  ('Art & Design','Graphic Design','graphic-design',5),
  ('Art & Design','Architecture','architecture',6),
  ('Art & Design','Comic Book Artists','comic-book-artists',7),
  ('Art & Design','Album Cover Art','album-cover-art',8),

  ('Cars & Transportation','Sports Cars','sports-cars',1),
  ('Cars & Transportation','Classic Cars','classic-cars',2),
  ('Cars & Transportation','Muscle Cars','muscle-cars',3),
  ('Cars & Transportation','Supercars & Hypercars','supercars-hypercars',4),
  ('Cars & Transportation','Motorcycles','motorcycles',5),
  ('Cars & Transportation','Pickup Trucks','pickup-trucks',6),
  ('Cars & Transportation','Aircraft','aircraft',7),
  ('Cars & Transportation','Trains & Railways','trains-railways',8),

  ('Travel & Places','World Cities','world-cities',1),
  ('Travel & Places','Countries','countries',2),
  ('Travel & Places','Famous Landmarks','famous-landmarks',3),
  ('Travel & Places','National Parks','national-parks',4),
  ('Travel & Places','Beaches & Islands','beaches-islands',5),
  ('Travel & Places','Road Trips','road-trips',6),
  ('Travel & Places','Natural Wonders','natural-wonders',7),
  ('Travel & Places','Vacation Destinations','vacation-destinations',8),

  ('Fashion & Style','Sneakers','sneakers',1),
  ('Fashion & Style','Clothing Brands','clothing-brands',2),
  ('Fashion & Style','Fashion Designers','fashion-designers',3),
  ('Fashion & Style','Iconic Outfits','iconic-outfits',4),
  ('Fashion & Style','Watches','watches',5),
  ('Fashion & Style','Hairstyles','hairstyles',6),
  ('Fashion & Style','Streetwear','streetwear',7),
  ('Fashion & Style','Fashion Eras','fashion-eras',8)
) as v(category_name, name, slug, sort_order)
join public.categories c on c.name=v.category_name
on conflict (category_id, slug) do update
set name=excluded.name, sort_order=excluded.sort_order, is_active=true;

select c.name as category, count(s.id) as active_subcategories
from public.categories c
left join public.subcategories s on s.category_id=c.id and s.is_active=true
where c.is_active=true
group by c.id,c.name,c.sort_order
order by c.sort_order;
