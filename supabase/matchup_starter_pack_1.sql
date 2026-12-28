-- Vote for the GOAT: curated matchup starter pack 1
-- Adds 10 focused subcategory arenas and 100 curated head-to-head matchups.
-- Safe to rerun: subcategories are upserted and existing exact matchups are skipped.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> paste and Run.

insert into public.subcategories (category_id, name, slug, sort_order, is_active)
select c.id, v.name, v.slug, v.sort_order, true
from (values
  ('Music', 'Rock Guitarists', 'rock-guitarists', 141),
  ('Movies', '90s Comedy Actors', '90s-comedy-actors', 140),
  ('Sports', 'NBA Dunkers', 'nba-dunkers', 140),
  ('TV', 'Classic Sitcom Characters', 'classic-sitcom-characters', 140),
  ('Food', 'Fast Food Fries', 'fast-food-fries', 140),
  ('Books', 'Fantasy Heroes', 'fantasy-heroes', 140),
  ('Games', 'Video Game Heroes', 'video-game-heroes', 140),
  ('Science', 'Famous Inventors', 'famous-inventors', 140),
  ('Nature', 'Apex Predators', 'apex-predators', 140),
  ('Geography', 'World Wonders', 'world-wonders', 140)
) as v(category_name, name, slug, sort_order)
join public.categories c on c.name = v.category_name
on conflict (category_id, slug) do update
set name = excluded.name, sort_order = excluded.sort_order, is_active = true;

with matchup_data(category_name, subcategory_name, contender_a, contender_b, symbol_a, symbol_b, detail_a, detail_b) as (
 values
  ('Music', 'Rock Guitarists', 'Jimi Hendrix', 'Eddie Van Halen', '🎸', '🔥', 'Innovative electric guitar pioneer', 'Virtuosic rock guitar innovator'),
  ('Music', 'Rock Guitarists', 'Jimmy Page', 'David Gilmour', '🎸', '🎶', 'Led Zeppelin guitarist', 'Pink Floyd guitarist'),
  ('Music', 'Rock Guitarists', 'Eric Clapton', 'Jeff Beck', '🎸', '🎸', 'Blues-rock guitar legend', 'Influential guitarist known for expressive playing'),
  ('Music', 'Rock Guitarists', 'Carlos Santana', 'Stevie Ray Vaughan', '🎸', '🤘', 'Latin rock guitar icon', 'Texas blues-rock virtuoso'),
  ('Music', 'Classic Rock', 'Queen', 'The Rolling Stones', '👑', '🎤', 'Theatrical arena-rock legends', 'Long-running rock institution'),
  ('Music', 'Heavy Metal', 'Black Sabbath', 'Metallica', '⚡', '🤘', 'Pioneers of heavy metal', 'Thrash metal giants'),
  ('Music', 'Country', 'Dolly Parton', 'Johnny Cash', '🦋', '🎸', 'Country singer-songwriter icon', 'Country music legend'),
  ('Music', 'Hip-Hop & Rap', 'Tupac Shakur', 'The Notorious B.I.G.', '🎤', '🎤', 'Influential West Coast rapper', 'Influential East Coast rapper'),
  ('Music', 'Soul', 'Aretha Franklin', 'Stevie Wonder', '🎙️', '🎹', 'Queen of Soul', 'Singer-songwriter and multi-instrumentalist'),
  ('Music', '90s', 'Nirvana', 'Pearl Jam', '🎸', '🎸', 'Grunge-era band', 'Seattle rock band'),
  ('Movies', '90s Comedy Actors', 'Jim Carrey', 'Robin Williams', '😂', '🎭', 'Physical comedy and unforgettable characters', 'Improvisational comedy and dramatic range'),
  ('Movies', '90s Comedy Actors', 'Adam Sandler', 'Mike Myers', '🤣', '🎬', 'Comedy star of the 1990s', 'Comedy actor and character performer'),
  ('Movies', '90s Comedy Actors', 'Eddie Murphy', 'Chris Rock', '🎤', '😂', 'Comedy and film superstar', 'Stand-up comic and film actor'),
  ('Movies', 'Dark Comedy', 'The Big Lebowski', 'Fargo', '🎳', '❄️', 'Offbeat cult comedy', 'Crime comedy with dark humor'),
  ('Movies', 'Slasher Horror', 'Halloween', 'A Nightmare on Elm Street', '🎃', '🌙', 'Iconic masked slasher franchise', 'Dream-stalking horror franchise'),
  ('Movies', 'Supernatural Horror', 'The Exorcist', 'The Shining', '😈', '🪓', 'Landmark possession horror', 'Psychological supernatural horror'),
  ('Movies', 'Epic Fantasy', 'The Lord of the Rings', 'Harry Potter', '💍', '⚡', 'Middle-earth fantasy saga', 'Wizarding-world saga'),
  ('Movies', 'Heist Films', 'Ocean''s Eleven', 'Heat', '🃏', '🚔', 'Stylish ensemble heist', 'Crime thriller with an iconic robbery'),
  ('Movies', 'Animation', 'Toy Story', 'The Lion King', '🤠', '🦁', 'Landmark computer-animated adventure', 'Beloved animated musical drama'),
  ('Movies', 'Science Fiction', 'The Matrix', 'Blade Runner', '🕶️', '🌆', 'Reality-bending science fiction', 'Neon-noir science fiction classic'),
  ('TV', 'Classic Sitcom Characters', 'Lucy Ricardo', 'Archie Bunker', '🍇', '📺', 'The iconic comic lead of I Love Lucy', 'The outspoken lead of All in the Family'),
  ('TV', 'Classic Sitcom Characters', 'Sam Malone', 'George Costanza', '🍻', '😬', 'The charming Cheers bartender', 'The famously neurotic Seinfeld friend'),
  ('TV', 'Workplace Sitcoms', 'The Office', 'Parks and Recreation', '📎', '🏛️', 'Workplace mockumentary comedy', 'Small-town government mockumentary'),
  ('TV', 'Family Sitcoms', 'The Fresh Prince of Bel-Air', 'Full House', '🎤', '🏠', 'Family sitcom with a fish-out-of-water premise', 'San Francisco family sitcom'),
  ('TV', 'Animated Sitcoms', 'The Simpsons', 'South Park', '🍩', '⛰️', 'Long-running animated satire', 'Provocative animated comedy'),
  ('TV', 'Prestige TV', 'Breaking Bad', 'The Sopranos', '🧪', '🛋️', 'Crime drama about a chemistry teacher', 'Influential mob drama'),
  ('TV', 'Fantasy Series', 'Game of Thrones', 'The Witcher', '🐉', '⚔️', 'Epic fantasy ensemble', 'Monster-hunting fantasy saga'),
  ('TV', 'Detective Series', 'Sherlock', 'True Detective', '🔎', '🌃', 'Modern take on the famous detective', 'Anthology crime mystery'),
  ('TV', 'Game Shows', 'Jeopardy!', 'Wheel of Fortune', '❓', '🎡', 'Knowledge-based quiz show', 'Word puzzle game show'),
  ('TV', 'Stand-Up Specials', 'Dave Chappelle', 'Chris Rock', '🎙️', '🎙️', 'Stand-up comedian and storyteller', 'Stand-up comedian and social commentator'),
  ('Sports', 'NBA Dunkers', 'Vince Carter', 'Michael Jordan', '🏀', '🐐', 'Famous high-flying dunker', 'Iconic in-game dunker'),
  ('Sports', 'NBA Dunkers', 'Dominique Wilkins', 'Blake Griffin', '💥', '🚀', 'Known as the Human Highlight Film', 'Explosive modern-era dunker'),
  ('Sports', 'NBA Dunkers', 'Jason Richardson', 'Zach LaVine', '🔥', '🪽', 'Two-time NBA Slam Dunk Contest champion', 'Two-time NBA Slam Dunk Contest champion'),
  ('Sports', 'NBA Dunkers', 'Dwight Howard', 'Julius Erving', '🦸', '✈️', 'Powerful center and dunk contest winner', 'Pioneering high-flyer'),
  ('Sports', 'Basketball', 'Michael Jordan', 'LeBron James', '🐐', '👑', 'Six-time NBA champion', 'All-around superstar'),
  ('Sports', 'Baseball Hitters', 'Babe Ruth', 'Hank Aaron', '⚾', '💪', 'Legendary slugger', 'Home-run and hitting great'),
  ('Sports', 'Baseball Pitchers', 'Sandy Koufax', 'Pedro Martinez', '⚾', '🔥', 'Dominant left-handed pitcher', 'Dominant power pitcher'),
  ('Sports', 'NFL Teams', 'Dallas Cowboys', 'Pittsburgh Steelers', '⭐', '🖤', 'Storied NFL franchise', 'Storied NFL franchise'),
  ('Sports', 'Soccer', 'Lionel Messi', 'Cristiano Ronaldo', '⚽', '⚽', 'Argentine football great', 'Portuguese football great'),
  ('Sports', 'Tennis', 'Serena Williams', 'Steffi Graf', '🎾', '🏆', 'Multiple-time Grand Slam champion', 'Multiple-time Grand Slam champion'),
  ('Food', 'Fast Food Fries', 'McDonald''s Fries', 'Five Guys Fries', '🍟', '🥔', 'Famous thin, crisp fries', 'Hand-cut style fries'),
  ('Food', 'Pizza Styles', 'New York-Style Pizza', 'Chicago Deep-Dish Pizza', '🍕', '🍕', 'Thin foldable slice', 'Deep, hearty pie'),
  ('Food', 'Regional BBQ', 'Texas Brisket', 'Carolina Pulled Pork', '🔥', '🐖', 'Smoked beef barbecue tradition', 'Vinegar- or mustard-sauce pork tradition'),
  ('Food', 'Burger Chains', 'In-N-Out Burger', 'Whataburger', '🍔', '🍔', 'West Coast burger favorite', 'Texas-born burger chain'),
  ('Food', 'Ice Cream Flavors', 'Vanilla', 'Chocolate', '🍦', '🍫', 'Classic versatile flavor', 'Rich cocoa flavor'),
  ('Food', 'Tacos & Mexican', 'Street Tacos', 'Crispy Tex-Mex Tacos', '🌮', '🌮', 'Small traditional-style tacos', 'Crunchy shell Tex-Mex favorite'),
  ('Food', 'Cookies', 'Chocolate Chip Cookies', 'Oatmeal Raisin Cookies', '🍪', '🍪', 'Classic bakery favorite', 'Chewy spiced cookie'),
  ('Food', 'Coffee Drinks', 'Latte', 'Cappuccino', '☕', '☕', 'Espresso with steamed milk', 'Espresso with foam-forward milk'),
  ('Food', 'Ribs', 'Baby Back Ribs', 'St. Louis-Style Ribs', '🍖', '🔥', 'Curved, tender pork ribs', 'Trimmed spare ribs'),
  ('Food', 'Cakes', 'Cheesecake', 'Chocolate Cake', '🍰', '🍫', 'Creamy rich dessert', 'Classic chocolate dessert'),
  ('Books', 'Fantasy Heroes', 'Frodo Baggins', 'Harry Potter', '💍', '⚡', 'Hobbit on an epic quest', 'Young wizard facing a dark lord'),
  ('Books', 'Fantasy Heroes', 'Gandalf', 'Dumbledore', '🧙', '🪄', 'Wizard of Middle-earth', 'Headmaster of Hogwarts'),
  ('Books', 'Epic Fantasy', 'The Lord of the Rings', 'A Song of Ice and Fire', '💍', '🐉', 'Classic high-fantasy saga', 'Political epic fantasy series'),
  ('Books', 'Classic Horror', 'Dracula', 'Frankenstein', '🧛', '⚡', 'Bram Stoker''s vampire novel', 'Mary Shelley''s science-fiction horror'),
  ('Books', 'Mystery & Thriller', 'Sherlock Holmes', 'Hercule Poirot', '🔎', '🕵️', 'Arthur Conan Doyle''s detective', 'Agatha Christie''s Belgian detective'),
  ('Books', 'Children''s Books', 'Where the Wild Things Are', 'The Cat in the Hat', '👹', '🎩', 'Maurice Sendak picture-book classic', 'Dr. Seuss rhyming classic'),
  ('Books', 'Science Fiction', 'Dune', 'The Hitchhiker''s Guide to the Galaxy', '🏜️', '🚀', 'Frank Herbert''s epic science fiction', 'Douglas Adams''s comic science fiction'),
  ('Books', 'Young Adult', 'The Hunger Games', 'The Maze Runner', '🏹', '🏃', 'Dystopian survival series', 'Dystopian maze adventure'),
  ('Books', 'Poetry', 'Maya Angelou', 'Robert Frost', '🖋️', '🍂', 'Poet and memoirist', 'American poet'),
  ('Books', 'Graphic Novels', 'Watchmen', 'Maus', '🦉', '📖', 'Groundbreaking superhero deconstruction', 'Pulitzer-winning graphic memoir'),
  ('Games', 'Video Game Heroes', 'Mario', 'Sonic the Hedgehog', '🍄', '💨', 'Nintendo platforming icon', 'Sega speedster'),
  ('Games', 'Video Game Heroes', 'Master Chief', 'Lara Croft', '🪖', '🧭', 'Halo''s armored hero', 'Tomb Raider adventurer'),
  ('Games', 'Game Characters', 'Link', 'Kirby', '🗡️', '⭐', 'Legend of Zelda hero', 'Star-suited Nintendo hero'),
  ('Games', 'Open World', 'The Legend of Zelda: Breath of the Wild', 'Red Dead Redemption 2', '🌿', '🐎', 'Open-world fantasy adventure', 'Open-world western epic'),
  ('Games', 'Racing Games', 'Mario Kart 8 Deluxe', 'Forza Horizon 5', '🏎️', '🚘', 'Arcade kart racer', 'Open-world driving game'),
  ('Games', 'Fighting Games', 'Street Fighter', 'Mortal Kombat', '🥋', '🐉', 'Foundational fighting-game series', 'Iconic martial-arts fighting series'),
  ('Games', 'RPGs', 'Final Fantasy VII', 'The Elder Scrolls V: Skyrim', '🌌', '🐉', 'Influential role-playing adventure', 'Open-world fantasy RPG'),
  ('Games', 'Survival Games', 'Minecraft', 'Subnautica', '⛏️', '🌊', 'Creative survival sandbox', 'Underwater survival adventure'),
  ('Games', 'Board Games', 'Chess', 'Catan', '♟️', '🏝️', 'Classic strategy game', 'Modern resource strategy game'),
  ('Games', 'Retro Games', 'Pac-Man', 'Space Invaders', '🟡', '👾', 'Maze-chase arcade classic', 'Fixed-shooter arcade classic'),
  ('Science', 'Famous Inventors', 'Nikola Tesla', 'Thomas Edison', '⚡', '💡', 'Electrical engineering pioneer', 'Prolific inventor and entrepreneur'),
  ('Science', 'Famous Inventors', 'Leonardo da Vinci', 'Benjamin Franklin', '🎨', '🪁', 'Renaissance inventor and artist', 'Inventor and statesman'),
  ('Science', 'Astronomy', 'Hubble Space Telescope', 'James Webb Space Telescope', '🔭', '🌌', 'Iconic space observatory', 'Infrared space observatory'),
  ('Science', 'Black Holes', 'Stellar-Mass Black Holes', 'Supermassive Black Holes', '🕳️', '🌌', 'Formed from massive stars', 'Found at the centers of many galaxies'),
  ('Science', 'Scientific Experiments', 'Michelson-Morley Experiment', 'Millikan Oil-Drop Experiment', '🧪', '⚛️', 'Famous test related to the luminiferous aether', 'Measured the elementary electric charge'),
  ('Science', 'Famous Equations', 'E = mc²', 'F = ma', '📐', '🧮', 'Mass-energy equivalence', 'Newton''s second law'),
  ('Science', 'Space Exploration', 'Apollo 11', 'Voyager 1', '🚀', '🛰️', 'First crewed Moon landing mission', 'Deep-space robotic explorer'),
  ('Science', 'Nobel Laureates', 'Marie Curie', 'Albert Einstein', '🏅', '🧠', 'Pioneering physicist and chemist', 'Theoretical physicist'),
  ('Science', 'Robotics', 'Industrial Robots', 'Humanoid Robots', '🤖', '🦾', 'Robots used in manufacturing', 'Robots designed with human-like form'),
  ('Science', 'Renewable Energy', 'Solar Power', 'Wind Power', '☀️', '🌬️', 'Electricity from sunlight', 'Electricity from moving air'),
  ('Nature', 'Apex Predators', 'Lion', 'Tiger', '🦁', '🐅', 'Social big cat of African ecosystems', 'Solitary big cat of Asia'),
  ('Nature', 'Apex Predators', 'Orca', 'Great White Shark', '🐋', '🦈', 'Highly social marine predator', 'Large predatory shark'),
  ('Nature', 'Big Cats', 'Cheetah', 'Leopard', '🐆', '🐾', 'Fast-running big cat', 'Adaptable spotted big cat'),
  ('Nature', 'Bears', 'Polar Bear', 'Grizzly Bear', '🐻‍❄️', '🐻', 'Arctic bear', 'North American brown bear'),
  ('Nature', 'Whales', 'Blue Whale', 'Humpback Whale', '🐳', '🌊', 'Largest known animal', 'Known for songs and acrobatics'),
  ('Nature', 'Birds of Prey', 'Bald Eagle', 'Peregrine Falcon', '🦅', '🪽', 'North American sea eagle', 'Fast-diving falcon'),
  ('Nature', 'Dinosaurs', 'Tyrannosaurus rex', 'Triceratops', '🦖', '🦕', 'Large theropod dinosaur', 'Three-horned ceratopsian dinosaur'),
  ('Nature', 'Primates', 'Chimpanzee', 'Gorilla', '🐒', '🦍', 'Highly intelligent great ape', 'Largest living primate'),
  ('Nature', 'Sharks', 'Great White Shark', 'Whale Shark', '🦈', '🐋', 'Large predatory shark', 'Largest living fish'),
  ('Nature', 'Dog Breeds', 'Labrador Retriever', 'Golden Retriever', '🐕', '🦮', 'Popular friendly retriever', 'Popular friendly retriever'),
  ('Geography', 'World Wonders', 'Great Wall of China', 'Petra', '🏯', '🏛️', 'Vast historic fortification', 'Ancient rock-cut city'),
  ('Geography', 'World Wonders', 'Machu Picchu', 'Taj Mahal', '⛰️', '🕌', 'Inca citadel in the Andes', 'Mausoleum in Agra'),
  ('Geography', 'World Capitals', 'Tokyo', 'Paris', '🗼', '🇫🇷', 'Capital of Japan', 'Capital of France'),
  ('Geography', 'Highest Mountains', 'Mount Everest', 'K2', '🏔️', '⛰️', 'Highest mountain above sea level', 'Second-highest mountain above sea level'),
  ('Geography', 'Longest Rivers', 'Nile River', 'Amazon River', '🌊', '🌿', 'Major river system in northeastern Africa', 'Major river system in South America'),
  ('Geography', 'National Parks of the US', 'Yellowstone', 'Yosemite', '🌋', '🏞️', 'Famous for geothermal features', 'Known for granite cliffs and waterfalls'),
  ('Geography', 'Famous Bridges', 'Golden Gate Bridge', 'Brooklyn Bridge', '🌉', '🌁', 'San Francisco landmark', 'New York City landmark'),
  ('Geography', 'Deserts of the World', 'Sahara Desert', 'Gobi Desert', '🏜️', '🐫', 'Vast hot desert in North Africa', 'Large desert region in Asia'),
  ('Geography', 'Major Waterfalls', 'Niagara Falls', 'Victoria Falls', '💦', '🌈', 'Famous North American waterfalls', 'Major waterfall on the Zambezi River'),
  ('Geography', 'US Cities', 'New York City', 'Los Angeles', '🗽', '🌴', 'Largest US city by population', 'Major West Coast metropolis')
)
insert into public.matchups
(category_id, subcategory_id, contender_a, contender_b, symbol_a, symbol_b, detail_a, detail_b, status)
select c.id, s.id, v.contender_a, v.contender_b, v.symbol_a, v.symbol_b, v.detail_a, v.detail_b, 'active'
from matchup_data v
join public.categories c on c.name = v.category_name
join public.subcategories s on s.category_id = c.id and s.name = v.subcategory_name
where not exists (
  select 1 from public.matchups m
  where m.category_id = c.id
    and m.subcategory_id = s.id
    and lower(trim(m.contender_a)) = lower(trim(v.contender_a))
    and lower(trim(m.contender_b)) = lower(trim(v.contender_b))
);

-- Verify how many active matchups are now available.
select c.name as category, count(m.id) as active_matchups
from public.categories c
left join public.matchups m on m.category_id = c.id and m.status = 'active'
group by c.id, c.name, c.sort_order
order by c.sort_order;

select count(*) as total_active_matchups
from public.matchups
where status = 'active';
