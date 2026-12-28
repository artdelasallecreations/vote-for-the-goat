-- Vote for the GOAT: new category matchup launch pack
-- Adds 24 curated arenas and 144 head-to-head matchups (6 per arena).
-- Safe to rerun; existing matchups in either contender order are skipped.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

with matchup_data(category_name, subcategory_name, contender_a, contender_b) as (
 values
  ('History', 'Ancient Civilizations', 'Ancient Egypt', 'Ancient Rome'),
  ('History', 'Ancient Civilizations', 'Ancient Egypt', 'Ancient Greece'),
  ('History', 'Ancient Civilizations', 'Ancient Egypt', 'Maya Civilization'),
  ('History', 'Ancient Civilizations', 'Ancient Rome', 'Ancient Greece'),
  ('History', 'Ancient Civilizations', 'Ancient Rome', 'Maya Civilization'),
  ('History', 'Ancient Civilizations', 'Ancient Greece', 'Maya Civilization'),
  ('History', 'World Leaders', 'Abraham Lincoln', 'Nelson Mandela'),
  ('History', 'World Leaders', 'Abraham Lincoln', 'Winston Churchill'),
  ('History', 'World Leaders', 'Abraham Lincoln', 'Mahatma Gandhi'),
  ('History', 'World Leaders', 'Nelson Mandela', 'Winston Churchill'),
  ('History', 'World Leaders', 'Nelson Mandela', 'Mahatma Gandhi'),
  ('History', 'World Leaders', 'Winston Churchill', 'Mahatma Gandhi'),
  ('History', 'Explorers & Adventurers', 'Marco Polo', 'Amelia Earhart'),
  ('History', 'Explorers & Adventurers', 'Marco Polo', 'Ernest Shackleton'),
  ('History', 'Explorers & Adventurers', 'Marco Polo', 'Ibn Battuta'),
  ('History', 'Explorers & Adventurers', 'Amelia Earhart', 'Ernest Shackleton'),
  ('History', 'Explorers & Adventurers', 'Amelia Earhart', 'Ibn Battuta'),
  ('History', 'Explorers & Adventurers', 'Ernest Shackleton', 'Ibn Battuta'),
  ('History', 'Historic Inventions', 'Printing Press', 'Telephone'),
  ('History', 'Historic Inventions', 'Printing Press', 'Airplane'),
  ('History', 'Historic Inventions', 'Printing Press', 'Internet'),
  ('History', 'Historic Inventions', 'Telephone', 'Airplane'),
  ('History', 'Historic Inventions', 'Telephone', 'Internet'),
  ('History', 'Historic Inventions', 'Airplane', 'Internet'),
  ('Technology', 'Technology Companies', 'Apple', 'Microsoft'),
  ('Technology', 'Technology Companies', 'Apple', 'Google'),
  ('Technology', 'Technology Companies', 'Apple', 'Samsung'),
  ('Technology', 'Technology Companies', 'Microsoft', 'Google'),
  ('Technology', 'Technology Companies', 'Microsoft', 'Samsung'),
  ('Technology', 'Technology Companies', 'Google', 'Samsung'),
  ('Technology', 'Smartphones', 'iPhone', 'Samsung Galaxy'),
  ('Technology', 'Smartphones', 'iPhone', 'Google Pixel'),
  ('Technology', 'Smartphones', 'iPhone', 'Motorola Razr'),
  ('Technology', 'Smartphones', 'Samsung Galaxy', 'Google Pixel'),
  ('Technology', 'Smartphones', 'Samsung Galaxy', 'Motorola Razr'),
  ('Technology', 'Smartphones', 'Google Pixel', 'Motorola Razr'),
  ('Technology', 'Video Game Consoles', 'Nintendo Switch', 'PlayStation 5'),
  ('Technology', 'Video Game Consoles', 'Nintendo Switch', 'Xbox Series X'),
  ('Technology', 'Video Game Consoles', 'Nintendo Switch', 'Super Nintendo'),
  ('Technology', 'Video Game Consoles', 'PlayStation 5', 'Xbox Series X'),
  ('Technology', 'Video Game Consoles', 'PlayStation 5', 'Super Nintendo'),
  ('Technology', 'Video Game Consoles', 'Xbox Series X', 'Super Nintendo'),
  ('Technology', 'Tech Innovations', 'Personal Computer', 'World Wide Web'),
  ('Technology', 'Tech Innovations', 'Personal Computer', 'GPS'),
  ('Technology', 'Tech Innovations', 'Personal Computer', 'Artificial Intelligence'),
  ('Technology', 'Tech Innovations', 'World Wide Web', 'GPS'),
  ('Technology', 'Tech Innovations', 'World Wide Web', 'Artificial Intelligence'),
  ('Technology', 'Tech Innovations', 'GPS', 'Artificial Intelligence'),
  ('Art & Design', 'Greatest Artists', 'Leonardo da Vinci', 'Vincent van Gogh'),
  ('Art & Design', 'Greatest Artists', 'Leonardo da Vinci', 'Pablo Picasso'),
  ('Art & Design', 'Greatest Artists', 'Leonardo da Vinci', 'Frida Kahlo'),
  ('Art & Design', 'Greatest Artists', 'Vincent van Gogh', 'Pablo Picasso'),
  ('Art & Design', 'Greatest Artists', 'Vincent van Gogh', 'Frida Kahlo'),
  ('Art & Design', 'Greatest Artists', 'Pablo Picasso', 'Frida Kahlo'),
  ('Art & Design', 'Famous Paintings', 'Mona Lisa', 'Starry Night'),
  ('Art & Design', 'Famous Paintings', 'Mona Lisa', 'The Persistence of Memory'),
  ('Art & Design', 'Famous Paintings', 'Mona Lisa', 'The Great Wave off Kanagawa'),
  ('Art & Design', 'Famous Paintings', 'Starry Night', 'The Persistence of Memory'),
  ('Art & Design', 'Famous Paintings', 'Starry Night', 'The Great Wave off Kanagawa'),
  ('Art & Design', 'Famous Paintings', 'The Persistence of Memory', 'The Great Wave off Kanagawa'),
  ('Art & Design', 'Architecture', 'Taj Mahal', 'Sydney Opera House'),
  ('Art & Design', 'Architecture', 'Taj Mahal', 'Fallingwater'),
  ('Art & Design', 'Architecture', 'Taj Mahal', 'Sagrada Familia'),
  ('Art & Design', 'Architecture', 'Sydney Opera House', 'Fallingwater'),
  ('Art & Design', 'Architecture', 'Sydney Opera House', 'Sagrada Familia'),
  ('Art & Design', 'Architecture', 'Fallingwater', 'Sagrada Familia'),
  ('Art & Design', 'Comic Book Artists', 'Jack Kirby', 'Jim Lee'),
  ('Art & Design', 'Comic Book Artists', 'Jack Kirby', 'Todd McFarlane'),
  ('Art & Design', 'Comic Book Artists', 'Jack Kirby', 'Alex Ross'),
  ('Art & Design', 'Comic Book Artists', 'Jim Lee', 'Todd McFarlane'),
  ('Art & Design', 'Comic Book Artists', 'Jim Lee', 'Alex Ross'),
  ('Art & Design', 'Comic Book Artists', 'Todd McFarlane', 'Alex Ross'),
  ('Cars & Transportation', 'Sports Cars', 'Porsche 911', 'Chevrolet Corvette'),
  ('Cars & Transportation', 'Sports Cars', 'Porsche 911', 'Nissan GT-R'),
  ('Cars & Transportation', 'Sports Cars', 'Porsche 911', 'Mazda MX-5 Miata'),
  ('Cars & Transportation', 'Sports Cars', 'Chevrolet Corvette', 'Nissan GT-R'),
  ('Cars & Transportation', 'Sports Cars', 'Chevrolet Corvette', 'Mazda MX-5 Miata'),
  ('Cars & Transportation', 'Sports Cars', 'Nissan GT-R', 'Mazda MX-5 Miata'),
  ('Cars & Transportation', 'Classic Cars', 'Ford Mustang 1965', 'Chevrolet Bel Air 1957'),
  ('Cars & Transportation', 'Classic Cars', 'Ford Mustang 1965', 'Volkswagen Beetle'),
  ('Cars & Transportation', 'Classic Cars', 'Ford Mustang 1965', 'Jaguar E-Type'),
  ('Cars & Transportation', 'Classic Cars', 'Chevrolet Bel Air 1957', 'Volkswagen Beetle'),
  ('Cars & Transportation', 'Classic Cars', 'Chevrolet Bel Air 1957', 'Jaguar E-Type'),
  ('Cars & Transportation', 'Classic Cars', 'Volkswagen Beetle', 'Jaguar E-Type'),
  ('Cars & Transportation', 'Muscle Cars', 'Dodge Charger', 'Pontiac GTO'),
  ('Cars & Transportation', 'Muscle Cars', 'Dodge Charger', 'Chevrolet Camaro'),
  ('Cars & Transportation', 'Muscle Cars', 'Dodge Charger', 'Plymouth Hemi Cuda'),
  ('Cars & Transportation', 'Muscle Cars', 'Pontiac GTO', 'Chevrolet Camaro'),
  ('Cars & Transportation', 'Muscle Cars', 'Pontiac GTO', 'Plymouth Hemi Cuda'),
  ('Cars & Transportation', 'Muscle Cars', 'Chevrolet Camaro', 'Plymouth Hemi Cuda'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'McLaren F1', 'Ferrari LaFerrari'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'McLaren F1', 'Bugatti Veyron'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'McLaren F1', 'Lamborghini Aventador'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'Ferrari LaFerrari', 'Bugatti Veyron'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'Ferrari LaFerrari', 'Lamborghini Aventador'),
  ('Cars & Transportation', 'Supercars & Hypercars', 'Bugatti Veyron', 'Lamborghini Aventador'),
  ('Travel & Places', 'World Cities', 'New York City', 'London'),
  ('Travel & Places', 'World Cities', 'New York City', 'Tokyo'),
  ('Travel & Places', 'World Cities', 'New York City', 'Paris'),
  ('Travel & Places', 'World Cities', 'London', 'Tokyo'),
  ('Travel & Places', 'World Cities', 'London', 'Paris'),
  ('Travel & Places', 'World Cities', 'Tokyo', 'Paris'),
  ('Travel & Places', 'National Parks', 'Yellowstone', 'Yosemite'),
  ('Travel & Places', 'National Parks', 'Yellowstone', 'Grand Canyon'),
  ('Travel & Places', 'National Parks', 'Yellowstone', 'Zion'),
  ('Travel & Places', 'National Parks', 'Yosemite', 'Grand Canyon'),
  ('Travel & Places', 'National Parks', 'Yosemite', 'Zion'),
  ('Travel & Places', 'National Parks', 'Grand Canyon', 'Zion'),
  ('Travel & Places', 'Famous Landmarks', 'Eiffel Tower', 'Statue of Liberty'),
  ('Travel & Places', 'Famous Landmarks', 'Eiffel Tower', 'Great Wall of China'),
  ('Travel & Places', 'Famous Landmarks', 'Eiffel Tower', 'Colosseum'),
  ('Travel & Places', 'Famous Landmarks', 'Statue of Liberty', 'Great Wall of China'),
  ('Travel & Places', 'Famous Landmarks', 'Statue of Liberty', 'Colosseum'),
  ('Travel & Places', 'Famous Landmarks', 'Great Wall of China', 'Colosseum'),
  ('Travel & Places', 'Beaches & Islands', 'Maui', 'Bora Bora'),
  ('Travel & Places', 'Beaches & Islands', 'Maui', 'Maldives'),
  ('Travel & Places', 'Beaches & Islands', 'Maui', 'Seychelles'),
  ('Travel & Places', 'Beaches & Islands', 'Bora Bora', 'Maldives'),
  ('Travel & Places', 'Beaches & Islands', 'Bora Bora', 'Seychelles'),
  ('Travel & Places', 'Beaches & Islands', 'Maldives', 'Seychelles'),
  ('Fashion & Style', 'Sneakers', 'Air Jordan 1', 'Nike Air Force 1'),
  ('Fashion & Style', 'Sneakers', 'Air Jordan 1', 'Adidas Superstar'),
  ('Fashion & Style', 'Sneakers', 'Air Jordan 1', 'Converse Chuck Taylor'),
  ('Fashion & Style', 'Sneakers', 'Nike Air Force 1', 'Adidas Superstar'),
  ('Fashion & Style', 'Sneakers', 'Nike Air Force 1', 'Converse Chuck Taylor'),
  ('Fashion & Style', 'Sneakers', 'Adidas Superstar', 'Converse Chuck Taylor'),
  ('Fashion & Style', 'Clothing Brands', 'Nike', 'Adidas'),
  ('Fashion & Style', 'Clothing Brands', 'Nike', 'Levi''s'),
  ('Fashion & Style', 'Clothing Brands', 'Nike', 'Ralph Lauren'),
  ('Fashion & Style', 'Clothing Brands', 'Adidas', 'Levi''s'),
  ('Fashion & Style', 'Clothing Brands', 'Adidas', 'Ralph Lauren'),
  ('Fashion & Style', 'Clothing Brands', 'Levi''s', 'Ralph Lauren'),
  ('Fashion & Style', 'Fashion Designers', 'Coco Chanel', 'Giorgio Armani'),
  ('Fashion & Style', 'Fashion Designers', 'Coco Chanel', 'Ralph Lauren'),
  ('Fashion & Style', 'Fashion Designers', 'Coco Chanel', 'Alexander McQueen'),
  ('Fashion & Style', 'Fashion Designers', 'Giorgio Armani', 'Ralph Lauren'),
  ('Fashion & Style', 'Fashion Designers', 'Giorgio Armani', 'Alexander McQueen'),
  ('Fashion & Style', 'Fashion Designers', 'Ralph Lauren', 'Alexander McQueen'),
  ('Fashion & Style', 'Streetwear', 'Supreme', 'Stüssy'),
  ('Fashion & Style', 'Streetwear', 'Supreme', 'Off-White'),
  ('Fashion & Style', 'Streetwear', 'Supreme', 'BAPE'),
  ('Fashion & Style', 'Streetwear', 'Stüssy', 'Off-White'),
  ('Fashion & Style', 'Streetwear', 'Stüssy', 'BAPE'),
  ('Fashion & Style', 'Streetwear', 'Off-White', 'BAPE')
)
insert into public.matchups (category_id, subcategory_id, contender_a, contender_b, status)
select c.id, s.id, d.contender_a, d.contender_b, 'active'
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

select c.name as category, count(m.id) as active_matchups
from public.categories c
left join public.matchups m on m.category_id=c.id and m.status='active'
where c.is_active=true
group by c.id,c.name,c.sort_order
order by c.sort_order;

select count(*) as total_active_matchups from public.matchups where status='active';
