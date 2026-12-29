-- Vote for the GOAT: read-only subcategory content audit
-- Run in Supabase SQL Editor. This does not change any data.
-- Lists every active subcategory, including those with zero active matchups.

with active_competitors as (
  select
    m.subcategory_id,
    lower(trim(x.contender)) as contender_key,
    min(trim(x.contender)) as contender_name
  from public.matchups m
  cross join lateral (
    values (m.contender_a), (m.contender_b)
  ) as x(contender)
  where m.status = 'active'
    and m.subcategory_id is not null
  group by m.subcategory_id, lower(trim(x.contender))
),
competitor_counts as (
  select subcategory_id, count(*)::integer as active_competitors
  from active_competitors
  group by subcategory_id
),
matchup_counts as (
  select
    subcategory_id,
    count(*) filter (where status = 'active')::integer as active_matchups,
    count(*)::integer as all_matchups
  from public.matchups
  where subcategory_id is not null
  group by subcategory_id
)
select
  c.name as category,
  s.name as subcategory,
  coalesce(mc.active_matchups, 0) as active_matchups,
  coalesce(cc.active_competitors, 0) as active_competitors,
  coalesce(mc.all_matchups, 0) - coalesce(mc.active_matchups, 0) as inactive_matchups,
  case
    when coalesce(mc.active_matchups, 0) = 0 then 'EMPTY - needs competitors'
    when coalesce(cc.active_competitors, 0) < 5 then 'THIN - fewer than 5 competitors'
    when coalesce(mc.active_matchups, 0) < 10 then 'THIN - fewer than 10 matchups'
    else 'HAS CONTENT'
  end as audit_status
from public.subcategories s
join public.categories c on c.id = s.category_id
left join matchup_counts mc on mc.subcategory_id = s.id
left join competitor_counts cc on cc.subcategory_id = s.id
where s.is_active = true
  and c.is_active = true
order by
  case
    when coalesce(mc.active_matchups, 0) = 0 then 0
    when coalesce(cc.active_competitors, 0) < 5 or coalesce(mc.active_matchups, 0) < 10 then 1
    else 2
  end,
  c.sort_order,
  s.sort_order,
  s.name;
