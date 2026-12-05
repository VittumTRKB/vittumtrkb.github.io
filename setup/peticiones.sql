-- Run once in the Supabase SQL editor, as project owner.
begin;
create table public.vittum_rounds(id bigint generated always as identity primary key,title text not null,is_open boolean not null default true);
create unique index vittum_one_open on public.vittum_rounds(is_open) where is_open;
create table public.vittum_proposals(id uuid primary key default gen_random_uuid(),round_id bigint not null references public.vittum_rounds(id) on delete cascade,title text not null check(char_length(title) between 1 and 150),platform text not null check(platform in ('PS2','NDS','N3DS','PS1','PSP','NES','SNES','GB','GBC','GBA','N64','GameCube','Wii','Mega Drive','Saturn','Dreamcast','Visual Novel')),title_key text generated always as (lower(regexp_replace(btrim(title),'[[:space:]]+',' ','g'))) stored,created_by uuid references auth.users(id) on delete set null,unique(round_id,platform,title_key),unique(round_id,id));
create table public.vittum_votes(round_id bigint not null,user_id uuid not null references auth.users(id) on delete cascade,proposal_id uuid not null,primary key(round_id,user_id),foreign key(round_id,proposal_id) references public.vittum_proposals(round_id,id) on delete cascade);
create index vittum_votes_proposal on public.vittum_votes(round_id,proposal_id);
alter table public.vittum_rounds enable row level security;
alter table public.vittum_proposals enable row level security;
alter table public.vittum_votes enable row level security;
revoke all on public.vittum_rounds,public.vittum_proposals,public.vittum_votes from public,anon,authenticated;
create function public.vittum_request_board() returns jsonb language plpgsql stable security definer set search_path='' as $$
declare r public.vittum_rounds%rowtype; out_rows jsonb; mine uuid;
begin
 select * into r from public.vittum_rounds order by id desc limit 1;
 if r.id is null then return jsonb_build_object('round',null,'rows','[]'::jsonb,'mine',null); end if;
 select coalesce(jsonb_agg(to_jsonb(x) order by x.votes desc,x.title),'[]'::jsonb) into out_rows from (select p.id,p.title,p.platform,count(v.user_id) as votes from public.vittum_proposals p left join public.vittum_votes v on v.round_id=p.round_id and v.proposal_id=p.id where p.round_id=r.id group by p.id) x;
 select proposal_id into mine from public.vittum_votes where round_id=r.id and user_id=auth.uid();
 return jsonb_build_object('round',to_jsonb(r),'rows',out_rows,'mine',mine);
end $$;
create function public.vittum_vote(p_round bigint,p_proposal uuid) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); opened boolean;
begin
 if u is null then raise exception 'Authentication required'; end if;
 select is_open into opened from public.vittum_rounds where id=p_round for share;
 if opened is distinct from true then raise exception 'Round closed'; end if;
 if not exists(select 1 from public.vittum_proposals where round_id=p_round and id=p_proposal) then raise exception 'Unknown proposal'; end if;
 insert into public.vittum_votes(round_id,user_id,proposal_id) values(p_round,u,p_proposal) on conflict(round_id,user_id) do update set proposal_id=excluded.proposal_id;
end $$;
create function public.vittum_propose(p_round bigint,p_title text,p_platform text) returns uuid language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); opened boolean; pid uuid; clean text:=regexp_replace(btrim(p_title),'[[:space:]]+',' ','g');
begin
 if u is null then raise exception 'Authentication required'; end if;
 select is_open into opened from public.vittum_rounds where id=p_round for share;
 if opened is distinct from true then raise exception 'Round closed'; end if;
 if clean is null or char_length(clean) not between 1 and 150 then raise exception 'Invalid title'; end if;
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));
 select id into pid from public.vittum_proposals where round_id=p_round and platform=p_platform and title_key=lower(clean);
 if pid is null then
 if (select count(*) from public.vittum_proposals where round_id=p_round and created_by=u)>=5 then raise exception 'Proposal limit'; end if;
 insert into public.vittum_proposals(round_id,title,platform,created_by) values(p_round,clean,p_platform,u) on conflict(round_id,platform,title_key) do nothing returning id into pid;
 if pid is null then select id into pid from public.vittum_proposals where round_id=p_round and platform=p_platform and title_key=lower(clean); end if;
 end if;
 perform public.vittum_vote(p_round,pid);return pid;
end $$;
revoke all on function public.vittum_request_board(),public.vittum_vote(bigint,uuid),public.vittum_propose(bigint,text,text) from public,anon,authenticated;
grant execute on function public.vittum_request_board() to anon,authenticated;
grant execute on function public.vittum_vote(bigint,uuid),public.vittum_propose(bigint,text,text) to authenticated;
insert into public.vittum_rounds(title) values('Ronda 1 / Round 1');
commit;
-- Owner: close round using UPDATE public.vittum_rounds SET is_open=false WHERE is_open;
-- Owner: new round using INSERT INTO public.vittum_rounds(title) VALUES ('Ronda 2 / Round 2');
