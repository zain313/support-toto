-- Visitor counter for iqbait.com. Runs in its own Supabase project, never in the database of another app.
-- Real visits only: one per browser per day, from the day this was installed. Never insert a starting number.
-- No personal data: the visitor's address is only hashed for the daily limit, and deleted when the next day starts.

create schema visits;

-- Counts only. Kept for good.
create table visits.daily (
  day     date    not null,
  page    text    not null, -- first page opened that day
  country text    not null, -- two letters, '' when unknown
  source  text    not null, -- where the visitor came from (google.com, chatgpt.com, ...), '' when unknown
  visits  integer not null,
  primary key (day, page, country, source)
);

-- How many visits each network (hashed address) added today.
create table visits.networks (
  day     date    not null,
  network bytea   not null,
  visits  integer not null,
  primary key (day, network)
);

create table visits.salt (value text not null);
insert into visits.salt values (gen_random_uuid()::text || gen_random_uuid()::text);

create function public.visit_counts() returns json
language sql stable security definer set search_path = '' as $$
  select json_build_object(
    'today', coalesce(sum(d.visits) filter (where d.day = t.today), 0),
    'month', coalesce(sum(d.visits) filter (where d.day >= date_trunc('month', t.today::timestamp)::date), 0),
    'total', coalesce(sum(d.visits), 0),
    'since', min(d.day))
  from (select (now() at time zone 'Asia/Baghdad')::date as today) t
  left join visits.daily d on true
$$;

create function public.log_visit(p_path text, p_source text default '') returns json
language plpgsql security definer set search_path = '' as $$
declare
  v_headers json := coalesce(nullif(current_setting('request.headers', true), ''), '{}')::json;
  v_agent   text := coalesce(v_headers->>'user-agent', '');
  v_address text := coalesce(v_headers->>'cf-connecting-ip', split_part(v_headers->>'x-forwarded-for', ',', 1), '');
  v_country text := coalesce(substring(v_headers->>'cf-ipcountry' from '^[A-Z]{2}$'), '');
  v_source  text := coalesce(substring(regexp_replace(lower(p_source), '^www\.', '') from '^[a-z0-9.-]{1,60}$'), '');
  v_page    text := coalesce(substring(p_path from '^/[a-z0-9/-]{0,99}$'), '/?');
  v_today   date := (now() at time zone 'Asia/Baghdad')::date;
begin
  -- Search engines, link previews and scripts are not visitors.
  if v_agent like 'Mozilla/%' and v_agent !~* 'bot|crawl|spider|slurp|preview|headless|lighthouse|inspectiontool|googleother' then
    delete from visits.networks where day < v_today;
    -- At most 50 visits a day from one network, so nobody can pump the number up.
    insert into visits.networks as n (day, network, visits)
      select v_today, sha256(convert_to(s.value || v_address, 'UTF8')), 1 from visits.salt s
      on conflict (day, network) do update set visits = n.visits + 1 where n.visits < 50;
    if found then
      insert into visits.daily as d (day, page, country, source, visits)
        values (v_today, v_page, v_country, v_source, 1)
        on conflict (day, page, country, source) do update set visits = d.visits + 1;
    end if;
  end if;
  return public.visit_counts();
end
$$;

-- The website may only call these two functions; the tables stay closed.
revoke all on function public.visit_counts(), public.log_visit(text, text) from public;
grant execute on function public.visit_counts(), public.log_visit(text, text) to anon;
