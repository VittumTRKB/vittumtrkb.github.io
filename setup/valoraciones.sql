begin;

create table public.vittum_rating_projects (
  project_id text primary key check (project_id ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(project_id) <= 160)
);
insert into public.vittum_rating_projects (project_id)
values ('valkyrie-profile-covenant-of-the-plume');

create table public.vittum_translation_ratings (
  project_id text not null references public.vittum_rating_projects(project_id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  stars smallint not null check (stars between 1 and 5),
  primary key (project_id, user_id)
);
alter table public.vittum_rating_projects enable row level security;
alter table public.vittum_translation_ratings enable row level security;
revoke all on public.vittum_rating_projects, public.vittum_translation_ratings from public, anon, authenticated;

create function public.vittum_translation_rating(p_project text)
returns table (vote_count bigint, average numeric, my_rating smallint)
language sql stable security definer set search_path = ''
as $$
  select count(r.stars), round(avg(r.stars), 1),
         max(r.stars) filter (where r.user_id = (select auth.uid()))
  from public.vittum_rating_projects p
  left join public.vittum_translation_ratings r using (project_id)
  where p.project_id = p_project
  group by p.project_id;
$$;

create function public.vittum_rate_translation(p_project text, p_stars integer)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  voter uuid := auth.uid();
begin
  if voter is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if p_stars is null or p_stars not between 1 and 5 then
    raise exception 'Rating must be between 1 and 5' using errcode = '22023';
  end if;

  insert into public.vittum_translation_ratings (project_id, user_id, stars)
  values (p_project, voter, p_stars)
  on conflict (project_id, user_id) do update set stars = excluded.stars;
end;
$$;

revoke all on function public.vittum_translation_rating(text), public.vittum_rate_translation(text, integer) from public, anon, authenticated;
grant execute on function public.vittum_translation_rating(text) to anon, authenticated;
grant execute on function public.vittum_rate_translation(text, integer) to authenticated;

commit;
