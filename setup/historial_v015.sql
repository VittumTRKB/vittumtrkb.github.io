-- Run after peticiones.sql, once. No public access to individual votes.
begin;
alter table public.vittum_rounds add column if not exists winner_proposal_id uuid;
create or replace function public.vittum_round_history() returns jsonb
language sql stable security definer set search_path='' as $$
with counts as (
 select p.round_id,p.id,p.title,p.platform,count(v.user_id) as votes
 from public.vittum_proposals p left join public.vittum_votes v on v.round_id=p.round_id and v.proposal_id=p.id
 join public.vittum_rounds r on r.id=p.round_id and not r.is_open
 group by p.round_id,p.id,p.title,p.platform
), ranked as (select *,dense_rank() over(partition by round_id order by votes desc) as pos from counts),
summary as (
 select r.id,r.title,
 coalesce((select jsonb_agg(jsonb_build_object('title',x.title,'platform',x.platform,'votes',x.votes) order by x.title) from ranked x where x.round_id=r.id and x.pos=1 and x.votes>0),'[]'::jsonb) as leaders,
 (select x.title from ranked x where x.round_id=r.id and x.id=r.winner_proposal_id and x.pos=1 and x.votes>0) as winner
 from public.vittum_rounds r where not r.is_open
)
select coalesce(jsonb_agg(to_jsonb(s) order by s.id desc),'[]'::jsonb) from summary s;
$$;
revoke all on function public.vittum_round_history() from public,anon,authenticated;
grant execute on function public.vittum_round_history() to anon,authenticated;
commit;
-- Owner only: after closing, select the winning proposal ID (one of the leaders).
-- UPDATE public.vittum_rounds SET winner_proposal_id='PROPOSAL_UUID' WHERE id=ROUND_ID AND NOT is_open;
-- Do not delete closed-round proposals or votes: history is calculated from retained data.
