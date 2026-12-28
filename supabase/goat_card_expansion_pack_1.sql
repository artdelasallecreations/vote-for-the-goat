-- Vote for the GOAT: collectible card expansion pack 1
-- Adds three themed card sets, 12 new collectible cards, and card-back details.
-- Safe to rerun. Existing cards, votes, matchups, and user collections are preserved.

alter table public.goat_card_catalog
  add column if not exists set_name text not null default 'Foundations Set',
  add column if not exists back_story text not null default 'A milestone in your Vote for the GOAT journey.',
  add column if not exists stat_label text not null default 'COLLECTOR STATUS',
  add column if not exists stat_value text not null default 'MILESTONE UNLOCKED';

update public.goat_card_catalog set
  set_name = case
    when card_number <= 5 then 'The Voting Legends Set'
    else 'The Arena Explorer Set'
  end,
  back_story = subtitle,
  stat_label = case when unlock_categories > 0 then 'CATEGORIES EXPLORED' else 'VOTES CAST' end,
  stat_value = case when unlock_categories > 0 then unlock_categories::text || ' categories' else unlock_votes::text || ' votes' end
where card_number between 1 and 8;

insert into public.goat_card_catalog
  (card_slug,title,subtitle,rarity,card_number,unlock_votes,unlock_categories,set_name,back_story,stat_label,stat_value,is_active)
values
  ('vote-veteran','The Vote Veteran','The debates are part of your routine.','Epic',9,150,0,'The Voting Legends Set','You have moved beyond casual voting. Your voice is helping shape the community conversation.','VOTES CAST','150+',true),
  ('debate-regular','Debate Regular','You keep showing up for the great debates.','Rare',10,200,0,'The Voting Legends Set','A true regular knows that every matchup deserves a closer look. Keep making your voice count.','VOTES CAST','200+',true),
  ('community-pillar','Community Pillar','A familiar name in the GOAT community.','Epic',11,300,0,'The Voting Legends Set','Your steady participation helps turn individual opinions into a living community leaderboard.','VOTES CAST','300+',true),
  ('five-hundred-club','Five Hundred Club','Half a thousand calls on greatness.','Legendary',12,500,0,'The Voting Legends Set','Five hundred votes is a serious collection of opinions. You are now part of the club.','VOTES CAST','500+',true),
  ('thousand-strong','Thousand Strong','A thousand votes. A major milestone.','Legendary',13,1000,0,'The Voting Legends Set','You have helped shape hundreds of head-to-head debates across the Vote for the GOAT universe.','VOTES CAST','1,000+',true),
  ('two-thousand-voice','The Two-Thousand Voice','An elite level of community participation.','Legendary',14,2000,0,'The Voting Legends Set','Two thousand votes: your voice has become a major part of the community record.','VOTES CAST','2,000+',true),
  ('wide-world','The Wide World','You have explored twelve GOAT categories.','Epic',15,0,12,'The Arena Explorer Set','You do not stay in one lane. Your collection spans a dozen different worlds of competition.','CATEGORIES','12+',true),
  ('sixteen-realms','Sixteen Realms','Every category has a story worth debating.','Legendary',16,0,16,'The Arena Explorer Set','You have explored every main category currently available in the app. A true all-around collector.','CATEGORIES','16+',true),
  ('genre-hopper','Genre Hopper','You never stop discovering new arenas.','Rare',17,75,0,'The Arena Explorer Set','From one arena to the next, you keep discovering fresh matchups and unexpected contenders.','VOTES CAST','75+',true),
  ('matchup-marathon','Matchup Marathon','A long run of head-to-head decisions.','Epic',18,750,0,'The GOAT Society Set','Your dedication has carried you through a remarkable number of matchups. The debates never end.','VOTES CAST','750+',true),
  ('elite-elector','Elite Elector','Your ballot carries a thousand opinions.','Legendary',19,1500,0,'The GOAT Society Set','You have reached an elite voting milestone. Your collection tells the story of a dedicated GOAT voter.','VOTES CAST','1,500+',true),
  ('legendary-voice','Legendary Voice','A true legend of the voting community.','Legendary',20,3000,0,'The GOAT Society Set','Three thousand votes. You have become one of the most dedicated members of the Vote for the GOAT community.','VOTES CAST','3,000+',true)
on conflict (card_slug) do update set
  title=excluded.title,
  subtitle=excluded.subtitle,
  rarity=excluded.rarity,
  card_number=excluded.card_number,
  unlock_votes=excluded.unlock_votes,
  unlock_categories=excluded.unlock_categories,
  set_name=excluded.set_name,
  back_story=excluded.back_story,
  stat_label=excluded.stat_label,
  stat_value=excluded.stat_value,
  is_active=true;

-- The existing sync_goat_card_rewards() function automatically evaluates these
-- new vote/category thresholds; no replacement function is needed.
