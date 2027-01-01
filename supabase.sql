-- SUMMIT 23 Scout: 데이터베이스 설정
-- Supabase 대시보드의 SQL Editor에 이 파일 전체를 붙여 넣고 한 번 실행하세요.
-- 여러 번 실행해도 안전합니다.

-- 1) 관리자 목록. 아래 이메일로 로그인한 사람만 선수 작성·링크 만들기·기록 보기가 됩니다.
create table if not exists public.admins (email text primary key);
insert into public.admins (email) values ('taeinka@summit-23.com') on conflict do nothing;
alter table public.admins enable row level security;  -- 정책 없음: 아무도 직접 읽지 못함

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

-- 2) 가입한 감독·코치
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text, school text, phone text, email text,
  created_at timestamptz not null default now(),
  last_seen timestamptz not null default now()
);
alter table public.profiles enable row level security;
drop policy if exists profiles_select on public.profiles;
drop policy if exists profiles_insert on public.profiles;
drop policy if exists profiles_update on public.profiles;
drop policy if exists profiles_delete on public.profiles;
create policy profiles_select on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());
create policy profiles_insert on public.profiles for insert to authenticated with check (id = auth.uid());
create policy profiles_update on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy profiles_delete on public.profiles for delete to authenticated using (public.is_admin());

-- 3) 선수 프로필 (내용은 data 안에 들어갑니다)
create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null,
  created_at timestamptz not null default now()
);
alter table public.players enable row level security;
drop policy if exists players_select on public.players;
drop policy if exists players_insert on public.players;
drop policy if exists players_update on public.players;
drop policy if exists players_delete on public.players;
create policy players_select on public.players for select to authenticated using (true);
create policy players_insert on public.players for insert to authenticated with check (public.is_admin());
create policy players_update on public.players for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy players_delete on public.players for delete to authenticated using (public.is_admin());

-- 4) 보낸 기록(감독별 링크). 감독 연락처(private)는 관리자만 봅니다.
create table if not exists public.shares (
  id text primary key,
  data jsonb not null,
  private jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
alter table public.shares enable row level security;
drop policy if exists shares_admin on public.shares;
create policy shares_admin on public.shares for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- 링크를 받은 감독은 주소의 코드를 아는 목록 하나만 읽습니다(연락처 제외).
create or replace function public.get_share(p_id text)
returns jsonb language sql stable security definer set search_path = public as $$
  select data from public.shares where id = p_id;
$$;

-- 5) 관심 선수(별표): 감독별로 따로 저장되고, 관리자는 모두 봅니다.
create table if not exists public.favorites (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  player_id text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, player_id)
);
alter table public.favorites enable row level security;
drop policy if exists favorites_select on public.favorites;
drop policy if exists favorites_insert on public.favorites;
drop policy if exists favorites_delete on public.favorites;
create policy favorites_select on public.favorites for select to authenticated using (user_id = auth.uid() or public.is_admin());
create policy favorites_insert on public.favorites for insert to authenticated with check (user_id = auth.uid());
create policy favorites_delete on public.favorites for delete to authenticated using (user_id = auth.uid());

-- 6) 접속 기록
create table if not exists public.visits (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  share_id text,
  at timestamptz not null default now()
);
alter table public.visits enable row level security;
drop policy if exists visits_insert on public.visits;
drop policy if exists visits_select on public.visits;
create policy visits_insert on public.visits for insert to authenticated with check (user_id = auth.uid());
create policy visits_select on public.visits for select to authenticated using (public.is_admin());

-- 7) 권한
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.profiles, public.players, public.shares, public.favorites to authenticated;
grant select, insert on public.visits to authenticated;
revoke all on public.admins from anon, authenticated;
revoke all on function public.is_admin() from public;
revoke all on function public.get_share(text) from public;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.get_share(text) to authenticated;

-- 8) 탈퇴시킨 사람: 관리자가 내보낸 계정은 선수와 추천 목록을 더 볼 수 없습니다.
create table if not exists public.blocked (
  user_id uuid primary key,
  name text, school text, phone text, email text,
  created_at timestamptz not null default now()
);
alter table public.blocked enable row level security;
drop policy if exists blocked_admin on public.blocked;
create policy blocked_admin on public.blocked for all to authenticated using (public.is_admin()) with check (public.is_admin());

create or replace function public.is_blocked()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.blocked where user_id = auth.uid());
$$;

drop policy if exists players_select on public.players;
create policy players_select on public.players for select to authenticated using (not public.is_blocked());
drop policy if exists profiles_insert on public.profiles;
create policy profiles_insert on public.profiles for insert to authenticated with check (id = auth.uid() and not public.is_blocked());
drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles for update to authenticated using (id = auth.uid() and not public.is_blocked()) with check (id = auth.uid() and not public.is_blocked());

create or replace function public.get_share(p_id text)
returns jsonb language sql stable security definer set search_path = public as $$
  select data from public.shares where id = p_id and not public.is_blocked();
$$;

drop policy if exists favorites_admin_delete on public.favorites;
create policy favorites_admin_delete on public.favorites for delete to authenticated using (public.is_admin());
drop policy if exists visits_admin_delete on public.visits;
create policy visits_admin_delete on public.visits for delete to authenticated using (public.is_admin());

grant select, insert, update, delete on public.blocked to authenticated;
grant delete on public.visits to authenticated;
revoke all on function public.is_blocked() from public;
grant execute on function public.is_blocked() to authenticated;

-- 9) 별표 수: 누가 눌렀는지는 숨기고, 선수별 합계만 로그인한 사람에게 알려 줍니다.
create or replace function public.star_counts()
returns table (player_id text, stars bigint) language sql stable security definer set search_path = public as $$
  select f.player_id, count(*) from public.favorites f group by f.player_id;
$$;
revoke all on function public.star_counts() from public;
grant execute on function public.star_counts() to authenticated;

-- 10) 포트폴리오(진학 실적): 로그인하지 않은 방문자도 읽고, 관리자만 고칩니다.
create table if not exists public.placements (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null,
  created_at timestamptz not null default now()
);
alter table public.placements enable row level security;
drop policy if exists placements_read on public.placements;
drop policy if exists placements_write on public.placements;
create policy placements_read on public.placements for select to anon, authenticated using (true);
create policy placements_write on public.placements for all to authenticated using (public.is_admin()) with check (public.is_admin());
grant usage on schema public to anon;
grant select on public.placements to anon, authenticated;
grant insert, update, delete on public.placements to authenticated;

-- 11) 가입 구분: 감독(head) · 코치(asst) · 관리자(staff)
alter table public.profiles add column if not exists role text;

-- 12. 같은 WhatsApp 번호는 한 사람으로 합치기
create or replace function public.merge_coach()
returns integer language plpgsql security definer set search_path = public as $$
declare
  me public.profiles;
  o record;
  n integer := 0;
begin
  select * into me from public.profiles where id = auth.uid();
  if me.id is null or regexp_replace(coalesce(me.phone, ''), '\D', '', 'g') = '' then
    return 0;
  end if;
  for o in
    select p.id, p.created_at from public.profiles p
    where p.id <> me.id
      and regexp_replace(coalesce(p.phone, ''), '\D', '', 'g') = regexp_replace(coalesce(me.phone, ''), '\D', '', 'g')
  loop
    insert into public.favorites (user_id, player_id)
      select me.id, f.player_id from public.favorites f where f.user_id = o.id
      on conflict do nothing;
    delete from public.favorites where user_id = o.id;
    update public.visits set user_id = me.id where user_id = o.id;
    update public.profiles set created_at = least(created_at, o.created_at) where id = me.id;
    delete from public.profiles where id = o.id;
    n := n + 1;
  end loop;
  return n;
end $$;
revoke all on function public.merge_coach() from public;
grant execute on function public.merge_coach() to authenticated;

-- 13. 감독이 지금까지 받은 추천 목록 (열어 본 링크 + 같은 WhatsApp 번호로 보낸 링크)
create or replace function public.my_shares(p_id text default '')
returns table (id text, data jsonb, created_at timestamptz)
language sql stable security definer set search_path = public as $$
  select s.id, s.data, s.created_at
  from public.shares s
  where not public.is_blocked()
    and (
      s.id = nullif(p_id, '')
      or s.id in (select v.share_id from public.visits v where v.user_id = auth.uid() and v.share_id is not null)
      or (
        regexp_replace(coalesce(s.private->>'phone', ''), '\D', '', 'g') <> ''
        and regexp_replace(coalesce(s.private->>'phone', ''), '\D', '', 'g') =
            (select regexp_replace(coalesce(p.phone, ''), '\D', '', 'g') from public.profiles p where p.id = auth.uid())
      )
    )
  order by s.created_at desc;
$$;
revoke all on function public.my_shares(text) from public;
grant execute on function public.my_shares(text) to authenticated;
