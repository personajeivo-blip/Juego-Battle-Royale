-- LAST ZONE: identidad persistente del jugador
-- Ejecutar en Supabase SQL Editor antes de probar la pantalla de nombre.

alter table if exists public.player_profiles
  add column if not exists player_name text;

alter table if exists public.player_profiles
  add column if not exists updated_at timestamptz not null default now();

create unique index if not exists player_profiles_player_name_ci_uidx
  on public.player_profiles (lower(trim(player_name)))
  where player_name is not null;

create or replace function public.is_player_name_available(candidate text)
returns boolean
language sql
security definer
set search_path = public, pg_temp
stable
as $$
  select not exists (
    select 1
    from public.player_profiles
    where lower(trim(player_name)) = lower(trim(candidate))
  );
$$;

revoke all on function public.is_player_name_available(text) from public;
grant execute on function public.is_player_name_available(text) to anon, authenticated;

-- El permiso de tabla no sustituye RLS: la política de UPDATE inferior
-- mantiene la escritura limitada al perfil cuyo user_id coincide con auth.uid().
grant update on table public.player_profiles to authenticated;

-- Mantener el acceso de cada jugador limitado a su propio perfil.
alter table public.player_profiles enable row level security;

drop policy if exists "player_profiles_select_own" on public.player_profiles;
create policy "player_profiles_select_own"
  on public.player_profiles for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "player_profiles_insert_own" on public.player_profiles;
create policy "player_profiles_insert_own"
  on public.player_profiles for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "player_profiles_update_own" on public.player_profiles;
create policy "player_profiles_update_own"
  on public.player_profiles for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create or replace function public.touch_player_profile_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists player_profiles_touch_updated_at on public.player_profiles;
create trigger player_profiles_touch_updated_at
before update on public.player_profiles
for each row execute function public.touch_player_profile_updated_at();
